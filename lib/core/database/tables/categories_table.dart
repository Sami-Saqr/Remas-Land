import 'package:drift/drift.dart';

/// Product categories and aisle metadata table.
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get slug => text().withDefault(const Constant(''))();
  TextColumn get name => text()();
  TextColumn get nameAr => text().withDefault(const Constant(''))();
  TextColumn get subtitle => text()();
  TextColumn get subtitleAr => text().withDefault(const Constant(''))();
  TextColumn get imageAsset => text()();
  TextColumn get bannerTitle => text()();
  TextColumn get bannerTitleAr => text().withDefault(const Constant(''))();
  TextColumn get bannerSubtitle => text()();
  TextColumn get bannerSubtitleAr => text().withDefault(const Constant(''))();
  TextColumn get bannerBadge => text()();
  TextColumn get bannerBadgeAr => text().withDefault(const Constant(''))();
  TextColumn get bannerDiscountText => text()();
  TextColumn get bannerDiscountTextAr =>
      text().withDefault(const Constant(''))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isExploreFeatured =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get isTrending => boolean().withDefault(const Constant(false))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
