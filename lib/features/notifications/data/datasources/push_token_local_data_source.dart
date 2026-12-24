import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/features/notifications/domain/constants/notification_constants.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class PushTokenLocalDataSource {
  Future<String?> readToken();

  Future<void> deleteToken();
}

@LazySingleton(as: PushTokenLocalDataSource)
class SharedPreferencesPushTokenLocalDataSource
    implements PushTokenLocalDataSource {
  const SharedPreferencesPushTokenLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<String?> readToken() async {
    try {
      return _prefs.getString(NotificationConstants.tokenStorageKey);
    } catch (_) {
      throw const CacheException('Could not read push token');
    }
  }

  @override
  Future<void> deleteToken() async {
    try {
      final removed = await _prefs.remove(NotificationConstants.tokenStorageKey);
      if (!removed &&
          _prefs.containsKey(NotificationConstants.tokenStorageKey)) {
        throw const CacheException('Could not delete push token');
      }
    } on CacheException {
      rethrow;
    } catch (_) {
      throw const CacheException('Could not delete push token');
    }
  }
}
