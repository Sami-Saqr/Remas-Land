import 'package:drift/drift.dart';

/// Promotional discount codes usable in Cart.
class PromoCodes extends Table {
  TextColumn get code => text()();
  TextColumn get title => text()();
  TextColumn get titleAr => text().withDefault(const Constant(''))();
  TextColumn get description => text()();
  TextColumn get descriptionAr => text().withDefault(const Constant(''))();
  TextColumn get discountType => text()(); // 'fixed' or 'percent'
  IntColumn get discountValue => integer()();
  IntColumn get minOrderPiasters => integer().withDefault(const Constant(0))();
  DateTimeColumn get startsAt => dateTime().nullable()();
  DateTimeColumn get endsAt => dateTime().nullable()();
  BoolColumn get isRemote => boolean().withDefault(const Constant(false))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {code};
}
