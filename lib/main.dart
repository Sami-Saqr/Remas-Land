/// Remas Land entrypoint — configures image cache bounds, initializes local
/// SQLite (Drift) with initial seed data, and launches [RemasLandApp].
///
/// Edit dependency wiring in `lib/app/di/app_dependencies.dart` and routes in
/// `lib/app/router/app_router.dart`.
library;

import 'package:flutter/material.dart';
import 'package:remas_land/app/app.dart';
import 'package:remas_land/core/database/app_database.dart';
import 'package:remas_land/core/database/seed/database_seeder.dart';
import 'package:remas_land/core/storage/prefs_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Application entrypoint for Remas Land (Offline-first SQLite mode).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Bound decoded image cache to avoid unbounded RAM growth on image-heavy screens.
  PaintingBinding.instance.imageCache
    ..maximumSize = 100
    ..maximumSizeBytes = 50 << 20; // 50 MB

  final sharedPrefs = await SharedPreferences.getInstance();
  final prefsService = PrefsService(sharedPrefs);
  final database = AppDatabase();
  final seeder = DatabaseSeeder(db: database, prefs: prefsService);
  await seeder.seedIfNeeded();
  await seeder.ensureOfflineLocalDataActive();

  runApp(RemasLandApp(database: database, sharedPreferences: sharedPrefs));
}
