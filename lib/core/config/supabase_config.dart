/// Konfigurasi kredensial remote server Supabase.
///
/// Isi [defaultUrl] dan [defaultAnonKey] dengan Project URL serta
/// Publishable/Anon Key dari Supabase Dashboard -> Project Settings -> API,
/// atau jalankan dengan:
/// `flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
class SupabaseConfig {
  static const String defaultUrl = 'https://iayyptsegzcjtslcoqfa.supabase.co';
  static const String defaultAnonKey =
      'sb_publishable_zCB_ba580fPB_tA3XtCKfQ_Nnv7MfNl';

  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: defaultUrl,
  );

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: defaultAnonKey,
  );

  static bool get isConfigured =>
      url.isNotEmpty &&
      anonKey.isNotEmpty &&
      !url.contains('YOUR_SUPABASE_URL') &&
      !anonKey.contains('YOUR_SUPABASE_ANON_KEY');
}
