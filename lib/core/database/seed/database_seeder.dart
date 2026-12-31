import 'package:drift/drift.dart';

import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/database/app_database.dart';
import 'package:remas_land/core/database/seed/seed_categories_brands_banners.dart';
import 'package:remas_land/core/database/seed/seed_products_data.dart';
import 'package:remas_land/core/storage/prefs_service.dart';

/// Idempotent first-launch database seeder for Remas Land.
class DatabaseSeeder {
  const DatabaseSeeder({required this.db, this.prefs});

  final AppDatabase db;
  final PrefsService? prefs;

  /// Seeds initial catalog, cart, wallet, orders, and account data once, and
  /// automatically refreshes catalog rows whenever [SeedProductsData] or
  /// [SeedCatalogMeta] content changes (without manually bumping seed version).
  ///
  /// Safe to invoke multiple times; skips if version and content signature match.
  Future<void> seedIfNeeded() async {
    final categories = SeedCatalogMeta.categories();
    final brands = SeedCatalogMeta.brands();
    final products = SeedProductsData.products();
    final banners = SeedCatalogMeta.banners();
    final currentSignature = _computeCatalogSignature(
      categories: categories,
      brands: brands,
      products: products,
      banners: banners,
    );

    final prefsVersion = prefs?.getSeedVersion() ?? 0;
    final storedSignature = prefs?.getSeedContentSignature();
    if (prefsVersion >= AppConstants.currentSeedVersion &&
        storedSignature == currentSignature) {
      return;
    }

    final existingCategories = await db.select(db.categories).get();
    final isFirstInstall = existingCategories.isEmpty;

    await db.transaction(() async {
      for (final category in categories) {
        await db.into(db.categories).insertOnConflictUpdate(category);
      }
      for (final brand in brands) {
        await db.into(db.brands).insertOnConflictUpdate(brand);
      }
      for (final product in products) {
        await db.into(db.products).insertOnConflictUpdate(product);
      }
      for (final banner in banners) {
        await db.into(db.banners).insertOnConflictUpdate(banner);
      }
      await _seedPromoCodes();

      if (isFirstInstall) {
        await _seedUserAndAddresses();
        await _seedWalletAndCards();
        await _seedFavorites();
        await _seedInitialCartAndOrders();
      } else {
        await _normalizeLegacyOrderNumbers();
        await _migrateImageExtensionsToWebp();
      }
    });

    await prefs?.setSeedVersion(AppConstants.currentSeedVersion);
    await prefs?.setSeedContentSignature(currentSignature);
  }

  /// Deterministic FNV-1a 32-bit hash over all seed catalog companions so any
  /// edit to product names, prices, descriptions, or images triggers re-seeding.
  static String _computeCatalogSignature({
    required List<CategoriesCompanion> categories,
    required List<BrandsCompanion> brands,
    required List<ProductsCompanion> products,
    required List<BannersCompanion> banners,
  }) {
    var hash = 0x811c9dc5;
    void mix(String value) {
      for (final unit in value.codeUnits) {
        hash ^= unit;
        hash = (hash * 0x01000193) & 0xffffffff;
      }
    }

    for (final c in categories) {
      mix(c.toString());
    }
    for (final b in brands) {
      mix(b.toString());
    }
    for (final p in products) {
      mix(p.toString());
    }
    for (final banner in banners) {
      mix(banner.toString());
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }

  /// Ensures local offline seed rows are active and hides stale remote `sb_*`
  /// rows as well as retired legacy local catalog rows.
  Future<void> ensureOfflineLocalDataActive() async {
    final activeProductIds = SeedProductsData.products()
        .map((p) => p.id.value)
        .toList();
    final activeCategoryIds = SeedCatalogMeta.categories()
        .map((c) => c.id.value)
        .toList();

    await db.transaction(() async {
      await (db.update(db.products)
            ..where((t) => t.id.isNotIn(activeProductIds)))
          .write(const ProductsCompanion(isActive: Value(false)));
      await (db.update(db.products)..where((t) => t.id.isIn(activeProductIds)))
          .write(const ProductsCompanion(isActive: Value(true)));

      await (db.update(db.categories)
            ..where((t) => t.id.isNotIn(activeCategoryIds)))
          .write(const CategoriesCompanion(isActive: Value(false)));
      await (db.update(db.categories)
            ..where((t) => t.id.isIn(activeCategoryIds)))
          .write(const CategoriesCompanion(isActive: Value(true)));

      await (db.update(db.banners)..where((t) => t.id.like('sb_%'))).write(
        const BannersCompanion(isActive: Value(false)),
      );
      await (db.update(db.banners)..where((t) => t.id.like('sb_%').not()))
          .write(const BannersCompanion(isActive: Value(true)));
    });
  }

  Future<void> _seedUserAndAddresses() async {
    await db
        .into(db.userProfiles)
        .insertOnConflictUpdate(
          const UserProfilesCompanion(
            id: Value('default'),
            fullName: Value('Kareem Tarek'),
            phone: Value('+20 100 123 4567'),
            tierLabel: Value('Baladi Milk Club • Tier 2'),
            avatarAsset: Value(AppAssets.userAvatar),
            hasMorningPass: Value(true),
            rewardsCount: Value(2),
            referralCode: Value('REMAS-KAREEM'),
          ),
        );

    await db
        .into(db.addresses)
        .insertOnConflictUpdate(
          const AddressesCompanion(
            id: Value('addr_zamalek'),
            label: Value('Home'),
            street: Value('26th of July St, Apt 12'),
            area: Value('Zamalek'),
            city: Value('Cairo'),
            etaText: Value('15-25 min'),
            isDefault: Value(true),
          ),
        );
    await db
        .into(db.addresses)
        .insertOnConflictUpdate(
          const AddressesCompanion(
            id: Value('addr_maadi'),
            label: Value('Work'),
            street: Value('Road 9, Building 44'),
            area: Value('Maadi'),
            city: Value('Cairo'),
            etaText: Value('25-35 min'),
            isDefault: Value(false),
          ),
        );
  }

  Future<void> _seedWalletAndCards() async {
    await db
        .into(db.walletAccounts)
        .insertOnConflictUpdate(
          const WalletAccountsCompanion(
            id: Value('default'),
            balancePiasters: Value(125000), // 1,250.00 EGP
            isPrivilegeActive: Value(false),
            cardLast4: Value('4829'),
            cardHolder: Value('KAREEM T.'),
            cardExpiry: Value('08/28'),
            cashbackPercent: Value(5),
          ),
        );

    final now = DateTime.now();
    await db
        .into(db.walletTransactions)
        .insertOnConflictUpdate(
          WalletTransactionsCompanion(
            id: const Value('tx_seed_1'),
            title: const Value('Dairy Restock: Baladi Buffalo Milk & Qishta'),
            subtitle: const Value('Cashback +12.25'),
            amountPiasters: const Value(-24500),
            type: const Value('purchase'),
            statusLabel: const Value('Completed'),
            createdAt: Value(now.subtract(const Duration(hours: 3))),
          ),
        );
    await db
        .into(db.walletTransactions)
        .insertOnConflictUpdate(
          WalletTransactionsCompanion(
            id: const Value('tx_seed_2'),
            title: const Value('Top-up via Fawry Outlet'),
            subtitle: const Value('Ref #93021'),
            amountPiasters: const Value(50000),
            type: const Value('topup'),
            statusLabel: const Value('Success'),
            referenceCode: const Value('#93021'),
            createdAt: Value(now.subtract(const Duration(days: 1, hours: 2))),
          ),
        );
    await db
        .into(db.walletTransactions)
        .insertOnConflictUpdate(
          WalletTransactionsCompanion(
            id: const Value('tx_seed_3'),
            title: const Value('Zamalek Patisserie: Honey Qashtouta'),
            subtitle: const Value('Remas Card'),
            amountPiasters: const Value(-18000),
            type: const Value('purchase'),
            statusLabel: const Value('Completed'),
            createdAt: Value(now.subtract(const Duration(days: 4))),
          ),
        );
    await db
        .into(db.walletTransactions)
        .insertOnConflictUpdate(
          WalletTransactionsCompanion(
            id: const Value('tx_seed_4'),
            title: const Value('Monthly Cream Loyalty Bonus'),
            subtitle: const Value('Privilege Tier'),
            amountPiasters: const Value(7500),
            type: const Value('reward'),
            statusLabel: const Value('Reward'),
            createdAt: Value(now.subtract(const Duration(days: 8))),
          ),
        );

    await db
        .into(db.savedCards)
        .insertOnConflictUpdate(
          const SavedCardsCompanion(
            id: Value('card_visa_4829'),
            brand: Value('Visa'),
            last4: Value('4829'),
            expiry: Value('08/28'),
            holderName: Value('KAREEM TAREK'),
            isDefault: Value(true),
          ),
        );
    await db
        .into(db.savedCards)
        .insertOnConflictUpdate(
          const SavedCardsCompanion(
            id: Value('card_mc_9104'),
            brand: Value('Mastercard'),
            last4: Value('9104'),
            expiry: Value('11/27'),
            holderName: Value('KAREEM TAREK'),
            isDefault: Value(false),
          ),
        );
  }

  Future<void> _seedPromoCodes() async {
    await db
        .into(db.promoCodes)
        .insertOnConflictUpdate(
          const PromoCodesCompanion(
            code: Value('FRESH15'),
            title: Value('15% Off Morning Dairy'),
            titleAr: Value('خصم ١٥٪ على ألبان الصباح'),
            description: Value('Save 15% on orders above 150 EGP'),
            descriptionAr: Value('وفر ١٥٪ على الطلبات فوق ١٥٠ ج.م'),
            discountType: Value('percent'),
            discountValue: Value(15),
            minOrderPiasters: Value(15000),
          ),
        );
    await db
        .into(db.promoCodes)
        .insertOnConflictUpdate(
          const PromoCodesCompanion(
            code: Value('FARM53'),
            title: Value('53 EGP Farmhouse Credit'),
            titleAr: Value('خصم ٥٣ ج.م رصيد المزرعة'),
            description: Value('Instant 53.00 EGP off your fresh dairy basket'),
            descriptionAr: Value('خصم فوري ٥٣.٠٠ ج.م على سلة الألبان الطازجة'),
            discountType: Value('fixed'),
            discountValue: Value(5300),
            minOrderPiasters: Value(20000),
          ),
        );
  }

  Future<void> _seedFavorites() async {
    for (final favId in const [
      'prod_buffalo_milk_1500',
      'prod_qashtouta_lotus',
      'prod_aged_rumi',
    ]) {
      await db
          .into(db.favorites)
          .insertOnConflictUpdate(FavoritesCompanion(productId: Value(favId)));
    }
  }

  Future<void> _seedInitialCartAndOrders() async {
    // 3 cart items matching Figma "Cart with Products" (4 total units across 3 SKUs)
    await db
        .into(db.cartItems)
        .insertOnConflictUpdate(
          const CartItemsCompanion(
            productId: Value('prod_buffalo_milk_1500'),
            quantity: Value(2),
          ),
        );
    await db
        .into(db.cartItems)
        .insertOnConflictUpdate(
          const CartItemsCompanion(
            productId: Value('prod_qashtouta_lotus'),
            quantity: Value(1),
          ),
        );
    await db
        .into(db.cartItems)
        .insertOnConflictUpdate(
          const CartItemsCompanion(
            productId: Value('prod_buffalo_butter_500'),
            quantity: Value(1),
          ),
        );

    final now = DateTime.now();
    await db
        .into(db.orders)
        .insertOnConflictUpdate(
          OrdersCompanion(
            id: const Value('ord_4821'),
            orderNumber: const Value('213215412354'),
            status: const Value('on_the_way'),
            addressSummary: const Value('Zamalek, 26th of July St, Cairo'),
            paymentMethod: const Value('Remas Wallet'),
            subtotalPiasters: const Value(21000),
            deliveryFeePiasters: const Value(
              AppConstants.standardDeliveryFeePiasters,
            ),
            packagingFeePiasters: const Value(
              AppConstants.coldPackagingFeePiasters,
            ),
            discountPiasters: const Value(0),
            totalPiasters: const Value(24500),
            createdAt: Value(now.subtract(const Duration(hours: 3))),
          ),
        );
    await db
        .into(db.orderItems)
        .insert(
          OrderItemsCompanion.insert(
            orderId: 'ord_4821',
            productId: 'prod_buffalo_milk_1500',
            productName: 'Remas Land Laban Rayeb Full Cream (1L)',
            productNameAr: const Value(
              'لبن رايب كامل الدسم ريماس لاند (١ لتر)',
            ),
            unitLabel: '1L · Full Cream',
            unitLabelAr: const Value('١ لتر · كامل الدسم'),
            imageAsset: AppAssets.prodBuffaloMilk,
            unitPricePiasters: 4800,
            quantity: 3,
          ),
        );
    await db
        .into(db.orderItems)
        .insert(
          OrderItemsCompanion.insert(
            orderId: 'ord_4821',
            productId: 'prod_baladi_qishta',
            productName: 'Remas Land Pasteurized Qishta (Plain & Honey)',
            productNameAr: const Value('قشطة ريماس لاند مبسترة (سادة وعسل)'),
            unitLabel: '250g Tub',
            unitLabelAr: const Value('عبوة ٢٥٠ جم'),
            imageAsset: AppAssets.prodBaladiQishta,
            unitPricePiasters: 6500,
            quantity: 1,
          ),
        );
    await db
        .into(db.orders)
        .insertOnConflictUpdate(
          OrdersCompanion(
            id: const Value('ord_4819'),
            orderNumber: const Value('213215412355'),
            status: const Value('preparing'),
            addressSummary: const Value('Zamalek, 26th of July St, Cairo'),
            paymentMethod: const Value('Cash on Delivery'),
            subtotalPiasters: const Value(14500),
            deliveryFeePiasters: const Value(
              AppConstants.standardDeliveryFeePiasters,
            ),
            packagingFeePiasters: const Value(
              AppConstants.coldPackagingFeePiasters,
            ),
            discountPiasters: const Value(0),
            totalPiasters: const Value(18000),
            createdAt: Value(now.subtract(const Duration(days: 1))),
          ),
        );
    await db
        .into(db.orderItems)
        .insert(
          OrderItemsCompanion.insert(
            orderId: 'ord_4819',
            productId: 'prod_aged_rumi',
            productName: 'Remas Land Cheddar Cheese (Smoked & Olive)',
            productNameAr: const Value('جبنة شيدر ريماس لاند (مدخنة وزيتون)'),
            unitLabel: '400g Cheddar Roll',
            unitLabelAr: const Value('رول شيدر ٤٠٠ جم'),
            imageAsset: AppAssets.prodRumiCheese,
            unitPricePiasters: 14500,
            quantity: 1,
          ),
        );
  }

  /// Converts any legacy non-numeric order numbers (e.g. `#RM-4821`) to
  /// unique 12-digit numeric order IDs.
  Future<void> _normalizeLegacyOrderNumbers() async {
    final existing = await db.select(db.orders).get();
    final digitsOnly = RegExp(r'^\d{8,}$');
    final used = existing
        .map((o) => o.orderNumber)
        .where(digitsOnly.hasMatch)
        .toSet();
    var counter = 213215412354;
    for (final order in existing) {
      if (digitsOnly.hasMatch(order.orderNumber)) continue;
      while (used.contains(counter.toString())) {
        counter++;
      }
      final nextNumber = counter.toString();
      used.add(nextNumber);
      counter++;
      await (db.update(db.orders)..where((t) => t.id.equals(order.id))).write(
        OrdersCompanion(orderNumber: Value(nextNumber)),
      );
    }
  }

  /// Rewrites stored local `assets/images/*.png` paths to `.webp` on existing
  /// installs after Batch 2 image optimization.
  Future<void> _migrateImageExtensionsToWebp() async {
    await db.customStatement(
      "UPDATE order_items SET image_asset = REPLACE(image_asset, '.png', '.webp') "
      "WHERE image_asset LIKE 'assets/images/%.png'",
    );
    await db.customStatement(
      "UPDATE user_profiles SET avatar_asset = REPLACE(avatar_asset, '.png', '.webp') "
      "WHERE avatar_asset LIKE 'assets/images/%.png'",
    );
  }
}
