import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/database/app_database.dart';
import 'package:remas_land/features/catalog/data/supabase_legacy_remapper.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Callback that fetches raw table rows from a remote data source.
typedef RemoteRowsFetcher = Future<List<Map<String, dynamic>>> Function();

/// Fetches active products from Supabase and syncs them into local Drift cache
/// so they work across Home, Categories, Search, Detail, Cart, and Favorites.
class SupabaseProductsService {
  const SupabaseProductsService({
    required this._client,
    required this._db,
    this.fetchRemoteProducts,
  });

  final SupabaseClient? _client;
  final AppDatabase _db;
  final RemoteRowsFetcher? fetchRemoteProducts;

  static const String _tableName = 'products';
  static const String _idPrefix = 'sb_';

  /// Fetches active products and their active variants directly from Supabase
  /// and maps them to entities.
  Future<List<ProductEntity>> fetchActiveProducts() async {
    final client = _client;
    final fetcher = fetchRemoteProducts;
    if (fetcher == null && client == null) return const [];

    final rows = fetcher != null
        ? await fetcher()
        : List<Map<String, dynamic>>.from(
            await client!
                .from(_tableName)
                .select('*, product_variants(*)')
                .eq('is_active', true)
                .order('created_at', ascending: false),
          );

    final validCategoryIds = (await (_db.select(_db.categories)
              ..where((t) => t.isActive.equals(true)))
            .get())
        .map((c) => c.id)
        .toSet();
    final defaultCategoryId = validCategoryIds.contains('fresh-dairy')
        ? 'fresh-dairy'
        : (validCategoryIds.isNotEmpty ? validCategoryIds.first : 'milk');

    final validBrandIds = (await (_db.select(_db.brands)
              ..where((t) => t.isActive.equals(true)))
            .get())
        .map((b) => b.id)
        .toSet();
    final defaultBrandId = validBrandIds.contains('juhayna')
        ? 'juhayna'
        : (validBrandIds.isNotEmpty ? validBrandIds.first : 'juhayna');

    return rows
        .map(
          (row) => _mapRowToEntity(
            row: row,
            validCategoryIds: validCategoryIds,
            defaultCategoryId: defaultCategoryId,
            validBrandIds: validBrandIds,
            defaultBrandId: defaultBrandId,
          ),
        )
        .whereType<ProductEntity>()
        .toList();
  }

  /// Fetches active products from Supabase and upserts them into local SQLite.
  ///
  /// When non-empty results are fetched, hides stale `sb_*` products without
  /// deleting them (or any `cart_items`/`favorites` rows) and remaps legacy
  /// `prod_*` cart and favorite references onto the matching `sb_*` IDs.
  /// Logs errors via [debugPrint] so offline startup never crashes silently.
  Future<List<ProductEntity>> syncProductsToLocalDb() async {
    try {
      final entities = await fetchActiveProducts();
      if (entities.isEmpty) return entities;

      final companions = entities
          .map(
            (p) => ProductsCompanion(
              id: Value(p.id),
              name: Value(p.name),
              nameAr: Value(p.nameAr),
              subtitle: Value(p.subtitle),
              subtitleAr: Value(p.subtitleAr),
              description: Value(p.description),
              descriptionAr: Value(p.descriptionAr),
              categoryId: Value(p.categoryId),
              brandId: Value(p.brandId),
              farmLabel: Value(p.farmLabel),
              farmLabelAr: Value(p.farmLabelAr),
              unitLabel: Value(p.unitLabel),
              unitLabelAr: Value(p.unitLabelAr),
              pricePiasters: Value(p.pricePiasters),
              originalPricePiasters: Value(p.originalPricePiasters),
              badgeText: Value(p.badgeText),
              badgeTextAr: Value(p.badgeTextAr),
              badgeTone: Value(p.badgeTone),
              imageAsset: Value(p.imageAsset),
              rating: Value(p.rating),
              reviewCount: Value(p.reviewCount),
              stockCount: Value(p.stockCount),
              isSpotlight: Value(p.isSpotlight),
              isSpecialOffer: Value(p.isSpecialOffer),
              isNewArrival: Value(p.isNewArrival),
              isPopular: Value(p.isPopular),
              isPairingSuggestion: Value(p.isPairingSuggestion),
              isActive: const Value(true),
            ),
          )
          .toList();

      final activeSbIds = entities.map((p) => p.id).toSet();

      await _db.transaction(() async {
        await _db.batch((batch) {
          batch.insertAllOnConflictUpdate(_db.products, companions);
        });

        await (_db.update(_db.products)
              ..where(
                (t) => t.id.like('$_idPrefix%') & t.id.isNotIn(activeSbIds),
              ))
            .write(const ProductsCompanion(isActive: Value(false)));

        await remapLegacyCartAndFavorites(
          db: _db,
          activeRemote: entities,
          idPrefix: _idPrefix,
        );
      });

      return entities;
    } catch (error, stackTrace) {
      debugPrint('Supabase products sync failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return const [];
    }
  }

  ProductEntity? _mapRowToEntity({
    required Map<String, dynamic> row,
    required Set<String> validCategoryIds,
    required String defaultCategoryId,
    required Set<String> validBrandIds,
    required String defaultBrandId,
  }) {
    final rawId = row['id']?.toString() ?? '';
    final variant = _selectPrimaryVariant(row['product_variants']);
    if (variant == null) {
      debugPrint(
        'Supabase product $rawId skipped: no active product_variants found.',
      );
      return null;
    }

    final name = (row['name_en'] ?? row['name'] ?? '').toString().trim();
    final nameAr = (row['name_ar'] ?? '').toString().trim();
    final description =
        (row['description_en'] ?? row['description'] ?? '').toString().trim();
    final descriptionAr = (row['description_ar'] ?? '').toString().trim();

    final priceNum = (variant['price'] as num?) ?? 0;
    final pricePiasters = (priceNum * 100).round();

    final oldPriceNum = variant['old_price'] as num?;
    final originalPricePiasters =
        oldPriceNum != null && oldPriceNum > priceNum
            ? (oldPriceNum * 100).round()
            : null;

    final categoryId = _resolveRemoteFk(
      rawId: row['category_id']?.toString(),
      validIds: validCategoryIds,
      fallbackId: defaultCategoryId,
    );
    final brandId = _resolveRemoteFk(
      rawId: row['brand_id']?.toString(),
      validIds: validBrandIds,
      fallbackId: defaultBrandId,
    );

    final rawImageUrl = (row['image_url'] ?? '').toString().trim();
    final imagePath =
        rawImageUrl.isNotEmpty ? rawImageUrl : AppAssets.prodBuffaloMilk;

    final stock = (variant['stock'] as num?)?.toInt() ?? 0;
    final variantLabel = (variant['label'] ?? '').toString().trim();
    final unitEn = variantLabel.isNotEmpty
        ? variantLabel
        : (stock > 0 ? 'In stock ($stock)' : 'Available');
    final unitAr = variantLabel.isNotEmpty
        ? variantLabel
        : (stock > 0 ? 'متوفر ($stock)' : 'متاح');

    return ProductEntity(
      id: _remoteId(rawId),
      name: name.isNotEmpty ? name : AppStrings.brandNameEn,
      nameAr: nameAr.isNotEmpty ? nameAr : name,
      subtitle: description.isNotEmpty ? description : AppStrings.brandNameEn,
      subtitleAr:
          descriptionAr.isNotEmpty ? descriptionAr : AppStrings.brandNameAr,
      description: description,
      descriptionAr: descriptionAr,
      categoryId: categoryId,
      brandId: brandId,
      farmLabel: AppStrings.brandNameEn,
      farmLabelAr: AppStrings.brandNameAr,
      unitLabel: unitEn,
      unitLabelAr: unitAr,
      pricePiasters: pricePiasters,
      originalPricePiasters: originalPricePiasters,
      badgeText: originalPricePiasters != null ? 'OFFER' : 'NEW',
      badgeTextAr: originalPricePiasters != null ? 'عرض' : 'جديد',
      imageAsset: imagePath,
      rating: 4.9,
      reviewCount: 12,
      stockCount: stock,
      isSpotlight: true,
      isSpecialOffer: originalPricePiasters != null,
      isNewArrival: true,
      isPopular: true,
      isPairingSuggestion: false,
    );
  }

  // TODO(checkout): Support multi-variant selection before checkout instead of
  // selecting a single default variant per product.
  static Map<String, dynamic>? _selectPrimaryVariant(dynamic rawVariants) {
    if (rawVariants is! List) return null;
    final active = rawVariants
        .whereType<Map<dynamic, dynamic>>()
        .map((v) => Map<String, dynamic>.from(v))
        .where((v) => v['is_active'] != false)
        .toList();
    if (active.isEmpty) return null;
    active.sort((a, b) {
      final aPrice = (a['price'] as num?) ?? double.infinity;
      final bPrice = (b['price'] as num?) ?? double.infinity;
      return aPrice.compareTo(bPrice);
    });
    return active.first;
  }

  static String _resolveRemoteFk({
    required String? rawId,
    required Set<String> validIds,
    required String fallbackId,
  }) {
    if (rawId == null || rawId.isEmpty) return fallbackId;
    final prefixed = _remoteId(rawId);
    if (validIds.contains(prefixed)) return prefixed;
    if (validIds.contains(rawId)) return rawId;
    return fallbackId;
  }

  static String _remoteId(String rawId) =>
      rawId.startsWith(_idPrefix) ? rawId : '$_idPrefix$rawId';
}
