class SupabaseConfig {
  const SupabaseConfig._();

  // Configura estos valores con --dart-define para no exponer llaves en código.
  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
