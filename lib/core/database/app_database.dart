import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/database/daos/account_dao.dart';
import 'package:remas_land/core/database/daos/cart_dao.dart';
import 'package:remas_land/core/database/daos/catalog_dao.dart';
import 'package:remas_land/core/database/daos/orders_dao.dart';
import 'package:remas_land/core/database/daos/wallet_dao.dart';
import 'package:remas_land/core/database/tables/tables.dart';

part 'app_database.g.dart';

/// Local SQLite database powered by Drift for Remas Land.
@DriftDatabase(
  tables: [
    AppSettings,
    Categories,
    Brands,
    Products,
    ProductVariants,
    Banners,
    CartItems,
    Favorites,
    Addresses,
    Orders,
    OrderItems,
    WalletAccounts,
    WalletTransactions,
    SavedCards,
    PromoCodes,
    UserProfiles,
  ],
  daos: [
    CatalogDao,
    CartDao,
    OrdersDao,
    WalletDao,
    AccountDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Constructor for unit tests using an in-memory [QueryExecutor].
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(categories, categories.nameAr);
            await m.addColumn(categories, categories.subtitleAr);
            await m.addColumn(categories, categories.bannerTitleAr);
            await m.addColumn(categories, categories.bannerSubtitleAr);
            await m.addColumn(categories, categories.bannerBadgeAr);
            await m.addColumn(categories, categories.bannerDiscountTextAr);
            await m.addColumn(brands, brands.nameAr);
            await m.addColumn(brands, brands.subtitleAr);
            await m.addColumn(products, products.nameAr);
            await m.addColumn(products, products.subtitleAr);
            await m.addColumn(products, products.descriptionAr);
            await m.addColumn(products, products.farmLabelAr);
            await m.addColumn(products, products.unitLabelAr);
            await m.addColumn(products, products.badgeTextAr);
            await m.addColumn(banners, banners.badgeTextAr);
            await m.addColumn(banners, banners.titleAr);
            await m.addColumn(banners, banners.subtitleAr);
            await m.addColumn(banners, banners.ctaLabelAr);
            await m.addColumn(promoCodes, promoCodes.titleAr);
            await m.addColumn(promoCodes, promoCodes.descriptionAr);
            await m.addColumn(orderItems, orderItems.productNameAr);
            await m.addColumn(orderItems, orderItems.unitLabelAr);
          }
          if (from < 3) {
            await m.addColumn(categories, categories.isActive);
            await m.addColumn(brands, brands.isActive);
            await m.addColumn(products, products.isActive);
          }
          if (from < 4) {
            await m.createTable(appSettings);
            await m.createTable(productVariants);
            await m.addColumn(categories, categories.slug);
            await m.alterTable(TableMigration(products));
            await m.addColumn(banners, banners.productId);
            await m.addColumn(banners, banners.backgroundImageAsset);
            await m.addColumn(banners, banners.priceText);
            await m.addColumn(banners, banners.priceTextAr);
            await m.addColumn(banners, banners.discountColorHex);
            await m.addColumn(banners, banners.rating);
            await m.addColumn(banners, banners.startsAt);
            await m.addColumn(banners, banners.endsAt);
            await m.addColumn(banners, banners.isActive);
            await m.addColumn(promoCodes, promoCodes.startsAt);
            await m.addColumn(promoCodes, promoCodes.endsAt);
            await m.addColumn(promoCodes, promoCodes.isRemote);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, AppConstants.databaseFileName));
    return NativeDatabase.createInBackground(file);
  });
}
