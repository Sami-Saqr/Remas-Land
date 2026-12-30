import 'package:drift/drift.dart';

/// Promotional hero banners and curated deal cards on Home.
class Banners extends Table {
  TextColumn get id => text()();
  TextColumn get badgeText => text()();
  TextColumn get badgeTextAr => text().withDefault(const Constant(''))();
  TextColumn get title => text()();
  TextColumn get titleAr => text().withDefault(const Constant(''))();
  TextColumn get subtitle => text().nullable()();
  TextColumn get subtitleAr => text().nullable()();
  TextColumn get ctaLabel => text()();
  TextColumn get ctaLabelAr => text().withDefault(const Constant(''))();
  TextColumn get targetCategoryId => text()();
  TextColumn get productId => text().nullable()();
  TextColumn get imageAsset => text()();
  TextColumn get backgroundImageAsset => text().nullable()();
  TextColumn get priceText => text().nullable()();
  TextColumn get priceTextAr => text().nullable()();
  IntColumn get gradientStartHex => integer()();
  IntColumn get gradientEndHex => integer()();
  IntColumn get ctaTextColorHex => integer()();
  IntColumn get discountColorHex => integer().nullable()();
  RealColumn get rating => real().nullable()();
  TextColumn get bannerType =>
      text()(); // 'hero', 'cover', 'deal', 'offer_card'
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get startsAt => dateTime().nullable()();
  DateTimeColumn get endsAt => dateTime().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
