/// Centralized Supabase project configuration for Remas Land.
///
/// Values can be overridden at build time via `--dart-define`:
/// `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY`.
abstract final class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://ecupvqodwozkbbeeqguq.supabase.co',
  );

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_c_XiNfWlBAd6iFgZs5NLAA_xJhd9QGg',
  );
}
