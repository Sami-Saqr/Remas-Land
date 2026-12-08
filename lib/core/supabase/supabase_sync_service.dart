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
/// (`categories`, `brands`, `banners`, `products`, `promo_codes`) into local
/// Drift storage while preserving all existing local test/seed data.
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
    final bannersCount = await syncBanners();
    final syncedProducts = await _productsService.syncProductsToLocalDb();
    final promosCount = await syncPromoCodes();

    return SupabaseSyncResult(
      categories: categoriesCount,
      brands: brandsCount,
      banners: bannersCount,
      products: syncedProducts.length,
      promoCodes: promosCount,
    );
  }

  /// Merges remote `categories` rows into local SQLite without deleting seed data.
  Future<int> syncCategories() async {
    final client = _client;
    if (client == null) return 0;
    try {
      final response = await client.from('categories').select();
      final rows = List<Map<String, dynamic>>.from(response);
      if (rows.isEmpty) return 0;

      final companions = rows.map((row) {
        final rawId = row['id']?.toString() ?? '';
        final id = _remoteId(rawId);
        final name = (row['name'] ?? '').toString().trim();
        final nameAr = (row['name_ar'] ?? name).toString().trim();
        final subtitle = (row['subtitle'] ?? row['description'] ?? '').toString().trim();
        final subtitleAr = (row['subtitle_ar'] ?? row['description_ar'] ?? subtitle).toString().trim();
        final image = (row['image_url'] ?? row['image_asset'] ?? '').toString().trim();

        return CategoriesCompanion(
          id: Value(id),
          name: Value(name.isNotEmpty ? name : 'Category'),
          nameAr: Value(nameAr.isNotEmpty ? nameAr : 'قسم'),
          subtitle: Value(subtitle),
          subtitleAr: Value(subtitleAr),
          imageAsset: Value(image.isNotEmpty ? image : AppAssets.catFreshDairy),
          bannerTitle: Value((row['banner_title'] ?? name).toString()),
          bannerTitleAr: Value((row['banner_title_ar'] ?? nameAr).toString()),
          bannerSubtitle: Value((row['banner_subtitle'] ?? subtitle).toString()),
          bannerSubtitleAr: Value((row['banner_subtitle_ar'] ?? subtitleAr).toString()),
          bannerBadge: Value((row['banner_badge'] ?? 'FRESH').toString()),
          bannerBadgeAr: Value((row['banner_badge_ar'] ?? 'طازج').toString()),
          bannerDiscountText: Value((row['banner_discount_text'] ?? '').toString()),
          bannerDiscountTextAr: Value((row['banner_discount_text_ar'] ?? '').toString()),
          sortOrder: Value((row['sort_order'] as num?)?.toInt() ?? 100),
          isExploreFeatured: Value((row['is_explore_featured'] as bool?) ?? true),
          isTrending: Value((row['is_trending'] as bool?) ?? false),
        );
      }).toList();

      await _db.batch((b) => b.insertAllOnConflictUpdate(_db.categories, companions));
      return companions.length;
    } catch (error) {
      debugPrint('Supabase categories sync skipped: $error');
      return 0;
    }
  }

  /// Merges remote `brands` rows into local SQLite without deleting seed data.
  Future<int> syncBrands() async {
    final client = _client;
    if (client == null) return 0;
    try {
      final response = await client.from('brands').select();
      final rows = List<Map<String, dynamic>>.from(response);
      if (rows.isEmpty) return 0;

      final companions = rows.map((row) {
        final id = _remoteId(row['id']?.toString() ?? '');
        final name = (row['name'] ?? '').toString().trim();
        final nameAr = (row['name_ar'] ?? name).toString().trim();
        return BrandsCompanion(
          id: Value(id),
          name: Value(name.isNotEmpty ? name : 'Brand'),
          nameAr: Value(nameAr.isNotEmpty ? nameAr : 'علامة تجارية'),
          subtitle: Value((row['subtitle'] ?? 'Partner').toString()),
          subtitleAr: Value((row['subtitle_ar'] ?? 'شريك').toString()),
          bgColorHex: Value((row['bg_color_hex'] as num?)?.toInt() ?? 0xFF173146),
          textColorHex: Value((row['text_color_hex'] as num?)?.toInt() ?? 0xFFFFFFFF),
          sortOrder: Value((row['sort_order'] as num?)?.toInt() ?? 100),
        );
      }).toList();

      await _db.batch((b) => b.insertAllOnConflictUpdate(_db.brands, companions));
      return companions.length;
    } catch (error) {
      debugPrint('Supabase brands sync skipped: $error');
      return 0;
    }
  }

  /// Merges remote `banners` rows into local SQLite without deleting seed data.
  Future<int> syncBanners() async {
    final client = _client;
    if (client == null) return 0;
    try {
      final response = await client.from('banners').select();
      final rows = List<Map<String, dynamic>>.from(response);
      if (rows.isEmpty) return 0;

      final companions = rows.map((row) {
        final id = _remoteId(row['id']?.toString() ?? '');
        final image = (row['image_url'] ?? row['image_asset'] ?? '').toString().trim();
        final title = (row['title'] ?? '').toString();
        return BannersCompanion(
          id: Value(id),
          badgeText: Value((row['badge_text'] ?? 'NEW').toString()),
          badgeTextAr: Value((row['badge_text_ar'] ?? 'جديد').toString()),
          title: Value(title),
          titleAr: Value((row['title_ar'] ?? title).toString()),
          subtitle: Value(row['subtitle']?.toString()),
          subtitleAr: Value(row['subtitle_ar']?.toString()),
          ctaLabel: Value((row['cta_label'] ?? 'Shop Now').toString()),
          ctaLabelAr: Value((row['cta_label_ar'] ?? 'تسوق الآن').toString()),
          targetCategoryId: Value((row['target_category_id'] ?? 'all').toString()),
          imageAsset: Value(image.isNotEmpty ? image : AppAssets.prodBuffaloMilk),
          gradientStartHex:
              Value((row['gradient_start_hex'] as num?)?.toInt() ?? 0xFF173146),
          gradientEndHex:
              Value((row['gradient_end_hex'] as num?)?.toInt() ?? 0xFF0A1926),
          ctaTextColorHex:
              Value((row['cta_text_color_hex'] as num?)?.toInt() ?? 0xFF173146),
          bannerType: Value((row['banner_type'] ?? 'hero').toString()),
          sortOrder: Value((row['sort_order'] as num?)?.toInt() ?? 100),
        );
      }).toList();

      await _db.batch((b) => b.insertAllOnConflictUpdate(_db.banners, companions));
      return companions.length;
    } catch (error) {
      debugPrint('Supabase banners sync skipped: $error');
      return 0;
    }
  }

  /// Merges remote `promo_codes` rows into local SQLite without deleting seed data.
  Future<int> syncPromoCodes() async {
    final client = _client;
    if (client == null) return 0;
    try {
      final response = await client
          .from('promo_codes')
          .select()
          .eq('is_active', true);
      final rows = List<Map<String, dynamic>>.from(response);
      if (rows.isEmpty) return 0;

      final companions = rows.map((row) {
        final code = (row['code'] ?? '').toString().trim().toUpperCase();
        final discountType = (row['discount_type'] ?? 'percent').toString();
        final rawDiscount = (row['discount_value'] as num?) ?? 0;
        final discountValue = discountType == 'fixed'
            ? (rawDiscount * 100).round()
            : rawDiscount.round();
        final minOrder = ((row['min_order'] as num?) ?? 0) * 100;

        return PromoCodesCompanion(
          code: Value(code),
          title: Value((row['title'] ?? code).toString()),
          titleAr: Value((row['title_ar'] ?? row['title'] ?? code).toString()),
          description: Value((row['description'] ?? 'Special discount').toString()),
          descriptionAr: Value((row['description_ar'] ?? 'خصم خاص').toString()),
          discountType: Value(discountType),
          discountValue: Value(discountValue),
          minOrderPiasters: Value(minOrder.round()),
          isActive: Value((row['is_active'] as bool?) ?? true),
        );
      }).where((c) => c.code.value.isNotEmpty).toList();

      if (companions.isEmpty) return 0;
      await _db.batch((b) => b.insertAllOnConflictUpdate(_db.promoCodes, companions));
      return companions.length;
    } catch (error) {
      debugPrint('Supabase promo_codes sync skipped: $error');
      return 0;
    }
  }

  static String _remoteId(String rawId) =>
      rawId.startsWith(_idPrefix) ? rawId : '$_idPrefix$rawId';
}
