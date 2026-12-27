import 'package:drift/drift.dart';

/// Partner dairy & pastry brands shown in "Shop by Brands".
class Brands extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get nameAr => text().withDefault(const Constant(''))();
  TextColumn get subtitle => text()();
  TextColumn get subtitleAr => text().withDefault(const Constant(''))();
  IntColumn get bgColorHex => integer()();
  IntColumn get textColorHex => integer()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
