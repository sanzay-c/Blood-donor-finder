import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class UserLocalDataDataSource {
  Future<void> clearUserLocalData();
}

@LazySingleton(as: UserLocalDataDataSource)
class SharedPreferencesUserLocalDataDataSource
    implements UserLocalDataDataSource {
  const SharedPreferencesUserLocalDataDataSource(this._prefs);

  static const Set<String> _preservedKeys = {
    'app_locale_code',
    'app_theme_mode',
    'app_language_chosen',
    'app_onboarding_seen',
    'app_account_deleted_notice',
  };

  final SharedPreferences _prefs;

  @override
  Future<void> clearUserLocalData() async {
    try {
      final keys = _prefs.getKeys().toList(growable: false);
      for (final key in keys) {
        if (_preservedKeys.contains(key)) {
          continue;
        }
        final removed = await _prefs.remove(key);
        if (!removed && _prefs.containsKey(key)) {
          throw const CacheException('Could not clear local data');
        }
      }
    } on CacheException {
      rethrow;
    } catch (_) {
      throw const CacheException('Could not clear local data');
    }
  }
}
