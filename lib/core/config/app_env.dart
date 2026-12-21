import 'package:blood_donor_finder/core/config/flavor.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Validated runtime configuration loaded from `.env.<flavor>`.
///
/// Only `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` are exposed.
class AppEnv {
  const AppEnv._({
    required this.flavor,
    required this.supabaseUrl,
    required this.supabasePublishableKey,
  });

  /// Creates and validates an [AppEnv] from a key-value map.
  factory AppEnv.fromMap(
    Map<String, String> env, {
    required Flavor flavor,
  }) {
    for (final forbiddenKey in _forbiddenKeys) {
      final value = env[forbiddenKey]?.trim() ?? '';
      if (value.isNotEmpty) {
        throw StateError(
          'Forbidden key "$forbiddenKey" found in ${flavor.envFileName}. '
          'Never include secret or service_role keys in the app.',
        );
      }
    }

    final rawUrl = env[_supabaseUrlKey]?.trim() ?? '';
    if (rawUrl.isEmpty) {
      throw StateError(
        'Missing $_supabaseUrlKey in ${flavor.envFileName}. '
        'Add SUPABASE_URL=https://<project>.supabase.co to ${flavor.envFileName}.',
      );
    }

    final parsedUri = Uri.tryParse(rawUrl);
    if (parsedUri == null ||
        !parsedUri.hasScheme ||
        (parsedUri.scheme != 'https' && parsedUri.scheme != 'http') ||
        parsedUri.host.isEmpty) {
      throw StateError(
        'Invalid $_supabaseUrlKey in ${flavor.envFileName}: "$rawUrl". '
        'Expected a valid http/https URL with a host.',
      );
    }

    final publishableKey = env[_supabasePublishableKeyKey]?.trim() ?? '';
    if (publishableKey.isEmpty) {
      throw StateError(
        'Missing $_supabasePublishableKeyKey in ${flavor.envFileName}. '
        'Add SUPABASE_PUBLISHABLE_KEY=<key> to ${flavor.envFileName}.',
      );
    }

    if (publishableKey.toLowerCase().contains('service_role')) {
      throw StateError(
        'Invalid $_supabasePublishableKeyKey in ${flavor.envFileName}: '
        'service_role keys must never be placed in client .env files.',
      );
    }

    return AppEnv._(
      flavor: flavor,
      supabaseUrl: rawUrl,
      supabasePublishableKey: publishableKey,
    );
  }

  static const String _supabaseUrlKey = 'SUPABASE_URL';
  static const String _supabasePublishableKeyKey = 'SUPABASE_PUBLISHABLE_KEY';
  static const List<String> _forbiddenKeys = [
    'SUPABASE_SERVICE_ROLE_KEY',
    'SERVICE_ROLE_KEY',
    'SUPABASE_SECRET_KEY',
  ];

  final Flavor flavor;
  final String supabaseUrl;
  final String supabasePublishableKey;

  /// Host portion of [supabaseUrl] safe to display in diagnostics.
  String get supabaseHost => Uri.parse(supabaseUrl).host;

  /// Loads `.env.<flavor>` via `flutter_dotenv` and validates required keys.
  static Future<AppEnv> load(Flavor flavor) async {
    try {
      await dotenv.load(fileName: flavor.envFileName);
    } catch (error) {
      throw StateError(
        'Failed to load ${flavor.envFileName}: $error. '
        'Ensure ${flavor.envFileName} exists and is declared in pubspec.yaml assets.',
      );
    }

    return AppEnv.fromMap(dotenv.env, flavor: flavor);
  }
}
