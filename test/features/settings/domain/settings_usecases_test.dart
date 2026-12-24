import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:blood_donor_finder/features/auth/domain/repositories/profile_repository.dart';
import 'package:blood_donor_finder/features/settings/domain/constants/app_links.dart';
import 'package:blood_donor_finder/features/settings/domain/entities/app_settings.dart';
import 'package:blood_donor_finder/features/settings/domain/entities/notification_preferences.dart';
import 'package:blood_donor_finder/features/settings/domain/repositories/settings_repositories.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/clear_user_local_data.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/consume_account_deleted_notice.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/delete_account.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/get_app_info.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/get_language_preference.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/get_my_account.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/get_notification_preferences.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/get_theme_preference.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/mark_account_deleted_notice.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/open_app_link.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/set_language.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/set_push_preferences.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/set_theme_mode.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/sync_pending_language.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/update_my_name.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/update_my_phone.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockProfileRepository extends Mock implements ProfileRepository {}

class MockAppPreferencesRepository extends Mock
    implements AppPreferencesRepository {}

class MockPendingLanguageStore extends Mock implements PendingLanguageStore {}

class MockAppInfoRepository extends Mock implements AppInfoRepository {}

class MockAccountDeletionRepository extends Mock
    implements AccountDeletionRepository {}

class MockNotificationSettingsRepository extends Mock
    implements NotificationSettingsRepository {}

class MockUserLocalDataRepository extends Mock
    implements UserLocalDataRepository {}

class MockExternalLinkLauncher extends Mock implements ExternalLinkLauncher {}

class MockAccountDeletedNoticeRepository extends Mock
    implements AccountDeletedNoticeRepository {}

void main() {
  late MockProfileRepository profiles;
  late MockAppPreferencesRepository preferences;
  late MockPendingLanguageStore pendingLanguage;
  late MockAppInfoRepository appInfo;
  late MockAccountDeletionRepository accountDeletion;
  late MockNotificationSettingsRepository notificationSettings;
  late MockUserLocalDataRepository userLocalData;
  late MockExternalLinkLauncher linkLauncher;
  late MockAccountDeletedNoticeRepository notice;

  const profile = Profile(
    id: 'user-1',
    email: 'donor@example.com',
    fullName: 'Asha Rai',
    phone: '+9779812345678',
  );
  const info = AppInfo(version: '1.0.0', buildNumber: '1', flavor: 'dev');
  const prefs = NotificationPreferences(
    pushRequests: true,
    pushUpdates: false,
  );

  setUp(() {
    profiles = MockProfileRepository();
    preferences = MockAppPreferencesRepository();
    pendingLanguage = MockPendingLanguageStore();
    appInfo = MockAppInfoRepository();
    accountDeletion = MockAccountDeletionRepository();
    notificationSettings = MockNotificationSettingsRepository();
    userLocalData = MockUserLocalDataRepository();
    linkLauncher = MockExternalLinkLauncher();
    notice = MockAccountDeletedNoticeRepository();
  });

  group('SetLanguage', () {
    test('rejects unsupported locale before saving anything', () async {
      final result = await SetLanguage(
        preferences,
        profiles,
        pendingLanguage,
      )(const SetLanguageParams(languageCode: 'fr'));

      expect(
        result,
        const Left<Failure, Unit>(
          ValidationFailure('Unsupported language'),
        ),
      );
      verifyNever(() => preferences.saveLanguageCode(any()));
      verifyNever(
        () => profiles.updatePreferredLocale(locale: any(named: 'locale')),
      );
    });

    test('saves locally, syncs remotely and clears pending on success', () async {
      when(
        () => preferences.saveLanguageCode('ne'),
      ).thenAnswer((_) async => const Right(unit));
      when(
        () => profiles.updatePreferredLocale(locale: 'ne'),
      ).thenAnswer((_) async => const Right(profile));
      when(() => pendingLanguage.clear()).thenAnswer((_) async {});

      final result = await SetLanguage(
        preferences,
        profiles,
        pendingLanguage,
      )(const SetLanguageParams(languageCode: ' NE '));

      expect(result, const Right<Failure, Unit>(unit));
      verify(() => preferences.saveLanguageCode('ne')).called(1);
      verify(() => profiles.updatePreferredLocale(locale: 'ne')).called(1);
      verify(() => pendingLanguage.clear()).called(1);
    });

    test('keeps local change and stores pending code when remote fails', () async {
      when(
        () => preferences.saveLanguageCode('ne'),
      ).thenAnswer((_) async => const Right(unit));
      when(
        () => profiles.updatePreferredLocale(locale: 'ne'),
      ).thenAnswer((_) async => const Left(NetworkFailure()));
      when(() => pendingLanguage.save('ne')).thenAnswer((_) async {});

      final result = await SetLanguage(
        preferences,
        profiles,
        pendingLanguage,
      )(const SetLanguageParams(languageCode: 'ne'));

      expect(result, const Right<Failure, Unit>(unit));
      verify(() => pendingLanguage.save('ne')).called(1);
      verifyNever(() => pendingLanguage.clear());
    });

    test('returns the local save failure without contacting remote', () async {
      when(
        () => preferences.saveLanguageCode('ne'),
      ).thenAnswer((_) async => const Left(UnknownFailure()));

      final result = await SetLanguage(
        preferences,
        profiles,
        pendingLanguage,
      )(const SetLanguageParams(languageCode: 'ne'));

      expect(result, const Left<Failure, Unit>(UnknownFailure()));
      verifyNever(
        () => profiles.updatePreferredLocale(locale: any(named: 'locale')),
      );
    });

    test('fails when pending language cannot be persisted', () async {
      when(
        () => preferences.saveLanguageCode('ne'),
      ).thenAnswer((_) async => const Right(unit));
      when(
        () => profiles.updatePreferredLocale(locale: 'ne'),
      ).thenAnswer((_) async => const Left(NetworkFailure()));
      when(() => pendingLanguage.save('ne')).thenThrow(Exception('disk full'));

      final result = await SetLanguage(
        preferences,
        profiles,
        pendingLanguage,
      )(const SetLanguageParams(languageCode: 'ne'));

      expect(result, const Left<Failure, Unit>(UnknownFailure()));
    });
  });

  group('SyncPendingLanguage', () {
    test('does nothing when no valid pending language exists', () async {
      when(() => pendingLanguage.read()).thenAnswer((_) async => null);

      final result = await SyncPendingLanguage(
        profiles,
        pendingLanguage,
      )(const NoParams());

      expect(result, const Right<Failure, Unit>(unit));
      verifyNever(
        () => profiles.updatePreferredLocale(locale: any(named: 'locale')),
      );
    });

    test('syncs pending language and clears it on success', () async {
      when(() => pendingLanguage.read()).thenAnswer((_) async => 'en');
      when(
        () => profiles.updatePreferredLocale(locale: 'en'),
      ).thenAnswer((_) async => const Right(profile));
      when(() => pendingLanguage.clear()).thenAnswer((_) async {});

      final result = await SyncPendingLanguage(
        profiles,
        pendingLanguage,
      )(const NoParams());

      expect(result, const Right<Failure, Unit>(unit));
      verify(() => profiles.updatePreferredLocale(locale: 'en')).called(1);
      verify(() => pendingLanguage.clear()).called(1);
    });

    test('keeps pending language when remote sync fails', () async {
      when(() => pendingLanguage.read()).thenAnswer((_) async => 'ne');
      when(
        () => profiles.updatePreferredLocale(locale: 'ne'),
      ).thenAnswer((_) async => const Left(NetworkFailure()));

      final result = await SyncPendingLanguage(
        profiles,
        pendingLanguage,
      )(const NoParams());

      expect(result, const Left<Failure, Unit>(NetworkFailure()));
      verifyNever(() => pendingLanguage.clear());
    });

    test('maps pending store read failure to UnknownFailure', () async {
      when(() => pendingLanguage.read()).thenThrow(const CacheException(''));

      final result = await SyncPendingLanguage(
        profiles,
        pendingLanguage,
      )(const NoParams());

      expect(result, const Left<Failure, Unit>(UnknownFailure()));
    });
  });

  test('simple setting use cases delegate to their repositories', () async {
    when(
      () => preferences.readLanguageCode(),
    ).thenReturn('ne');
    when(() => preferences.readThemeMode()).thenReturn(AppThemeMode.dark);
    when(
      () => preferences.saveThemeMode(AppThemeMode.dark),
    ).thenAnswer((_) async => const Right(unit));
    when(() => appInfo.getAppInfo()).thenAnswer((_) async => const Right(info));
    when(
      () => profiles.getMyProfile(),
    ).thenAnswer((_) async => const Right(profile));
    when(
      () => notificationSettings.getPreferences(),
    ).thenAnswer((_) async => const Right(prefs));
    when(
      () => notificationSettings.updatePreferences(prefs),
    ).thenAnswer((_) async => const Right(prefs));
    when(
      () => accountDeletion.deleteAccount(),
    ).thenAnswer((_) async => const Right(unit));
    when(() => userLocalData.clearUserLocalData()).thenAnswer(
      (_) async => const Right(unit),
    );
    when(
      () => notice.markAccountDeleted(),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => notice.consumeAccountDeleted(),
    ).thenAnswer((_) async => const Right(true));

    expect(
      await GetLanguagePreference(preferences)(const NoParams()),
      const Right<Failure, String>('ne'),
    );
    expect(
      await GetThemePreference(preferences)(const NoParams()),
      const Right<Failure, AppThemeMode>(AppThemeMode.dark),
    );
    expect(
      await SetThemeMode(preferences)(
        const SetThemeModeParams(mode: AppThemeMode.dark),
      ),
      const Right<Failure, Unit>(unit),
    );
    expect(
      await GetAppInfo(appInfo)(const NoParams()),
      const Right<Failure, AppInfo>(info),
    );
    expect(
      await GetMyAccount(profiles)(const NoParams()),
      const Right<Failure, Profile>(profile),
    );
    expect(
      await GetNotificationPreferences(notificationSettings)(const NoParams()),
      const Right<Failure, NotificationPreferences>(prefs),
    );
    expect(
      await SetPushPreferences(notificationSettings)(
        const SetPushPreferencesParams(preferences: prefs),
      ),
      const Right<Failure, NotificationPreferences>(prefs),
    );
    expect(
      await DeleteAccount(accountDeletion)(const NoParams()),
      const Right<Failure, Unit>(unit),
    );
    expect(
      await ClearUserLocalData(userLocalData)(const NoParams()),
      const Right<Failure, Unit>(unit),
    );
    expect(await MarkAccountDeletedNotice(notice)(), const Right<Failure, Unit>(unit));
    expect(
      await ConsumeAccountDeletedNotice(notice)(),
      const Right<Failure, bool>(true),
    );
  });

  test('get preference use cases map thrown errors to UnknownFailure', () async {
    when(() => preferences.readLanguageCode()).thenThrow(Exception('boom'));
    when(() => preferences.readThemeMode()).thenThrow(Exception('boom'));

    expect(
      await GetLanguagePreference(preferences)(const NoParams()),
      const Left<Failure, String>(UnknownFailure()),
    );
    expect(
      await GetThemePreference(preferences)(const NoParams()),
      const Left<Failure, AppThemeMode>(UnknownFailure()),
    );
  });

  test('UpdateMyName trims the value and UpdateMyPhone passes it through', () async {
    when(
      () => profiles.updateMyName(fullName: 'Asha Rai'),
    ).thenAnswer((_) async => const Right(profile));
    when(
      () => profiles.updateMyPhone(phone: '+9779812345678'),
    ).thenAnswer((_) async => const Right(profile));

    expect(
      await UpdateMyName(profiles)(
        const UpdateMyNameParams(fullName: '  Asha Rai  '),
      ),
      const Right<Failure, Profile>(profile),
    );
    expect(
      await UpdateMyPhone(profiles)(
        const UpdateMyPhoneParams(phone: '+9779812345678'),
      ),
      const Right<Failure, Profile>(profile),
    );
  });

  test('OpenAppLink launches the target URI and maps failures', () async {
    when(
      () => linkLauncher.launch(AppLinks.uriFor(AppLinkTarget.privacyPolicy)),
    ).thenAnswer((_) async => true);
    expect(
      await OpenAppLink(linkLauncher)(
        const OpenAppLinkParams(target: AppLinkTarget.privacyPolicy),
      ),
      const Right<Failure, Unit>(unit),
    );

    when(
      () => linkLauncher.launch(AppLinks.uriFor(AppLinkTarget.termsOfUse)),
    ).thenAnswer((_) async => false);
    expect(
      await OpenAppLink(linkLauncher)(
        const OpenAppLinkParams(target: AppLinkTarget.termsOfUse),
      ),
      isA<Left<Failure, Unit>>(),
    );

    when(
      () => linkLauncher.launch(AppLinks.uriFor(AppLinkTarget.supportEmail)),
    ).thenThrow(Exception('launcher failed'));
    expect(
      await OpenAppLink(linkLauncher)(
        const OpenAppLinkParams(target: AppLinkTarget.supportEmail),
      ),
      isA<Left<Failure, Unit>>(),
    );
  });

  test('AppLinks builds the support mailto URI', () {
    final uri = AppLinks.uriFor(AppLinkTarget.supportEmail);
    expect(uri.scheme, 'mailto');
    expect(uri.path, AppLinks.supportEmail);
    expect(uri.queryParameters['subject'], isNotEmpty);
  });
}
