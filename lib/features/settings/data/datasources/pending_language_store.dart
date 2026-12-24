import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/features/settings/domain/repositories/settings_repositories.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@LazySingleton(as: PendingLanguageStore)
class SharedPreferencesPendingLanguageStore implements PendingLanguageStore {
  const SharedPreferencesPendingLanguageStore(this._prefs);

  static const String storageKey = 'app_pending_locale_code';

  final SharedPreferences _prefs;

  @override
  Future<String?> read() async {
    try {
      return _prefs.getString(storageKey);
    } catch (_) {
      throw const CacheException('Could not read pending language');
    }
  }

  @override
  Future<void> save(String languageCode) async {
    try {
      final saved = await _prefs.setString(storageKey, languageCode);
      if (!saved) {
        throw const CacheException('Could not save pending language');
      }
    } on CacheException {
      rethrow;
    } catch (_) {
      throw const CacheException('Could not save pending language');
    }
  }

  @override
  Future<void> clear() async {
    try {
      final removed = await _prefs.remove(storageKey);
      if (!removed && _prefs.containsKey(storageKey)) {
        throw const CacheException('Could not clear pending language');
      }
    } on CacheException {
      rethrow;
    } catch (_) {
      throw const CacheException('Could not clear pending language');
    }
  }
}
