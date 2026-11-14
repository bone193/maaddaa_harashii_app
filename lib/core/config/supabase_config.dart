import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase Configuration for MAADDAA HARAASHII SHEEKH ADAM TUULA
///
/// HOW TO CONFIGURE:
/// 1. Create a Supabase project at https://supabase.com
/// 2. Go to Project Settings -> API
/// 3. Copy the "Project URL" into [supabaseUrl]
/// 4. Copy the "anon" public key into [supabaseAnonKey]
/// 5. Run the provided SQL migration in Supabase SQL Editor:
///    `supabase/migrations/20261105_auth_and_locations_schema.sql`
class SupabaseConfig {
  /// Replace with your Supabase Project URL (e.g. 'https://abcdefghijklm.supabase.co')
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://placeholder.supabase.co',
  );

  /// Replace with your Supabase Anon/Public Key
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'placeholder-anon-key',
  );

  /// Checks if valid Supabase credentials have been provided
  static bool get isConfigured {
    return supabaseUrl.isNotEmpty &&
        !supabaseUrl.contains('placeholder') &&
        supabaseAnonKey.isNotEmpty &&
        !supabaseAnonKey.contains('placeholder');
  }

  /// Safe initialization of Supabase client
  static Future<bool> initialize() async {
    if (!isConfigured) {
      debugPrint(
        '⚠️ [SupabaseConfig] Supabase is not configured yet. '
        'Using fallback mock database for location dropdowns and validation. '
        'Set SUPABASE_URL and SUPABASE_ANON_KEY to enable live backend.',
      );
      return false;
    }

    try {
      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseAnonKey,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
        ),
      );
      debugPrint('✅ [SupabaseConfig] Supabase initialized successfully.');
      return true;
    } catch (e) {
      debugPrint(
        '[SupabaseConfig] Initialization failed (${e.runtimeType}).',
      );
      return false;
    }
  }

  /// Safe accessor for the Supabase client
  static SupabaseClient? get client {
    if (!isConfigured) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }
}
