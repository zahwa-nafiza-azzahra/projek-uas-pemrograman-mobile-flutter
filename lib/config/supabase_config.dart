/// Konfigurasi koneksi Supabase untuk Math Quiz.
///
/// Ada dua cara mengisi kredensial Supabase:
/// 1. Saat build / run menggunakan `--dart-define`:
///    flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co --dart-define=SUPABASE_ANON_KEY=eyJ...
/// 2. Atau isi langsung konstanta [_defaultSupabaseUrl] dan [_defaultSupabaseAnonKey] di bawah.
///
/// Jika belum diisi, aplikasi tetap berjalan normal secara offline menggunakan Hive
/// dan otomatis siap sinkronisasi begitu kredensial Supabase tersedia.
class SupabaseConfig {
  SupabaseConfig._();

  static const String _defaultSupabaseUrl = 'https://ibqxjwqtgnhihiijxnxx.supabase.co';
  static const String _defaultSupabaseAnonKey =
      'sb_publishable_DtlYC4610dODr_1nnLW4qQ_MErR9Lpd';

  static const String _envUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _envAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static String get supabaseUrl =>
      _envUrl.isNotEmpty ? _envUrl.trim() : _defaultSupabaseUrl.trim();

  static String get supabaseAnonKey =>
      _envAnonKey.isNotEmpty ? _envAnonKey.trim() : _defaultSupabaseAnonKey.trim();

  static bool get isConfigured {
    final url = supabaseUrl;
    final key = supabaseAnonKey;
    if (url.isEmpty || key.isEmpty) return false;
    if (url.contains('YOUR_') || key.contains('YOUR_')) return false;
    return url.startsWith('https://') || url.startsWith('http://');
  }
}
