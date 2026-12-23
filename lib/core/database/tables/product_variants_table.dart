import 'package:drift/drift.dart';

import 'package:remas_land/core/database/tables/products_table.dart';

/// Product size/weight variants synced from Supabase `product_variants`.
class ProductVariants extends Table {
  TextColumn get id => text()();
  TextColumn get productId => text().references(Products, #id)();
  TextColumn get label => text()();
  TextColumn get labelAr => text().withDefault(const Constant(''))();
  IntColumn get pricePiasters => integer()();
  IntColumn get oldPricePiasters => integer().nullable()();
  IntColumn get stock => integer().withDefault(const Constant(0))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
