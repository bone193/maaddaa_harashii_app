import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/config/supabase_config.dart';

void main() {
  group('SupabaseConfig validation', () {
    test('rejects missing credentials', () {
      expect(
        SupabaseConfig.validateCredentials('', ''),
        'Supabase configuration is missing.',
      );
    });

    test('rejects placeholder credentials', () {
      expect(
        SupabaseConfig.validateCredentials(
          'https://placeholder.supabase.co',
          'placeholder-anon-key',
        ),
        'Supabase configuration still contains placeholder values.',
      );
    });

    test('rejects non-HTTPS or malformed project URLs', () {
      expect(
        SupabaseConfig.validateCredentials('http://example.com', 'public-key'),
        'SUPABASE_URL must be a valid HTTPS URL.',
      );
      expect(
        SupabaseConfig.validateCredentials('not-a-url', 'public-key'),
        'SUPABASE_URL must be a valid HTTPS URL.',
      );
    });

    test('rejects keys containing whitespace', () {
      expect(
        SupabaseConfig.validateCredentials(
          'https://example.supabase.co',
          'public key',
        ),
        'SUPABASE_ANON_KEY must not contain whitespace.',
      );
    });

    test('accepts a valid HTTPS project URL and opaque public key', () {
      expect(
        SupabaseConfig.validateCredentials(
          'https://example.supabase.co',
          'sb_publishable_test_key',
        ),
        isNull,
      );
    });
  });
}
