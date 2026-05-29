class Env {
  Env._();

  static const String supabaseUrl =
      String.fromEnvironment('SUPABASE_URL', defaultValue: '');
  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');
  static const String whatsappToken =
      String.fromEnvironment('WHATSAPP_TOKEN', defaultValue: '');
  static const String whatsappPhoneId =
      String.fromEnvironment('WHATSAPP_PHONE_ID', defaultValue: '');
  static const String sendgridKey =
      String.fromEnvironment('SENDGRID_KEY', defaultValue: '');
  static const String googleMapsKey =
      String.fromEnvironment('GOOGLE_MAPS_KEY', defaultValue: '');

  static bool get hasSupabaseConfig =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
