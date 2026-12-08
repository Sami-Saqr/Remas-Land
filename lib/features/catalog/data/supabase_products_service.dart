import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/database/app_database.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Fetches active products from Supabase and syncs them into local Drift cache
/// so they work across Home, Categories, Search, Detail, Cart, and Favorites.
class SupabaseProductsService {
  const SupabaseProductsService({
    required this._client,
    required this._db,
  });

  final SupabaseClient? _client;
  final AppDatabase _db;

  static const String _tableName = 'products';
  static const String _idPrefix = 'sb_';

  /// Fetches active products directly from Supabase and maps them to entities.
  Future<List<ProductEntity>> fetchActiveProducts() async {
    final client = _client;
    if (client == null) return const [];

    final response = await client
        .from(_tableName)
        .select()
        .eq('is_active', true)
        .order('created_at', ascending: false);

    final validCategoryIds =
        (await _db.select(_db.categories).get()).map((c) => c.id).toSet();
    final defaultCategoryId = validCategoryIds.contains('fresh-dairy')
        ? 'fresh-dairy'
        : (validCategoryIds.isNotEmpty ? validCategoryIds.first : 'milk');

    final brands = await _db.select(_db.brands).get();
    final defaultBrandId = brands.isNotEmpty ? brands.first.id : 'juhayna';

    final rows = List<Map<String, dynamic>>.from(response);
    return rows
        .map(
          (row) => _mapRowToEntity(
            row: row,
            validCategoryIds: validCategoryIds,
            defaultCategoryId: defaultCategoryId,
            defaultBrandId: defaultBrandId,
          ),
        )
        .toList();
  }

  /// Fetches active products from Supabase and upserts them into local SQLite.
  ///
  /// Swallows network errors gracefully so offline startup never fails.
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
            ),
          )
          .toList();

      await _db.batch((batch) {
        batch.insertAllOnConflictUpdate(_db.products, companions);
      });

      return entities;
    } catch (error, stackTrace) {
      debugPrint('Supabase products sync skipped: $error');
      debugPrintStack(stackTrace: stackTrace);
      return const [];
    }
  }

  ProductEntity _mapRowToEntity({
    required Map<String, dynamic> row,
    required Set<String> validCategoryIds,
    required String defaultCategoryId,
    required String defaultBrandId,
  }) {
    final rawId = row['id']?.toString() ?? '';
    final name = (row['name'] ?? '').toString().trim();
    final nameAr = (row['name_ar'] ?? '').toString().trim();
    final description = (row['description'] ?? '').toString().trim();
    final descriptionAr = (row['description_ar'] ?? '').toString().trim();
    final subtitleAr = (row['subtitle_ar'] ?? descriptionAr).toString().trim();

    final priceNum = (row['price'] as num?) ?? 0;
    final pricePiasters = (priceNum * 100).round();

    final oldPriceNum = row['old_price'] as num?;
    final originalPricePiasters =
        oldPriceNum != null && oldPriceNum > priceNum
            ? (oldPriceNum * 100).round()
            : null;

    final rawCategoryId = row['category_id']?.toString();
    final categoryId =
        rawCategoryId != null && validCategoryIds.contains(rawCategoryId)
            ? rawCategoryId
            : defaultCategoryId;

    final rawImageUrl = (row['image_url'] ?? '').toString().trim();
    final imagePath =
        rawImageUrl.isNotEmpty ? rawImageUrl : AppAssets.prodBuffaloMilk;

    final stock = (row['stock'] as num?)?.toInt() ?? 0;

    return ProductEntity(
      id: '$_idPrefix$rawId',
      name: name.isNotEmpty ? name : AppStrings.brandNameEn,
      nameAr: nameAr.isNotEmpty ? nameAr : name,
      subtitle: description.isNotEmpty ? description : AppStrings.brandNameEn,
      subtitleAr: subtitleAr.isNotEmpty ? subtitleAr : AppStrings.brandNameAr,
      description: description,
      descriptionAr: descriptionAr,
      categoryId: categoryId,
      brandId: defaultBrandId,
      farmLabel: AppStrings.brandNameEn,
      farmLabelAr: AppStrings.brandNameAr,
      unitLabel: stock > 0 ? 'In stock ($stock)' : 'Available',
      unitLabelAr: stock > 0 ? 'متوفر ($stock)' : 'متاح',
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
}
