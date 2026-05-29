import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env.dart';

class SupabaseService {
  SupabaseService._();

  static bool _initialized = false;

  /// Initializes the Supabase client. Safe to call multiple times.
  /// Returns false if env vars are missing (allowing the app to still boot
  /// in dev without backend credentials configured).
  static Future<bool> init() async {
    if (_initialized) return true;
    if (!Env.hasSupabaseConfig) return false;

    await Supabase.initialize(
      url: Env.supabaseUrl,
      anonKey: Env.supabaseAnonKey,
    );
    _initialized = true;
    return true;
  }

  static bool get isInitialized => _initialized;

  static SupabaseClient get client => Supabase.instance.client;
}
