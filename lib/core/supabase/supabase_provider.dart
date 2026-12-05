import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remas_land/core/database/database_provider.dart';
import 'package:remas_land/core/supabase/supabase_sync_service.dart';
import 'package:remas_land/features/catalog/data/supabase_products_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Provides the initialized [SupabaseClient] for injection across features.
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

/// Emits authentication state changes from Supabase Auth.
final supabaseAuthStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(supabaseClientProvider).auth.onAuthStateChange;
});

/// Returns the currently signed-in Supabase [User], if any.
final supabaseCurrentUserProvider = Provider<User?>((ref) {
  ref.watch(supabaseAuthStateProvider);
  return ref.watch(supabaseClientProvider).auth.currentUser;
});

/// Provides the full non-destructive Supabase-to-SQLite sync service.
final supabaseSyncServiceProvider = Provider<SupabaseSyncService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  final db = ref.watch(appDatabaseProvider);
  return SupabaseSyncService(
    client: client,
    db: db,
    productsService: SupabaseProductsService(client: client, db: db),
  );
});

/// Runs a full non-destructive sync from Supabase while keeping local test data.
final supabaseSyncProvider = FutureProvider<SupabaseSyncResult>((ref) {
  return ref.watch(supabaseSyncServiceProvider).syncAll();
});
