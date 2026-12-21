import 'package:blood_donor_finder/core/config/app_env.dart';
import 'package:blood_donor_finder/core/config/flavor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppEnv', () {
    test('parses valid dev environment and extracts supabaseHost', () {
      final env = AppEnv.fromMap(
        const {
          'SUPABASE_URL': 'https://abcxyz.supabase.co',
          'SUPABASE_PUBLISHABLE_KEY': 'sb_publishable_test_123',
        },
        flavor: Flavor.dev,
      );

      expect(env.flavor, Flavor.dev);
      expect(env.supabaseUrl, 'https://abcxyz.supabase.co');
      expect(env.supabasePublishableKey, 'sb_publishable_test_123');
      expect(env.supabaseHost, 'abcxyz.supabase.co');
    });

    test('throws clear StateError when SUPABASE_URL is missing', () {
      expect(
        () => AppEnv.fromMap(
          const {
            'SUPABASE_PUBLISHABLE_KEY': 'sb_publishable_test_123',
          },
          flavor: Flavor.dev,
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            allOf(
              contains('SUPABASE_URL'),
              contains('.env.dev'),
            ),
          ),
        ),
      );
    });

    test('throws clear StateError when SUPABASE_URL is invalid', () {
      expect(
        () => AppEnv.fromMap(
          const {
            'SUPABASE_URL': 'not-a-valid-url',
            'SUPABASE_PUBLISHABLE_KEY': 'sb_publishable_test_123',
          },
          flavor: Flavor.prod,
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            allOf(
              contains('Invalid SUPABASE_URL'),
              contains('.env.prod'),
            ),
          ),
        ),
      );
    });

    test('throws clear StateError when SUPABASE_PUBLISHABLE_KEY is missing', () {
      expect(
        () => AppEnv.fromMap(
          const {
            'SUPABASE_URL': 'https://abcxyz.supabase.co',
          },
          flavor: Flavor.prod,
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            allOf(
              contains('SUPABASE_PUBLISHABLE_KEY'),
              contains('.env.prod'),
            ),
          ),
        ),
      );
    });

    test('rejects forbidden service_role keys', () {
      expect(
        () => AppEnv.fromMap(
          const {
            'SUPABASE_URL': 'https://abcxyz.supabase.co',
            'SUPABASE_PUBLISHABLE_KEY': 'sb_publishable_test_123',
            'SUPABASE_SERVICE_ROLE_KEY': 'secret_value',
          },
          flavor: Flavor.dev,
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('SUPABASE_SERVICE_ROLE_KEY'),
          ),
        ),
      );
    });
  });
}
