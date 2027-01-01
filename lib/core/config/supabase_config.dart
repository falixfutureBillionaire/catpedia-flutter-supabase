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
