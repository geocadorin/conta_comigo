class EnvConfig {
  EnvConfig._();

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static void validate() {
    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      throw StateError(
        'Defina SUPABASE_URL e SUPABASE_ANON_KEY via --dart-define.',
      );
    }
  }
}



// flutter analyze
// flutter run \
//   --dart-define=SUPABASE_URL=https://ncpedydhqtgylnjfgmld.supabase.co \
//   --dart-define=SUPABASE_ANON_KEY=sb_publishable_sYLjQLj3spzS3zQ1_V3rxw_sdnilZ_B
