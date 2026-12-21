import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local storage contract for the splash/startup flags.
abstract interface class AppStartLocalDataSource {
  Future<bool> isLanguageChosen();

  Future<bool> isOnboardingSeen();

  Future<void> setLanguageChosen();

  Future<void> setOnboardingSeen();
}

/// SharedPreferences implementation of [AppStartLocalDataSource].
@LazySingleton(as: AppStartLocalDataSource)
class AppStartLocalDataSourceImpl implements AppStartLocalDataSource {
  const AppStartLocalDataSourceImpl(this._prefs);

  static const String languageChosenKey = 'app_language_chosen';
  static const String onboardingSeenKey = 'app_onboarding_seen';

  final SharedPreferences _prefs;

  @override
  Future<bool> isLanguageChosen() async {
    try {
      return _prefs.getBool(languageChosenKey) ?? false;
    } catch (_) {
      throw const CacheException('Could not read language choice');
    }
  }

  @override
  Future<bool> isOnboardingSeen() async {
    try {
      return _prefs.getBool(onboardingSeenKey) ?? false;
    } catch (_) {
      throw const CacheException('Could not read onboarding state');
    }
  }

  @override
  Future<void> setLanguageChosen() => _writeFlag(languageChosenKey);

  @override
  Future<void> setOnboardingSeen() => _writeFlag(onboardingSeenKey);

  Future<void> _writeFlag(String key) async {
    final saved = await _prefs.setBool(key, true);
    if (!saved) {
      throw CacheException('Could not persist "$key"');
    }
  }
}
