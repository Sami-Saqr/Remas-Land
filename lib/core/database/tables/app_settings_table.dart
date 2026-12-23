import 'package:drift/drift.dart';

/// Whitelisted public display settings synced from Supabase `app_settings`.
///
/// Fee entries stored here are for DISPLAY ONLY; authoritative totals must be
/// computed server-side.
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get valueJson => text()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
