import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/database/app_database.dart';
import 'package:remas_land/features/catalog/data/supabase_products_service.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Summary of records merged from Supabase into the local SQLite cache.
class SupabaseSyncResult {
  const SupabaseSyncResult({
    this.categories = 0,
    this.brands = 0,
    this.banners = 0,
    this.products = 0,
    this.promoCodes = 0,
    this.syncedProducts = const [],
  });

  final int categories;
  final int brands;
  final int banners;
  final int products;
  final int promoCodes;
  final List<ProductEntity> syncedProducts;

  int get totalSynced =>
      categories + brands + banners + products + promoCodes;
}

/// Non-destructive sync service that merges remote Supabase catalog tables
/// (`categories`, `brands`, `products` + `product_variants`) into local Drift
/// storage while preserving all local seed data and keeping local banners.
class SupabaseSyncService {
  const SupabaseSyncService({
    required this._client,
    required this._db,
    required this._productsService,
    this.fetchRemoteCategories,
    this.fetchRemoteBrands,
  });

  final SupabaseClient? _client;
  final AppDatabase _db;
  final SupabaseProductsService _productsService;
  final RemoteRowsFetcher? fetchRemoteCategories;
  final RemoteRowsFetcher? fetchRemoteBrands;

  static const String _idPrefix = 'sb_';

  /// Syncs catalog tables in foreign-key-safe order.
  ///
  /// Local banners (`home_banners`) are kept as-is until remote banner columns
  /// are added. Each table syncs independently so offline states never crash
  /// the app or wipe cached data.
  Future<SupabaseSyncResult> syncAll() async {
    if (_client == null &&
        fetchRemoteCategories == null &&
        fetchRemoteBrands == null) {
      final syncedProducts = await _productsService.syncProductsToLocalDb();
      return SupabaseSyncResult(
        products: syncedProducts.length,
        syncedProducts: syncedProducts,
      );
    }

    final categoriesCount = await syncCategories();
    final brandsCount = await syncBrands();
    final syncedProducts = await _productsService.syncProductsToLocalDb();
    final promosCount = await syncPromoCodes();

    return SupabaseSyncResult(
      categories: categoriesCount,
      brands: brandsCount,
      products: syncedProducts.length,
      promoCodes: promosCount,
      syncedProducts: syncedProducts,
    );
  }

  /// Merges active remote `categories` rows into local SQLite without deleting
  /// local seed data, hiding stale `sb_*` categories on non-empty sync.
  Future<int> syncCategories() async {
    final client = _client;
    final fetcher = fetchRemoteCategories;
    if (fetcher == null && client == null) return 0;
    try {
      final rows = fetcher != null
          ? await fetcher()
          : List<Map<String, dynamic>>.from(
              await client!
                  .from('categories')
                  .select()
                  .eq('is_active', true)
                  .order('sort_order', ascending: true),
            );
      if (rows.isEmpty) return 0;

      final companions = rows.map((row) {
        final rawId = row['id']?.toString() ?? '';
        final id = _remoteId(rawId);
        final name = (row['name_en'] ?? row['name'] ?? '').toString().trim();
        final nameAr = (row['name_ar'] ?? name).toString().trim();
        final image = (row['image_url'] ?? '').toString().trim();

        return CategoriesCompanion(
          id: Value(id),
          name: Value(name.isNotEmpty ? name : 'Category'),
          nameAr: Value(nameAr.isNotEmpty ? nameAr : 'قسم'),
          subtitle: Value(name.isNotEmpty ? name : 'Category'),
          subtitleAr: Value(nameAr.isNotEmpty ? nameAr : 'قسم'),
          imageAsset: Value(image.isNotEmpty ? image : AppAssets.catFreshDairy),
          bannerTitle: Value(name.isNotEmpty ? name : 'Category'),
          bannerTitleAr: Value(nameAr.isNotEmpty ? nameAr : 'قسم'),
          bannerSubtitle: const Value(''),
          bannerSubtitleAr: const Value(''),
          bannerBadge: const Value('FRESH'),
          bannerBadgeAr: const Value('طازج'),
          bannerDiscountText: const Value(''),
          bannerDiscountTextAr: const Value(''),
          sortOrder: Value((row['sort_order'] as num?)?.toInt() ?? 100),
          isExploreFeatured: const Value(true),
          isTrending: const Value(false),
          isActive: const Value(true),
        );
      }).toList();

      final activeIds = companions.map((c) => c.id.value).toSet();

      await _db.transaction(() async {
        await _db.batch(
          (b) => b.insertAllOnConflictUpdate(_db.categories, companions),
        );
        await (_db.update(_db.categories)
              ..where((t) => t.id.like('$_idPrefix%') & t.id.isNotIn(activeIds)))
            .write(const CategoriesCompanion(isActive: Value(false)));
      });

      return companions.length;
    } catch (error, stackTrace) {
      debugPrint('Supabase categories sync failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return 0;
    }
  }

  /// Merges active remote `brands` rows into local SQLite without deleting
  /// local seed data, hiding stale `sb_*` brands on non-empty sync.
  Future<int> syncBrands() async {
    final client = _client;
    final fetcher = fetchRemoteBrands;
    if (fetcher == null && client == null) return 0;
    try {
      final rows = fetcher != null
          ? await fetcher()
          : List<Map<String, dynamic>>.from(
              await client!.from('brands').select().eq('is_active', true),
            );
      if (rows.isEmpty) return 0;

      final companions = rows.map((row) {
        final id = _remoteId(row['id']?.toString() ?? '');
        final name = (row['name_en'] ?? row['name'] ?? '').toString().trim();
        final nameAr = (row['name_ar'] ?? name).toString().trim();
        return BrandsCompanion(
          id: Value(id),
          name: Value(name.isNotEmpty ? name : 'Brand'),
          nameAr: Value(nameAr.isNotEmpty ? nameAr : 'علامة تجارية'),
          subtitle: const Value('Partner'),
          subtitleAr: const Value('شريك'),
          bgColorHex: const Value(0xFF173146),
          textColorHex: const Value(0xFFFFFFFF),
          sortOrder: const Value(100),
          isActive: const Value(true),
        );
      }).toList();

      final activeIds = companions.map((b) => b.id.value).toSet();

      await _db.transaction(() async {
        await _db.batch(
          (b) => b.insertAllOnConflictUpdate(_db.brands, companions),
        );
        await (_db.update(_db.brands)
              ..where((t) => t.id.like('$_idPrefix%') & t.id.isNotIn(activeIds)))
            .write(const BrandsCompanion(isActive: Value(false)));
      });

      return companions.length;
    } catch (error, stackTrace) {
      debugPrint('Supabase brands sync failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return 0;
    }
  }

  /// Remote promo codes are not part of the current Supabase schema; local
  /// seeded promo codes in Drift remain active.
  Future<int> syncPromoCodes() async => 0;

  static String _remoteId(String rawId) =>
      rawId.startsWith(_idPrefix) ? rawId : '$_idPrefix$rawId';
}
