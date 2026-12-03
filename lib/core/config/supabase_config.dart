/// Credenciais do Supabase, passadas na hora de rodar/compilar:
///
///   flutter run --dart-define-from-file=supabase.env.json
///
/// onde `supabase.env.json` (fora do git) contém:
///   {"SUPABASE_URL": "https://xxxx.supabase.co", "SUPABASE_ANON_KEY": "..."}
class SupabaseConfig {
  SupabaseConfig._();

  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
