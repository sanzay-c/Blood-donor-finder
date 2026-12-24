import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/settings/domain/entities/app_settings.dart';
import 'package:blood_donor_finder/features/settings/domain/entities/notification_preferences.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class AppPreferencesRepository {
  String readLanguageCode();

  AppThemeMode readThemeMode();

  Future<Either<Failure, Unit>> saveLanguageCode(String languageCode);

  Future<Either<Failure, Unit>> saveThemeMode(AppThemeMode mode);
}

abstract interface class PendingLanguageStore {
  Future<String?> read();

  Future<void> save(String languageCode);

  Future<void> clear();
}

abstract interface class AppInfoRepository {
  Future<Either<Failure, AppInfo>> getAppInfo();
}

abstract interface class AccountDeletionRepository {
  Future<Either<Failure, Unit>> deleteAccount();
}

abstract interface class NotificationSettingsRepository {
  Future<Either<Failure, NotificationPreferences>> getPreferences();

  Future<Either<Failure, NotificationPreferences>> updatePreferences(
    NotificationPreferences preferences,
  );
}

abstract interface class UserLocalDataRepository {
  Future<Either<Failure, Unit>> clearUserLocalData();
}

abstract interface class ExternalLinkLauncher {
  Future<bool> launch(Uri uri);
}

abstract interface class AccountDeletedNoticeRepository {
  Future<Either<Failure, Unit>> markAccountDeleted();

  Future<Either<Failure, bool>> consumeAccountDeleted();
}
