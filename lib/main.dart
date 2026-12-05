import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remas_land/app/app.dart';
import 'package:remas_land/core/database/app_database.dart';
import 'package:remas_land/core/database/database_provider.dart';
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
    ).syncAll(),
  );

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPrefs),
        appDatabaseProvider.overrideWithValue(database),
      ],
      child: const RemasLandApp(),
    ),
  );
}
