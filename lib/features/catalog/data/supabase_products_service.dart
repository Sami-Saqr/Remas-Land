import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/database/app_database.dart';
import 'package:remas_land/core/supabase/supabase_parsing.dart';
import 'package:remas_land/features/catalog/data/supabase_legacy_remapper.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Callback that fetches raw table rows from a remote data source.
typedef RemoteRowsFetcher = Future<List<Map<String, dynamic>>> Function();

/// Fetches active products & variants from Supabase and syncs them into local
/// Drift cache across Home, Categories, Search, Detail, Cart, and Favorites.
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

  /// Fetches active products and their active variants directly from Supabase.
  Future<List<ProductEntity>> fetchActiveProducts() async {
    final fetched = await _fetchProductsWithVariants();
    return fetched.products;
  }

  Future<_FetchedCatalogProducts> _fetchProductsWithVariants() async {
    final client = _client;
    final fetcher = fetchRemoteProducts;
    if (fetcher == null && client == null) {
      return const _FetchedCatalogProducts(products: [], variants: []);
    }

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

    final products = <ProductEntity>[];
    final variants = <ProductVariantsCompanion>[];

    for (final row in rows) {
      final mapped = _mapRow(
        row: row,
        validCategoryIds: validCategoryIds,
        defaultCategoryId: defaultCategoryId,
        validBrandIds: validBrandIds,
        defaultBrandId: defaultBrandId,
      );
      if (mapped == null) continue;
      products.add(mapped.product);
      variants.addAll(mapped.variants);
    }

    return _FetchedCatalogProducts(products: products, variants: variants);
  }

  /// Fetches active products + variants from Supabase and upserts them into
  /// local SQLite without deleting user cart/favorite rows.
  Future<List<ProductEntity>> syncProductsToLocalDb() async {
    try {
      final fetched = await _fetchProductsWithVariants();
      final entities = fetched.products;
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
      final activeVariantIds =
          fetched.variants.map((v) => v.id.value).toSet();

      await _db.transaction(() async {
        await _db.batch((batch) {
          batch.insertAllOnConflictUpdate(_db.products, companions);
          if (fetched.variants.isNotEmpty) {
            batch.insertAllOnConflictUpdate(
              _db.productVariants,
              fetched.variants,
            );
          }
        });

        await (_db.update(_db.products)
              ..where(
                (t) =>
                    t.id.like('${SupabaseParsing.idPrefix}%') &
                    t.id.isNotIn(activeSbIds),
              ))
            .write(const ProductsCompanion(isActive: Value(false)));

        await (_db.update(_db.productVariants)
              ..where(
                (t) =>
                    t.id.like('${SupabaseParsing.idPrefix}%') &
                    t.id.isNotIn(activeVariantIds),
              ))
            .write(const ProductVariantsCompanion(isActive: Value(false)));

        await remapLegacyCartAndFavorites(
          db: _db,
          activeRemote: entities,
          idPrefix: SupabaseParsing.idPrefix,
        );
      });

      return entities;
    } catch (error, stackTrace) {
      debugPrint('Supabase products sync failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return const [];
    }
  }

  _MappedProduct? _mapRow({
    required Map<String, dynamic> row,
    required Set<String> validCategoryIds,
    required String defaultCategoryId,
    required Set<String> validBrandIds,
    required String defaultBrandId,
  }) {
    final rawId = row['id']?.toString() ?? '';
    final activeVariants = _sortedActiveVariants(row['product_variants']);
    if (activeVariants.isEmpty) {
      debugPrint(
        'Supabase product $rawId skipped: no active product_variants found.',
      );
      return null;
    }

    final productId = SupabaseParsing.remoteId(rawId);
    final variantCompanions = activeVariants.map((v) {
      final vId = SupabaseParsing.remoteId(v['id']?.toString() ?? '');
      final label = SupabaseParsing.textOr(v['label'], null, 'Standard');
      final labelAr = SupabaseParsing.textOr(v['label_ar'], label);
      final priceNum = (v['price'] as num?) ?? 0;
      final oldNum = v['old_price'] as num?;
      return ProductVariantsCompanion(
        id: Value(vId),
        productId: Value(productId),
        label: Value(label),
        labelAr: Value(labelAr),
        pricePiasters: Value((priceNum * 100).round()),
        oldPricePiasters: Value(
          oldNum != null && oldNum > priceNum ? (oldNum * 100).round() : null,
        ),
        stock: Value((v['stock'] as num?)?.toInt() ?? 0),
        sortOrder: Value((v['sort_order'] as num?)?.toInt() ?? 0),
        isDefault: Value(SupabaseParsing.boolOr(v['is_default'], false)),
        isActive: const Value(true),
      );
    }).toList();

    final primary = activeVariants.first;
    final name = SupabaseParsing.textOr(
      row['name_en'],
      row['name'],
      AppStrings.brandNameEn,
    );
    final nameAr = SupabaseParsing.textOr(row['name_ar'], name);
    final description = SupabaseParsing.textOr(
      row['description_en'],
      row['description'],
    );
    final descriptionAr = SupabaseParsing.textOr(
      row['description_ar'],
      description,
    );
    final subtitle = SupabaseParsing.textOr(
      row['subtitle_en'],
      description,
      AppStrings.brandNameEn,
    );
    final subtitleAr = SupabaseParsing.textOr(
      row['subtitle_ar'],
      descriptionAr,
      AppStrings.brandNameAr,
    );

    final priceNum = (primary['price'] as num?) ?? 0;
    final pricePiasters = (priceNum * 100).round();
    final oldPriceNum = primary['old_price'] as num?;
    final originalPricePiasters =
        oldPriceNum != null && oldPriceNum > priceNum
            ? (oldPriceNum * 100).round()
            : null;

    final stock = (primary['stock'] as num?)?.toInt() ?? 0;
    final variantLabel = SupabaseParsing.textOr(primary['label']);
    final variantLabelAr = SupabaseParsing.textOr(
      primary['label_ar'],
      variantLabel,
    );

    final rawTone = SupabaseParsing.nullableText(row['badge_tone']) ?? 'primary';
    final badgeTone = const {'primary', 'amber', 'softBlue'}.contains(rawTone)
        ? rawTone
        : 'primary';

    // Rating and reviewCount stay null when absent — never invent fake ratings.
    final rating = (row['rating'] as num?)?.toDouble();
    final reviewCount = (row['review_count'] as num?)?.toInt();

    final product = ProductEntity(
      id: productId,
      name: name,
      nameAr: nameAr,
      subtitle: subtitle,
      subtitleAr: subtitleAr,
      description: description,
      descriptionAr: descriptionAr,
      categoryId: _resolveRemoteFk(
        rawId: row['category_id']?.toString(),
        validIds: validCategoryIds,
        fallbackId: defaultCategoryId,
      ),
      brandId: _resolveRemoteFk(
        rawId: row['brand_id']?.toString(),
        validIds: validBrandIds,
        fallbackId: defaultBrandId,
      ),
      farmLabel: SupabaseParsing.textOr(
        row['farm_label_en'],
        null,
        AppStrings.brandNameEn,
      ),
      farmLabelAr: SupabaseParsing.textOr(
        row['farm_label_ar'],
        null,
        AppStrings.brandNameAr,
      ),
      unitLabel: variantLabel.isNotEmpty
          ? variantLabel
          : (stock > 0 ? 'In stock ($stock)' : 'Available'),
      unitLabelAr: variantLabelAr.isNotEmpty
          ? variantLabelAr
          : (stock > 0 ? 'متوفر ($stock)' : 'متاح'),
      pricePiasters: pricePiasters,
      originalPricePiasters: originalPricePiasters,
      badgeText: SupabaseParsing.nullableText(row['badge_text_en']),
      badgeTextAr: SupabaseParsing.nullableText(row['badge_text_ar']),
      badgeTone: badgeTone,
      imageAsset: SupabaseParsing.textOr(
        row['image_url'],
        null,
        AppAssets.prodBuffaloMilk,
      ),
      rating: rating,
      reviewCount: reviewCount,
      stockCount: stock,
      isSpotlight: SupabaseParsing.boolOr(row['is_spotlight'], false),
      isSpecialOffer: SupabaseParsing.boolOr(
        row['is_special_offer'],
        originalPricePiasters != null,
      ),
      isNewArrival: SupabaseParsing.boolOr(row['is_new_arrival'], false),
      isPopular: SupabaseParsing.boolOr(row['is_popular'], false),
      isPairingSuggestion:
          SupabaseParsing.boolOr(row['is_pairing_suggestion'], false),
    );

    return _MappedProduct(product: product, variants: variantCompanions);
  }

  static List<Map<String, dynamic>> _sortedActiveVariants(dynamic rawVariants) {
    if (rawVariants is! List) return const [];
    final active = rawVariants
        .whereType<Map<dynamic, dynamic>>()
        .map((v) => Map<String, dynamic>.from(v))
        .where((v) => v['is_active'] != false)
        .toList();
    active.sort((a, b) {
      final aDefault = a['is_default'] == true ? 0 : 1;
      final bDefault = b['is_default'] == true ? 0 : 1;
      if (aDefault != bDefault) return aDefault.compareTo(bDefault);
      final aOrder = (a['sort_order'] as num?)?.toInt() ?? 0;
      final bOrder = (b['sort_order'] as num?)?.toInt() ?? 0;
      if (aOrder != bOrder) return aOrder.compareTo(bOrder);
      final aPrice = (a['price'] as num?) ?? double.infinity;
      final bPrice = (b['price'] as num?) ?? double.infinity;
      return aPrice.compareTo(bPrice);
    });
    return active;
  }

  static String _resolveRemoteFk({
    required String? rawId,
    required Set<String> validIds,
    required String fallbackId,
  }) {
    if (rawId == null || rawId.isEmpty) return fallbackId;
    final prefixed = SupabaseParsing.remoteId(rawId);
    if (validIds.contains(prefixed)) return prefixed;
    if (validIds.contains(rawId)) return rawId;
    return fallbackId;
  }
}

class _FetchedCatalogProducts {
  const _FetchedCatalogProducts({
    required this.products,
    required this.variants,
  });

  final List<ProductEntity> products;
  final List<ProductVariantsCompanion> variants;
}

class _MappedProduct {
  const _MappedProduct({required this.product, required this.variants});

  final ProductEntity product;
  final List<ProductVariantsCompanion> variants;
}
