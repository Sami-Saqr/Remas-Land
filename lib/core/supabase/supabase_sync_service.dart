import 'dart:convert';
import 'dart:developer' as developer;

import 'package:drift/drift.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/database/app_database.dart';
import 'package:remas_land/core/supabase/supabase_parsing.dart';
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
    this.appSettings = 0,
    this.syncedProducts = const [],
  });

  final int categories;
  final int brands;
  final int banners;
  final int products;
  final int promoCodes;
  final int appSettings;
  final List<ProductEntity> syncedProducts;

  int get totalSynced =>
      categories + brands + banners + products + promoCodes + appSettings;
}

/// Non-destructive sync service that merges remote Supabase catalog, banners,
/// whitelisted display settings, and listed active promo codes into local Drift
/// storage while preserving local fallbacks and all user-owned rows.
class SupabaseSyncService {
  const SupabaseSyncService({
    required this._client,
    required this._db,
    required this._productsService,
    this.fetchRemoteCategories,
    this.fetchRemoteBrands,
    this.fetchRemoteBanners,
    this.fetchRemoteAppSettings,
    this.fetchRemotePromos,
  });

  final SupabaseClient? _client;
  final AppDatabase _db;
  final SupabaseProductsService _productsService;
  final RemoteRowsFetcher? fetchRemoteCategories;
  final RemoteRowsFetcher? fetchRemoteBrands;
  final RemoteRowsFetcher? fetchRemoteBanners;
  final RemoteRowsFetcher? fetchRemoteAppSettings;
  final RemoteRowsFetcher? fetchRemotePromos;

  /// Syncs catalog and marketing tables in foreign-key-safe order.
  Future<SupabaseSyncResult> syncAll() async {
    final categoriesCount = await syncCategories();
    final brandsCount = await syncBrands();
    final syncedProducts = await _productsService.syncProductsToLocalDb();
    final bannersCount = await syncBanners();
    final settingsCount = await syncAppSettings();
    final promosCount = await syncPromoCodes();

    return SupabaseSyncResult(
      categories: categoriesCount,
      brands: brandsCount,
      banners: bannersCount,
      products: syncedProducts.length,
      promoCodes: promosCount,
      appSettings: settingsCount,
      syncedProducts: syncedProducts,
    );
  }

  /// Merges active remote `categories` rows into local SQLite without deleting
  /// local seed data, hiding stale `sb_*` categories on non-empty sync.
  Future<int> syncCategories() async {
    final rows = await _loadRows(
      label: 'categories',
      fetcher: fetchRemoteCategories,
      query: (c) async => List<Map<String, dynamic>>.from(
        await c
            .from('categories')
            .select()
            .eq('is_active', true)
            .order('sort_order', ascending: true),
      ),
    );
    if (rows.isEmpty) return 0;

    final companions = rows.map((row) {
      final rawId = row['id']?.toString() ?? '';
      final id = SupabaseParsing.remoteId(rawId);
      final name = SupabaseParsing.textOr(
        row['name_en'],
        row['name'],
        'Category',
      );
      final nameAr = SupabaseParsing.textOr(row['name_ar'], name, 'قسم');
      final slug = SupabaseParsing.textOr(row['slug'], rawId);
      return CategoriesCompanion(
        id: Value(id),
        slug: Value(slug),
        name: Value(name),
        nameAr: Value(nameAr),
        subtitle: Value(SupabaseParsing.textOr(row['subtitle_en'], name)),
        subtitleAr: Value(SupabaseParsing.textOr(row['subtitle_ar'], nameAr)),
        imageAsset: Value(
          SupabaseParsing.textOr(
            row['image_url'],
            null,
            AppAssets.catFreshDairy,
          ),
        ),
        bannerTitle: Value(
          SupabaseParsing.textOr(row['banner_title_en'], name),
        ),
        bannerTitleAr: Value(
          SupabaseParsing.textOr(row['banner_title_ar'], nameAr),
        ),
        bannerSubtitle: Value(
          SupabaseParsing.textOr(row['banner_subtitle_en']),
        ),
        bannerSubtitleAr: Value(
          SupabaseParsing.textOr(row['banner_subtitle_ar']),
        ),
        bannerBadge: Value(
          SupabaseParsing.textOr(row['banner_badge_en'], null, 'FRESH'),
        ),
        bannerBadgeAr: Value(
          SupabaseParsing.textOr(row['banner_badge_ar'], null, 'طازج'),
        ),
        bannerDiscountText: Value(
          SupabaseParsing.textOr(row['banner_discount_text_en']),
        ),
        bannerDiscountTextAr: Value(
          SupabaseParsing.textOr(row['banner_discount_text_ar']),
        ),
        sortOrder: Value((row['sort_order'] as num?)?.toInt() ?? 100),
        isExploreFeatured: Value(
          SupabaseParsing.boolOr(row['is_explore_featured'], false),
        ),
        isTrending: Value(SupabaseParsing.boolOr(row['is_trending'], false)),
        isActive: const Value(true),
      );
    }).toList();

    final activeIds = companions.map((c) => c.id.value).toSet();
    await _db.transaction(() async {
      await _db.batch(
        (b) => b.insertAllOnConflictUpdate(_db.categories, companions),
      );
      await (_db.update(_db.categories)..where(
            (t) =>
                t.id.like('${SupabaseParsing.idPrefix}%') &
                t.id.isNotIn(activeIds),
          ))
          .write(const CategoriesCompanion(isActive: Value(false)));
    });
    return companions.length;
  }

  /// Merges active remote `brands` rows into local SQLite without deleting
  /// local seed data, hiding stale `sb_*` brands on non-empty sync.
  Future<int> syncBrands() async {
    final rows = await _loadRows(
      label: 'brands',
      fetcher: fetchRemoteBrands,
      query: (c) async => List<Map<String, dynamic>>.from(
        await c
            .from('brands')
            .select()
            .eq('is_active', true)
            .order('sort_order', ascending: true),
      ),
    );
    if (rows.isEmpty) return 0;

    final companions = rows.map((row) {
      final id = SupabaseParsing.remoteId(row['id']?.toString() ?? '');
      final name = SupabaseParsing.textOr(row['name_en'], row['name'], 'Brand');
      final nameAr = SupabaseParsing.textOr(
        row['name_ar'],
        name,
        'علامة تجارية',
      );
      return BrandsCompanion(
        id: Value(id),
        name: Value(name),
        nameAr: Value(nameAr),
        subtitle: Value(
          SupabaseParsing.textOr(row['subtitle_en'], null, 'Partner'),
        ),
        subtitleAr: Value(
          SupabaseParsing.textOr(row['subtitle_ar'], null, 'شريك'),
        ),
        bgColorHex: Value(
          SupabaseParsing.parseHexColor(row['bg_color_hex'], 0xFF173146),
        ),
        textColorHex: Value(
          SupabaseParsing.parseHexColor(row['text_color_hex'], 0xFFFFFFFF),
        ),
        sortOrder: Value((row['sort_order'] as num?)?.toInt() ?? 100),
        isActive: const Value(true),
      );
    }).toList();

    final activeIds = companions.map((b) => b.id.value).toSet();
    await _db.transaction(() async {
      await _db.batch(
        (b) => b.insertAllOnConflictUpdate(_db.brands, companions),
      );
      await (_db.update(_db.brands)..where(
            (t) =>
                t.id.like('${SupabaseParsing.idPrefix}%') &
                t.id.isNotIn(activeIds),
          ))
          .write(const BrandsCompanion(isActive: Value(false)));
    });
    return companions.length;
  }

  /// Merges active remote `home_banners` rows into local SQLite without
  /// deleting local seed banners.
  Future<int> syncBanners() async {
    final rows = await _loadRows(
      label: 'home_banners',
      fetcher: fetchRemoteBanners,
      query: (c) async => List<Map<String, dynamic>>.from(
        await c
            .from('home_banners')
            .select()
            .eq('is_active', true)
            .order('sort_order', ascending: true),
      ),
    );
    if (rows.isEmpty) return 0;

    final companions = rows.map((row) {
      final id = SupabaseParsing.remoteId(row['id']?.toString() ?? '');
      final title = SupabaseParsing.textOr(row['title']);
      final titleAr = SupabaseParsing.textOr(row['title_ar'], title);
      return BannersCompanion(
        id: Value(id),
        badgeText: Value(SupabaseParsing.textOr(row['badge_text_en'])),
        badgeTextAr: Value(SupabaseParsing.textOr(row['badge_text_ar'])),
        title: Value(title),
        titleAr: Value(titleAr),
        subtitle: Value(SupabaseParsing.nullableText(row['subtitle'])),
        subtitleAr: Value(SupabaseParsing.nullableText(row['subtitle_ar'])),
        ctaLabel: Value(
          SupabaseParsing.textOr(row['cta_label_en'], null, 'Explore'),
        ),
        ctaLabelAr: Value(
          SupabaseParsing.textOr(row['cta_label_ar'], null, 'استكشف'),
        ),
        targetCategoryId: Value(
          SupabaseParsing.textOr(row['target_category_slug'], null, 'all'),
        ),
        productId: Value(SupabaseParsing.nullableRemoteId(row['product_id'])),
        imageAsset: Value(SupabaseParsing.textOr(row['image_url'])),
        backgroundImageAsset: Value(
          SupabaseParsing.nullableText(row['background_image_url']),
        ),
        priceText: Value(SupabaseParsing.nullableText(row['price_text_en'])),
        priceTextAr: Value(SupabaseParsing.nullableText(row['price_text_ar'])),
        gradientStartHex: Value(
          SupabaseParsing.parseHexColor(row['gradient_start_hex'], 0xFF1D4ED8),
        ),
        gradientEndHex: Value(
          SupabaseParsing.parseHexColor(row['gradient_end_hex'], 0xFF2563EB),
        ),
        ctaTextColorHex: Value(
          SupabaseParsing.parseHexColor(row['cta_text_color_hex'], 0xFF1D4ED8),
        ),
        discountColorHex: Value(
          SupabaseParsing.parseNullableHexColor(row['discount_color_hex']),
        ),
        rating: Value((row['rating'] as num?)?.toDouble()),
        bannerType: Value(
          SupabaseParsing.textOr(row['banner_type'], null, 'deal'),
        ),
        sortOrder: Value((row['sort_order'] as num?)?.toInt() ?? 0),
        startsAt: Value(SupabaseParsing.parseDateTime(row['starts_at'])),
        endsAt: Value(SupabaseParsing.parseDateTime(row['ends_at'])),
        isActive: const Value(true),
      );
    }).toList();

    final activeIds = companions.map((b) => b.id.value).toSet();
    await _db.transaction(() async {
      await _db.batch(
        (b) => b.insertAllOnConflictUpdate(_db.banners, companions),
      );
      await (_db.update(_db.banners)..where(
            (t) =>
                t.id.like('${SupabaseParsing.idPrefix}%') &
                t.id.isNotIn(activeIds),
          ))
          .write(const BannersCompanion(isActive: Value(false)));
    });
    return companions.length;
  }

  /// Syncs whitelisted public `app_settings` for display only.
  ///
  /// Authoritative delivery/packaging fees and order totals must be computed
  /// on the server at checkout.
  Future<int> syncAppSettings() async {
    final rows = await _loadRows(
      label: 'app_settings',
      fetcher: fetchRemoteAppSettings,
      query: (c) async => List<Map<String, dynamic>>.from(
        await c.from('app_settings').select('key, value, updated_at'),
      ),
    );
    if (rows.isEmpty) return 0;

    final companions = rows
        .where((r) => (r['key']?.toString().trim() ?? '').isNotEmpty)
        .map(
          (r) => AppSettingsCompanion(
            key: Value(r['key'].toString().trim()),
            valueJson: Value(jsonEncode(r['value'])),
            updatedAt: Value(SupabaseParsing.parseDateTime(r['updated_at'])),
          ),
        )
        .toList();
    if (companions.isEmpty) return 0;

    await _db.batch(
      (b) => b.insertAllOnConflictUpdate(_db.appSettings, companions),
    );
    return companions.length;
  }

  /// Syncs listed, active promo codes via the display-only `get_active_promos`
  /// RPC (direct reads on `promo_codes` are denied by RLS).
  Future<int> syncPromoCodes() async {
    final rows = await _loadRows(
      label: 'promo_codes',
      fetcher: fetchRemotePromos,
      query: (c) async {
        final res = await c.rpc<List<dynamic>>('get_active_promos');
        return res
            .whereType<Map<dynamic, dynamic>>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      },
    );
    if (rows.isEmpty) return 0;

    final companions = rows
        .where((r) => (r['code']?.toString().trim() ?? '').isNotEmpty)
        .map((r) {
          final code = r['code'].toString().trim().toUpperCase();
          final title = SupabaseParsing.textOr(r['title_en'], code);
          final desc = SupabaseParsing.textOr(r['description_en']);
          return PromoCodesCompanion(
            code: Value(code),
            title: Value(title),
            titleAr: Value(SupabaseParsing.textOr(r['title_ar'], title)),
            description: Value(desc),
            descriptionAr: Value(
              SupabaseParsing.textOr(r['description_ar'], desc),
            ),
            discountType: Value(
              SupabaseParsing.textOr(r['discount_type'], null, 'fixed'),
            ),
            discountValue: Value((r['discount_value'] as num?)?.toInt() ?? 0),
            minOrderPiasters: Value(
              (r['min_order_piasters'] as num?)?.toInt() ?? 0,
            ),
            startsAt: Value(SupabaseParsing.parseDateTime(r['starts_at'])),
            endsAt: Value(SupabaseParsing.parseDateTime(r['ends_at'])),
            isRemote: const Value(true),
            isActive: const Value(true),
          );
        })
        .toList();
    if (companions.isEmpty) return 0;

    final activeCodes = companions.map((p) => p.code.value).toSet();
    await _db.transaction(() async {
      await _db.batch(
        (b) => b.insertAllOnConflictUpdate(_db.promoCodes, companions),
      );
      await (_db.update(_db.promoCodes)..where(
            (t) => t.isRemote.equals(true) & t.code.isNotIn(activeCodes),
          ))
          .write(const PromoCodesCompanion(isActive: Value(false)));
    });
    return companions.length;
  }

  Future<List<Map<String, dynamic>>> _loadRows({
    required String label,
    required RemoteRowsFetcher? fetcher,
    required Future<List<Map<String, dynamic>>> Function(SupabaseClient) query,
  }) async {
    final client = _client;
    if (fetcher == null && client == null) return const [];
    try {
      return fetcher != null ? await fetcher() : await query(client!);
    } catch (error, stackTrace) {
      developer.log(
        'Supabase $label sync failed',
        name: 'SupabaseSyncService',
        error: error,
        stackTrace: stackTrace,
      );
      return const [];
    }
  }
}
