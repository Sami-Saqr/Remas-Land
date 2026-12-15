import 'dart:async';

import 'package:flutter/material.dart';
import 'package:remas_land/app/app.dart';
import 'package:remas_land/core/database/app_database.dart';
import 'package:remas_land/core/database/seed/database_seeder.dart';
import 'package:remas_land/core/storage/prefs_service.dart';
import 'package:remas_land/core/supabase/supabase_config.dart';
import 'package:remas_land/core/supabase/supabase_sync_service.dart';
import 'package:remas_land/features/catalog/data/supabase_products_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Application entrypoint for Remas Land.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  final sharedPrefs = await SharedPreferences.getInstance();
  final prefsService = PrefsService(sharedPrefs);
  final database = AppDatabase();
  await DatabaseSeeder(db: database, prefs: prefsService).seedIfNeeded();

  // Merge remote Supabase data into local SQLite while preserving local test data.
  final supabaseClient = Supabase.instance.client;
  unawaited(
    SupabaseSyncService(
      client: supabaseClient,
      db: database,
      productsService: SupabaseProductsService(
        client: supabaseClient,
        db: database,
      ),
    ).syncAll().catchError((Object error, StackTrace stackTrace) {
      debugPrint('Supabase startup sync failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return const SupabaseSyncResult();
    }),
  );

  runApp(
    RemasLandApp(
      database: database,
      sharedPreferences: sharedPrefs,
      supabaseClient: supabaseClient,
    ),
  );
}
