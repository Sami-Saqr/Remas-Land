import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remas_land/core/database/app_database.dart';
import 'package:remas_land/core/database/seed/database_seeder.dart';
import 'package:remas_land/core/storage/prefs_service.dart';
import 'package:remas_land/core/supabase/supabase_sync_service.dart';
import 'package:remas_land/features/cart/data/cart_repository_impl.dart';
import 'package:remas_land/features/cart/data/orders_repository_impl.dart';
import 'package:remas_land/features/catalog/data/catalog_repository_impl.dart';
import 'package:remas_land/features/catalog/data/supabase_products_service.dart';
import 'package:remas_land/features/search/data/search_repository_impl.dart';
import 'package:remas_land/features/search/domain/search_query_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase db;
  late PrefsService prefs;
  late DatabaseSeeder seeder;

  final sampleCategories = <Map<String, dynamic>>[
    {
      'id': 'cat-milk-uuid',
      'slug': 'milk',
      'name_en': 'Milk',
      'name_ar': 'حليب ورايب',
      'subtitle_en': 'Pure Buffalo',
      'subtitle_ar': 'جاموسي طبيعي',
      'image_url': 'https://example.com/milk.png',
      'sort_order': 1,
      'is_explore_featured': true,
      'is_trending': true,
      'is_active': true,
    },
    {
      'id': 'cat-desserts-uuid',
      'slug': 'desserts',
      'name_en': 'Desserts',
      'name_ar': 'حلويات',
      'subtitle_en': 'Qashtouta',
      'subtitle_ar': 'حلويات',
      'image_url': 'https://example.com/desserts.png',
      'sort_order': 2,
      'is_explore_featured': true,
      'is_trending': true,
      'is_active': true,
    },
    {
      'id': 'cat-butter-uuid',
      'slug': 'butter-cream',
      'name_en': 'Butter & Cream',
      'name_ar': 'زبدة وقشطة',
      'subtitle_en': 'Golden Baladi',
      'subtitle_ar': 'بلدي ذهبية',
      'image_url': 'https://example.com/butter.png',
      'sort_order': 3,
      'is_explore_featured': true,
      'is_trending': true,
      'is_active': true,
    },
  ];

  final sampleBrands = <Map<String, dynamic>>[
    {
      'id': 'brand-remas-uuid',
      'name_en': 'Remas Lab',
      'name_ar': 'معمل ريماس',
      'subtitle_en': 'Artisanal',
      'subtitle_ar': 'حرفي أصيل',
      'bg_color_hex': '#2563EB',
      'text_color_hex': '#FFFFFF',
      'sort_order': 7,
      'is_active': true,
    },
  ];

  final sampleBanners = <Map<String, dynamic>>[
    {
      'id': 'ban-cover-1',
      'title': 'More Taste .. Better Price',
      'title_ar': 'طعم أكثر .. بسعر أقل',
      'subtitle': 'Enjoy deals.',
      'subtitle_ar': 'استمتع بالعروض.',
      'badge_text_en': 'Up To 10% Off',
      'badge_text_ar': 'خصم حتى 10%',
      'cta_label_en': 'Buy Now',
      'cta_label_ar': 'اشترِ الآن',
      'target_category_slug': 'all',
      'image_url': 'https://example.com/cover.png',
      'background_image_url': 'https://example.com/bg.png',
      'discount_color_hex': '#E0A839',
      'banner_type': 'cover',
      'sort_order': 1,
      'is_active': true,
    },
    {
      'id': 'ban-offer-1',
      'image_url': 'https://example.com/offer.png',
      'target_category_slug': 'offers',
      'banner_type': 'offer_card',
      'rating': null,
      'sort_order': 1,
      'is_active': true,
    },
  ];

  final sampleSettings = <Map<String, dynamic>>[
    {'key': 'delivery_fee_piasters', 'value': 3000},
    {'key': 'cold_packaging_fee_piasters', 'value': 1200},
  ];

  final samplePromos = <Map<String, dynamic>>[
    {
      'code': 'REMOTE20',
      'title_en': '20% Off Remote',
      'title_ar': 'خصم ٢٠٪',
      'description_en': 'Save 20% online',
      'description_ar': 'وفر ٢٠٪',
      'discount_type': 'percent',
      'discount_value': 20,
      'min_order_piasters': 10000,
    },
  ];

  List<Map<String, dynamic>> sampleProducts({bool includeQishta = true}) => [
        {
          'id': 'prod-milk-uuid',
          'category_id': 'cat-milk-uuid',
          'brand_id': 'brand-remas-uuid',
          'name_en': 'Laban Rayeb Full Cream (1L)',
          'name_ar': 'لبن رايب كامل الدسم ريماس لاند (١ لتر)',
          'subtitle_en': '1L Full Cream Bottle',
          'subtitle_ar': 'زجاجة ١ لتر كاملة الدسم',
          'description_en': '100% natural Laban Rayeb.',
          'description_ar': 'لبن رايب طبيعي ١٠٠٪.',
          'farm_label_en': 'Remas Land · 100% Natural',
          'farm_label_ar': 'ريماس لاند · طبيعي ١٠٠٪',
          'badge_text_en': '100% Natural',
          'badge_text_ar': 'طبيعي ١٠٠٪',
          'badge_tone': 'primary',
          'is_spotlight': true,
          'is_popular': true,
          'is_special_offer': false,
          'rating': null,
          'review_count': null,
          'image_url': 'https://example.com/rayeb.png',
          'is_active': true,
          'product_variants': [
            {
              'id': 'var-1',
              'label': '1L · Full Cream',
              'label_ar': '١ لتر · كامل الدسم',
              'price': 48.0,
              'old_price': null,
              'stock': 50,
              'sort_order': 1,
              'is_default': true,
              'is_active': true,
            },
          ],
        },
        {
          'id': 'prod-sheklata-uuid',
          'category_id': 'cat-desserts-uuid',
          'brand_id': 'brand-remas-uuid',
          'name_en': 'Sheklata Chocolate Hazelnut',
          'name_ar': 'شيكولاتة ريماس لاند بالبندق',
          'description_en': 'Chocolate hazelnut cream.',
          'description_ar': 'كريمة شيكولاتة بالبندق.',
          'is_special_offer': true,
          'rating': null,
          'review_count': null,
          'image_url': 'https://example.com/sheklata.png',
          'is_active': true,
          'product_variants': [
            {
              'id': 'var-2',
              'label': '350g Glass Jar',
              'label_ar': 'برطمان ٣٥٠ جم',
              'price': 75.0,
              'old_price': 90.0,
              'stock': 50,
              'sort_order': 1,
              'is_default': true,
              'is_active': true,
            },
          ],
        },
        if (includeQishta)
          {
            'id': 'prod-qishta-uuid',
            'category_id': 'cat-butter-uuid',
            'brand_id': 'brand-remas-uuid',
            'name_en': 'Pasteurized Qishta (Plain & Honey)',
            'name_ar': 'قشطة ريماس لاند مبسترة (سادة وعسل)',
            'description_en': 'Velvety pasteurized qishta.',
            'description_ar': 'قشطة مبسترة ناعمة.',
            'rating': null,
            'review_count': null,
            'image_url': 'https://example.com/qishta.png',
            'is_active': true,
            'product_variants': [
              {
                'id': 'var-3',
                'label': '250g Tub',
                'label_ar': 'عبوة ٢٥٠ جم',
                'price': 65.0,
                'old_price': null,
                'stock': 50,
                'sort_order': 1,
                'is_default': true,
                'is_active': true,
              },
            ],
          },
      ];

  SupabaseSyncService buildSyncService({
    RemoteRowsFetcher? fetchCategories,
    RemoteRowsFetcher? fetchBrands,
    RemoteRowsFetcher? fetchProducts,
    RemoteRowsFetcher? fetchBanners,
    RemoteRowsFetcher? fetchSettings,
    RemoteRowsFetcher? fetchPromos,
  }) {
    final productsService = SupabaseProductsService(
      client: null,
      db: db,
      fetchRemoteProducts: fetchProducts,
    );
    return SupabaseSyncService(
      client: null,
      db: db,
      productsService: productsService,
      fetchRemoteCategories: fetchCategories,
      fetchRemoteBrands: fetchBrands,
      fetchRemoteBanners: fetchBanners,
      fetchRemoteAppSettings: fetchSettings,
      fetchRemotePromos: fetchPromos,
    );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final sharedPrefs = await SharedPreferences.getInstance();
    prefs = PrefsService(sharedPrefs);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    seeder = DatabaseSeeder(db: db, prefs: prefs);
  });

  tearDown(() async {
    await db.close();
  });

  test('offline first launch keeps all local seed catalog and banners',
      () async {
    await seeder.seedIfNeeded();

    final syncService = buildSyncService();
    final result = await syncService.syncAll();

    expect(result.totalSynced, 0);

    final categories = await db.catalogDao.watchCategories().first;
    final brands = await db.catalogDao.watchBrands().first;
    final products = await db.catalogDao.watchAllProducts().first;
    final banners = await db.catalogDao.watchBanners().first;

    expect(categories.length, 9);
    expect(brands.length, 7);
    expect(products.length, 13);
    expect(banners.length, 5);
    expect(products.every((p) => !p.id.startsWith('sb_')), isTrue);
  });

  test(
    'successful sync hides local seed rows without duplicates, keeps local banners, and hides/reactivates stale sb_ products',
    () async {
      await seeder.seedIfNeeded();

      var includeQishta = true;
      final syncService = buildSyncService(
        fetchCategories: () async => sampleCategories,
        fetchBrands: () async => sampleBrands,
        fetchProducts: () async => sampleProducts(includeQishta: includeQishta),
      );

      final first = await syncService.syncAll();
      expect(first.categories, 3);
      expect(first.brands, 1);
      expect(first.products, 3);
      expect(first.banners, 0);

      // Re-running sync must remain duplicate-free.
      final second = await syncService.syncAll();
      expect(second.products, 3);

      final visibleCategories = await db.catalogDao.watchCategories().first;
      final visibleBrands = await db.catalogDao.watchBrands().first;
      final visibleProducts = await db.catalogDao.watchAllProducts().first;
      final visibleBanners = await db.catalogDao.watchBanners().first;

      expect(visibleCategories.map((c) => c.id), [
        'sb_cat-milk-uuid',
        'sb_cat-desserts-uuid',
        'sb_cat-butter-uuid',
      ]);
      expect(visibleBrands.map((b) => b.id), ['sb_brand-remas-uuid']);
      expect(visibleProducts.length, 3);
      expect(visibleProducts.every((p) => p.id.startsWith('sb_')), isTrue);

      // Local banners are preserved untouched.
      expect(visibleBanners.length, 5);
      expect(visibleBanners.every((b) => !b.id.startsWith('sb_')), isTrue);

      // Search also respects sb_ filtering.
      final searchRepo = SearchRepositoryImpl(db.catalogDao);
      final milkSearch = await searchRepo.searchProducts(
        const SearchQueryEntity(keyword: 'Laban Rayeb'),
      );
      expect(milkSearch.length, 1);
      expect(milkSearch.first.id, 'sb_prod-milk-uuid');

      // Add stale-to-be sb_ product to cart & favorites before deactivation.
      await db.cartDao.addOrIncrement('sb_prod-qishta-uuid');
      await db.catalogDao.toggleFavorite('sb_prod-qishta-uuid');

      // Simulate product deactivated on Supabase.
      includeQishta = false;
      await syncService.syncAll();

      final afterDeactivate = await db.catalogDao.watchAllProducts().first;
      expect(afterDeactivate.length, 2);
      expect(
        afterDeactivate.any((p) => p.id == 'sb_prod-qishta-uuid'),
        isFalse,
      );

      // Row still exists in SQLite with isActive == false, and cart/favorites were NOT deleted.
      final rawQishta =
          await db.catalogDao.getProductById('sb_prod-qishta-uuid');
      expect(rawQishta, isNotNull);
      expect(rawQishta!.isActive, isFalse);

      final cartRows = await db.select(db.cartItems).get();
      expect(
        cartRows.any((c) => c.productId == 'sb_prod-qishta-uuid'),
        isTrue,
      );
      final favRows = await db.select(db.favorites).get();
      expect(
        favRows.any((f) => f.productId == 'sb_prod-qishta-uuid'),
        isTrue,
      );

      // Hidden from Favorites list while inactive.
      final visibleFavs = await db.catalogDao.watchFavoriteProducts().first;
      expect(
        visibleFavs.any((p) => p.id == 'sb_prod-qishta-uuid'),
        isFalse,
      );

      // Reactivate product on Supabase and sync again.
      includeQishta = true;
      await syncService.syncAll();

      final afterReactivate = await db.catalogDao.watchAllProducts().first;
      expect(afterReactivate.length, 3);
      expect(
        afterReactivate.any((p) => p.id == 'sb_prod-qishta-uuid'),
        isTrue,
      );
      final favsAfterReactivate =
          await db.catalogDao.watchFavoriteProducts().first;
      expect(
        favsAfterReactivate.any((p) => p.id == 'sb_prod-qishta-uuid'),
        isTrue,
      );
    },
  );

  test(
    'failed or empty sync keeps local seed on first launch and keeps cached sb_ rows after prior sync',
    () async {
      await seeder.seedIfNeeded();

      // Case 1: first sync throws error -> local seed remains visible.
      final failingSync = buildSyncService(
        fetchCategories: () async => throw Exception('Network unreachable'),
        fetchBrands: () async => throw Exception('Network unreachable'),
        fetchProducts: () async => throw Exception('Network unreachable'),
      );
      final failedFirst = await failingSync.syncAll();
      expect(failedFirst.totalSynced, 0);
      expect((await db.catalogDao.watchAllProducts().first).length, 13);
      expect((await db.catalogDao.watchCategories().first).length, 9);

      // Case 2: sync succeeds once.
      final workingSync = buildSyncService(
        fetchCategories: () async => sampleCategories,
        fetchBrands: () async => sampleBrands,
        fetchProducts: () async => sampleProducts(),
      );
      await workingSync.syncAll();
      expect((await db.catalogDao.watchAllProducts().first).length, 3);

      // Case 3: subsequent sync fails or returns empty -> cached sb_ rows stay visible.
      await failingSync.syncAll();
      expect((await db.catalogDao.watchAllProducts().first).length, 3);

      final emptySync = buildSyncService(
        fetchCategories: () async => const [],
        fetchBrands: () async => const [],
        fetchProducts: () async => const [],
      );
      await emptySync.syncAll();
      expect((await db.catalogDao.watchAllProducts().first).length, 3);
      expect((await db.catalogDao.watchCategories().first).length, 3);
    },
  );

  test(
    'sync remaps prod_ cart and favorites to sb_ IDs (merging quantities) and reorder uses sb_ IDs',
    () async {
      await seeder.seedIfNeeded();

      // Seeded cart already has prod_buffalo_milk_1500 (qty 2),
      // prod_qashtouta_lotus (qty 1), prod_buffalo_butter_500 (qty 1).
      // Also pre-insert sb_prod-milk-uuid to ensure quantities merge cleanly.
      await db.into(db.categories).insert(
            CategoriesCompanion.insert(
              id: 'sb_cat-milk-uuid',
              name: 'Milk',
              subtitle: 'Milk',
              imageAsset: 'https://example.com/milk.png',
              bannerTitle: 'Milk',
              bannerSubtitle: '',
              bannerBadge: 'FRESH',
              bannerDiscountText: '',
            ),
          );
      await db.into(db.brands).insert(
            BrandsCompanion.insert(
              id: 'sb_brand-remas-uuid',
              name: 'Remas Lab',
              subtitle: 'Partner',
              bgColorHex: 0xFF173146,
              textColorHex: 0xFFFFFFFF,
            ),
          );
      await db.into(db.products).insert(
            ProductsCompanion.insert(
              id: 'sb_prod-milk-uuid',
              name: 'Remas Land Laban Rayeb Full Cream (1L)',
              subtitle: '1L',
              description: 'desc',
              categoryId: 'sb_cat-milk-uuid',
              brandId: 'sb_brand-remas-uuid',
              farmLabel: 'Remas Land',
              unitLabel: '1L · Full Cream',
              pricePiasters: 4800,
              imageAsset: 'https://example.com/rayeb.png',
            ),
          );
      await db.into(db.cartItems).insert(
            CartItemsCompanion.insert(
              productId: 'sb_prod-milk-uuid',
              quantity: const Value(1),
            ),
          );
      await db.into(db.favorites).insert(
            FavoritesCompanion.insert(productId: 'sb_prod-milk-uuid'),
          );

      final syncService = buildSyncService(
        fetchCategories: () async => sampleCategories,
        fetchBrands: () async => sampleBrands,
        fetchProducts: () async => sampleProducts(),
      );
      await syncService.syncAll();

      // Cart remapped prod_ -> sb_ with merged qty (2 + 1 = 3 for milk).
      final cartRows = await db.select(db.cartItems).get();
      final cartMap = {for (final c in cartRows) c.productId: c.quantity};
      expect(cartMap['sb_prod-milk-uuid'], 3);
      expect(cartMap['sb_prod-sheklata-uuid'], 1);
      // Unmatched prod_ item was NOT deleted.
      expect(cartMap['prod_buffalo_butter_500'], 1);
      expect(cartMap.containsKey('prod_buffalo_milk_1500'), isFalse);
      expect(cartMap.containsKey('prod_qashtouta_lotus'), isFalse);

      // Favorites remapped prod_ -> sb_ without duplicates.
      final catalogRepo = CatalogRepositoryImpl(db.catalogDao);
      final favIds = await catalogRepo.watchFavoriteIds().first;
      expect(favIds.contains('sb_prod-milk-uuid'), isTrue);
      expect(favIds.contains('sb_prod-sheklata-uuid'), isTrue);
      expect(favIds.contains('prod_aged_rumi'), isTrue); // unmatched preserved
      expect(favIds.contains('prod_buffalo_milk_1500'), isFalse);
      expect(favIds.contains('prod_qashtouta_lotus'), isFalse);

      // Reorder an existing order containing prod_ IDs -> adds sb_ IDs to cart.
      final cartRepo = CartRepositoryImpl(
        cartDao: db.cartDao,
        catalogDao: db.catalogDao,
        prefs: prefs,
      );
      addTearDown(cartRepo.dispose);

      final ordersRepo = OrdersRepositoryImpl(
        ordersDao: db.ordersDao,
        cartDao: db.cartDao,
        cartRepository: cartRepo,
        prefs: prefs,
        catalogDao: db.catalogDao,
      );

      await cartRepo.clearCart();
      final orders = await ordersRepo.watchOrders().first;
      final ord4821 = orders.firstWhere((o) => o.id == 'ord_4821');
      await ordersRepo.reorder(ord4821);

      final reorderedRows = await db.select(db.cartItems).get();
      final reorderedMap = {
        for (final c in reorderedRows) c.productId: c.quantity,
      };
      expect(reorderedMap['sb_prod-milk-uuid'], 3);
      expect(reorderedMap['sb_prod-qishta-uuid'], 1);
      expect(reorderedMap.containsKey('prod_buffalo_milk_1500'), isFalse);
      expect(reorderedMap.containsKey('prod_baladi_qishta'), isFalse);
    },
  );

  test(
    'syncs banners, app_settings, get_active_promos, and category slugs (all/offers/slug)',
    () async {
      await seeder.seedIfNeeded();

      final syncService = buildSyncService(
        fetchCategories: () async => sampleCategories,
        fetchBrands: () async => sampleBrands,
        fetchProducts: () async => sampleProducts(),
        fetchBanners: () async => sampleBanners,
        fetchSettings: () async => sampleSettings,
        fetchPromos: () async => samplePromos,
      );

      final result = await syncService.syncAll();
      expect(result.banners, 2);
      expect(result.appSettings, 2);
      expect(result.promoCodes, 1);

      // Re-sync creates zero duplicates.
      await syncService.syncAll();
      final visibleBanners = await db.catalogDao.watchBanners().first;
      expect(visibleBanners.length, 2);
      expect(visibleBanners.every((b) => b.id.startsWith('sb_')), isTrue);

      // Virtual slugs 'all' and 'offers' plus category slug 'desserts' resolve properly.
      final allProds = await db.catalogDao.watchProductsByCategory('all').first;
      expect(allProds.length, 3);
      expect(allProds.every((p) => p.rating == null), isTrue);

      final offersProds =
          await db.catalogDao.watchProductsByCategory('offers').first;
      expect(offersProds.map((p) => p.id), ['sb_prod-sheklata-uuid']);

      final dessertProds =
          await db.catalogDao.watchProductsByCategory('desserts').first;
      expect(dessertProds.map((p) => p.id), ['sb_prod-sheklata-uuid']);

      // Display-only app_settings & RPC promos override defaults in CartRepositoryImpl.
      final cartRepo = CartRepositoryImpl(
        cartDao: db.cartDao,
        catalogDao: db.catalogDao,
        prefs: prefs,
      );
      addTearDown(cartRepo.dispose);

      final summary = await cartRepo.watchCartSummary().first;
      expect(summary.deliveryFeePiasters, 3000);
      expect(summary.packagingFeePiasters, 1200);

      final promos = await cartRepo.watchAvailablePromos().first;
      expect(promos.map((p) => p.code), ['REMOTE20']);
    },
  );
}
