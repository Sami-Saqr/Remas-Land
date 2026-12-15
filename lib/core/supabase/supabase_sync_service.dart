import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/database/app_database.dart';
import 'package:remas_land/features/catalog/data/supabase_products_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Summary of records merged from Supabase into the local SQLite cache.
class SupabaseSyncResult {
  const SupabaseSyncResult({
    this.categories = 0,
    this.brands = 0,
    this.banners = 0,
    this.products = 0,
    this.promoCodes = 0,
  });

  final int categories;
  final int brands;
  final int banners;
  final int products;
  final int promoCodes;

  int get totalSynced =>
      categories + brands + banners + products + promoCodes;
}

/// Non-destructive sync service that merges remote Supabase tables
/// (`categories`, `brands`, `products` + `product_variants`, `home_banners`)
/// into local Drift storage while preserving all existing local seed data.
class SupabaseSyncService {
  const SupabaseSyncService({
    required this._client,
    required this._db,
    required this._productsService,
  });

  final SupabaseClient? _client;
  final AppDatabase _db;
  final SupabaseProductsService _productsService;

  static const String _idPrefix = 'sb_';

  /// Syncs all supported tables in foreign-key-safe order.
  ///
  /// Each table is synced independently so missing remote tables or offline
  /// states never crash the app or remove local test data.
  Future<SupabaseSyncResult> syncAll() async {
    if (_client == null) return const SupabaseSyncResult();
    final categoriesCount = await syncCategories();
    final brandsCount = await syncBrands();
    final syncedProducts = await _productsService.syncProductsToLocalDb();
    final bannersCount = await syncBanners();
    final promosCount = await syncPromoCodes();

    return SupabaseSyncResult(
      categories: categoriesCount,
      brands: brandsCount,
      banners: bannersCount,
      products: syncedProducts.length,
      promoCodes: promosCount,
    );
  }

  /// Merges active remote `categories` rows into local SQLite without deleting seed data.
  Future<int> syncCategories() async {
    final client = _client;
    if (client == null) return 0;
    try {
      final response = await client
          .from('categories')
          .select()
          .eq('is_active', true)
          .order('sort_order', ascending: true);
      final rows = List<Map<String, dynamic>>.from(response);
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
        );
      }).toList();

      await _db.batch((b) => b.insertAllOnConflictUpdate(_db.categories, companions));
      return companions.length;
    } catch (error, stackTrace) {
      debugPrint('Supabase categories sync failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return 0;
    }
  }

  /// Merges active remote `brands` rows into local SQLite without deleting seed data.
  Future<int> syncBrands() async {
    final client = _client;
    if (client == null) return 0;
    try {
      final response =
          await client.from('brands').select().eq('is_active', true);
      final rows = List<Map<String, dynamic>>.from(response);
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
        );
      }).toList();

      await _db.batch((b) => b.insertAllOnConflictUpdate(_db.brands, companions));
      return companions.length;
    } catch (error, stackTrace) {
      debugPrint('Supabase brands sync failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return 0;
    }
  }

  /// Merges active remote `home_banners` rows into local SQLite without deleting seed data.
  Future<int> syncBanners() async {
    final client = _client;
    if (client == null) return 0;
    try {
      final response = await client
          .from('home_banners')
          .select()
          .eq('is_active', true)
          .order('sort_order', ascending: true);
      final rows = List<Map<String, dynamic>>.from(response);
      if (rows.isEmpty) return 0;

      final localProducts = await _db.select(_db.products).get();
      final productCategoryMap = {
        for (final p in localProducts) p.id: p.categoryId,
      };

      final companions = rows.map((row) {
        final id = _remoteId(row['id']?.toString() ?? '');
        final image = (row['image_url'] ?? '').toString().trim();
        final title = (row['title'] ?? '').toString();
        final subtitle = row['subtitle']?.toString();
        final productId = row['product_id']?.toString();
        final targetCategoryId = productId != null && productId.isNotEmpty
            ? (productCategoryMap[_remoteId(productId)] ?? 'all')
            : 'all';

        return BannersCompanion(
          id: Value(id),
          badgeText: const Value('NEW'),
          badgeTextAr: const Value('جديد'),
          title: Value(title),
          titleAr: Value(title),
          subtitle: Value(subtitle),
          subtitleAr: Value(subtitle),
          ctaLabel: const Value('Shop Now'),
          ctaLabelAr: const Value('تسوق الآن'),
          targetCategoryId: Value(targetCategoryId),
          imageAsset: Value(image.isNotEmpty ? image : AppAssets.prodBuffaloMilk),
          gradientStartHex: const Value(0xFF173146),
          gradientEndHex: const Value(0xFF0A1926),
          ctaTextColorHex: const Value(0xFF173146),
          bannerType: const Value('hero'),
          sortOrder: Value((row['sort_order'] as num?)?.toInt() ?? 100),
        );
      }).toList();

      await _db.batch((b) => b.insertAllOnConflictUpdate(_db.banners, companions));
      return companions.length;
    } catch (error, stackTrace) {
      debugPrint('Supabase home_banners sync failed: $error');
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
