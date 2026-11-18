import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum SupabaseBackendStatus {
  notConfigured,
  invalidConfiguration,
  initializing,
  ready,
  unavailable,
}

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

  /// Demo data is opt-in and can never be enabled in profile or release
  /// builds. Flutter tests may opt into fixtures through FLUTTER_TEST; normal
  /// development runs require an explicit MAADDAA_ENABLE_DEMO_DATA define.
  static const bool _demoDataRequested = bool.fromEnvironment(
    'MAADDAA_ENABLE_DEMO_DATA',
    defaultValue: false,
  );
  static const bool _flutterTest = bool.fromEnvironment(
    'FLUTTER_TEST',
    defaultValue: false,
  );

  static bool? _demoDataOverride;

  static bool get demoDataEnabled {
    final requested =
        _demoDataOverride ??
        (kDebugMode && (_demoDataRequested || _flutterTest));
    // Even an explicitly requested fixture must not become a fallback while
    // a real project is configured. A configured backend that is offline or
    // failing therefore remains unavailable instead of showing protected
    // demo content.
    return requested && !isConfigured;
  }

  @visibleForTesting
  static void enableDemoDataForTesting() {
    _demoDataOverride = true;
  }

  @visibleForTesting
  static void setDemoDataForTesting(bool enabled) {
    _demoDataOverride = enabled;
  }

  static SupabaseBackendStatus _status = _initialStatus;

  static SupabaseBackendStatus get status => _status;

  static bool get isBackendReady => _status == SupabaseBackendStatus.ready;

  static String? get configurationError =>
      validateCredentials(supabaseUrl, supabaseAnonKey);

  static SupabaseBackendStatus get _initialStatus {
    final validationError = validateCredentials(supabaseUrl, supabaseAnonKey);
    if (validationError == null) return SupabaseBackendStatus.initializing;
    if (supabaseUrl.trim().isEmpty || supabaseAnonKey.trim().isEmpty) {
      return SupabaseBackendStatus.notConfigured;
    }
    return SupabaseBackendStatus.invalidConfiguration;
  }

  /// Validates build-time credentials without exposing their values.
  ///
  /// The public/anon key format has changed over time, so this deliberately
  /// checks only safe structural requirements rather than assuming a JWT or a
  /// particular Supabase key prefix.
  static String? validateCredentials(String url, String anonKey) {
    final trimmedUrl = url.trim();
    final trimmedKey = anonKey.trim();

    if (trimmedUrl.isEmpty || trimmedKey.isEmpty) {
      return 'Supabase configuration is missing.';
    }
    if (trimmedUrl.contains('placeholder') ||
        trimmedKey.contains('placeholder')) {
      return 'Supabase configuration still contains placeholder values.';
    }

    final parsedUrl = Uri.tryParse(trimmedUrl);
    if (parsedUrl == null ||
        parsedUrl.scheme != 'https' ||
        parsedUrl.host.isEmpty ||
        parsedUrl.userInfo.isNotEmpty) {
      return 'SUPABASE_URL must be a valid HTTPS URL.';
    }
    if (trimmedKey.contains(RegExp(r'\s'))) {
      return 'SUPABASE_ANON_KEY must not contain whitespace.';
    }
    return null;
  }

  /// Checks if valid Supabase credentials have been provided
  static bool get isConfigured {
    return configurationError == null;
  }

  /// Safe initialization of Supabase client
  static Future<bool> initialize() async {
    final validationError = configurationError;
    if (validationError != null) {
      _status = (supabaseUrl.trim().isEmpty || supabaseAnonKey.trim().isEmpty)
          ? SupabaseBackendStatus.notConfigured
          : SupabaseBackendStatus.invalidConfiguration;
      debugPrint(
        '[SupabaseConfig] Backend unavailable: $validationError '
        'Set SUPABASE_URL and SUPABASE_ANON_KEY through the approved build '
        'configuration before using authenticated or protected features.',
      );
      return false;
    }

    _status = SupabaseBackendStatus.initializing;
    try {
      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseAnonKey,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
        ),
      );
      _status = SupabaseBackendStatus.ready;
      debugPrint('✅ [SupabaseConfig] Supabase initialized successfully.');
      return true;
    } catch (e) {
      _status = SupabaseBackendStatus.unavailable;
      debugPrint('[SupabaseConfig] Initialization failed (${e.runtimeType}).');
      return false;
    }
  }

  /// Safe accessor for the Supabase client
  static SupabaseClient? get client {
    if (!isBackendReady) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }
}
