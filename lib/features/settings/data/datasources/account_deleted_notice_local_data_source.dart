import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class AccountDeletedNoticeLocalDataSource {
  Future<void> markDeleted();

  Future<bool> consumeDeleted();
}

@LazySingleton(as: AccountDeletedNoticeLocalDataSource)
class SharedPreferencesAccountDeletedNoticeLocalDataSource
    implements AccountDeletedNoticeLocalDataSource {
  const SharedPreferencesAccountDeletedNoticeLocalDataSource(this._prefs);

  static const String storageKey = 'app_account_deleted_notice';

  final SharedPreferences _prefs;

  @override
  Future<void> markDeleted() async {
    try {
      final saved = await _prefs.setBool(storageKey, true);
      if (!saved) {
        throw const CacheException('Could not save account deletion notice');
      }
    } on CacheException {
      rethrow;
    } catch (_) {
      throw const CacheException('Could not save account deletion notice');
    }
  }

  @override
  Future<bool> consumeDeleted() async {
    try {
      final notice = _prefs.getBool(storageKey) ?? false;
      if (notice) {
        await _prefs.remove(storageKey);
      }
      return notice;
    } catch (_) {
      throw const CacheException('Could not read account deletion notice');
    }
  }
}
