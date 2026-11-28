/// Konfigurasi lingkungan aplikasi KosFinder.
/// Nilai kredensial dibaca saat waktu kompilasi (--dart-define).
class AppConfig {
  const AppConfig._();

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Memeriksa apakah konfigurasi Supabase telah disediakan.
  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
