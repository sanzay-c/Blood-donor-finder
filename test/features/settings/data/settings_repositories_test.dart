import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/l10n/locale_cubit.dart';
import 'package:blood_donor_finder/core/theme/theme_cubit.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:blood_donor_finder/features/auth/domain/repositories/profile_repository.dart';
import 'package:blood_donor_finder/features/settings/data/datasources/account_deleted_notice_local_data_source.dart';
import 'package:blood_donor_finder/features/settings/data/datasources/account_deletion_remote_data_source.dart';
import 'package:blood_donor_finder/features/settings/data/datasources/pending_language_store.dart';
import 'package:blood_donor_finder/features/settings/data/datasources/user_local_data_local_data_source.dart';
import 'package:blood_donor_finder/features/settings/data/repositories/account_deleted_notice_repository_impl.dart';
import 'package:blood_donor_finder/features/settings/data/repositories/account_deletion_repository_impl.dart';
import 'package:blood_donor_finder/features/settings/data/repositories/app_info_repository_impl.dart';
import 'package:blood_donor_finder/features/settings/data/repositories/app_preferences_repository_impl.dart';
import 'package:blood_donor_finder/features/settings/data/repositories/notification_settings_repository_impl.dart';
import 'package:blood_donor_finder/features/settings/data/repositories/user_local_data_repository_impl.dart';
import 'package:blood_donor_finder/features/settings/domain/entities/app_settings.dart';
import 'package:blood_donor_finder/features/settings/domain/entities/notification_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockSharedPreferences extends Mock implements SharedPreferences {}

class MockProfileRepository extends Mock implements ProfileRepository {}

class MockAppInfoDataSource extends Mock implements AppInfoDataSource {}

class MockAccountDeletionRemoteDataSource extends Mock
    implements AccountDeletionRemoteDataSource {}

class MockUserLocalDataDataSource extends Mock
    implements UserLocalDataDataSource {}

class MockAccountDeletedNoticeLocalDataSource extends Mock
    implements AccountDeletedNoticeLocalDataSource {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockSharedPreferences prefs;
  late MockProfileRepository profiles;
  late MockAppInfoDataSource appInfoDataSource;
  late MockAccountDeletionRemoteDataSource deletionRemote;
  late MockUserLocalDataDataSource userLocalData;
  late MockAccountDeletedNoticeLocalDataSource noticeLocal;

  const profile = Profile(
    id: 'user-1',
    email: 'donor@example.com',
    fullName: 'Asha Rai',
    phone: '+9779812345678',
    pushRequests: false,
    pushUpdates: true,
  );
  const info = AppInfo(version: '1.0.0', buildNumber: '7', flavor: 'dev');

  setUp(() {
    prefs = MockSharedPreferences();
    profiles = MockProfileRepository();
    appInfoDataSource = MockAppInfoDataSource();
    deletionRemote = MockAccountDeletionRemoteDataSource();
    userLocalData = MockUserLocalDataDataSource();
    noticeLocal = MockAccountDeletedNoticeLocalDataSource();

    when(() => prefs.getString(any())).thenReturn(null);
    when(() => prefs.setString(any(), any())).thenAnswer((_) async => true);
    when(() => prefs.setBool(any(), any())).thenAnswer((_) async => true);
    when(() => prefs.getBool(any())).thenReturn(null);
    when(() => prefs.remove(any())).thenAnswer((_) async => true);
  });

  group('AppPreferencesRepositoryImpl', () {
    test('reads and saves language and theme through shared cubits', () async {
      final localeCubit = LocaleCubit(prefs);
      final themeCubit = ThemeCubit(prefs);
      final repository = AppPreferencesRepositoryImpl(localeCubit, themeCubit);

      expect(repository.readLanguageCode(), 'en');
      expect(repository.readThemeMode(), AppThemeMode.system);

      expect(
        await repository.saveLanguageCode('ne'),
        const Right<Failure, Unit>(unit),
      );
      expect(
        await repository.saveThemeMode(AppThemeMode.dark),
        const Right<Failure, Unit>(unit),
      );
      expect(localeCubit.state, const Locale('ne'));
      expect(themeCubit.state, ThemeMode.dark);
      expect(repository.readLanguageCode(), 'ne');
      expect(repository.readThemeMode(), AppThemeMode.dark);

      await localeCubit.close();
      await themeCubit.close();
    });
  });

  group('PendingLanguageStore', () {
    test('saves, reads and clears pending language code', () async {
      SharedPreferences.setMockInitialValues({});
      final sharedPrefs = await SharedPreferences.getInstance();
      final store = SharedPreferencesPendingLanguageStore(sharedPrefs);

      expect(await store.read(), isNull);
      await store.save('ne');
      expect(await store.read(), 'ne');
      await store.clear();
      expect(await store.read(), isNull);
    });
  });

  group('NotificationSettingsRepositoryImpl', () {
    test('maps profile push preferences in both directions', () async {
      final repository = NotificationSettingsRepositoryImpl(profiles);
      when(
        () => profiles.getMyProfile(),
      ).thenAnswer((_) async => const Right(profile));

      expect(
        await repository.getPreferences(),
        const Right<Failure, NotificationPreferences>(
          NotificationPreferences(pushRequests: false, pushUpdates: true),
        ),
      );

      when(
        () => profiles.updatePushPreferences(
          pushRequests: true,
          pushUpdates: false,
        ),
      ).thenAnswer(
        (_) async => const Right(
          Profile(
            id: 'user-1',
            pushRequests: true,
            pushUpdates: false,
          ),
        ),
      );

      expect(
        await repository.updatePreferences(
          const NotificationPreferences(pushRequests: true, pushUpdates: false),
        ),
        const Right<Failure, NotificationPreferences>(
          NotificationPreferences(pushRequests: true, pushUpdates: false),
        ),
      );
    });

    test('forwards profile failures', () async {
      final repository = NotificationSettingsRepositoryImpl(profiles);
      when(
        () => profiles.getMyProfile(),
      ).thenAnswer((_) async => const Left(NetworkFailure()));

      expect(
        await repository.getPreferences(),
        const Left<Failure, NotificationPreferences>(NetworkFailure()),
      );
    });
  });

  group('AppInfoRepositoryImpl', () {
    test('returns platform app information', () async {
      when(
        () => appInfoDataSource.getAppInfo(),
      ).thenAnswer((_) async => info);

      final repository = AppInfoRepositoryImpl(appInfoDataSource);

      expect(await repository.getAppInfo(), const Right<Failure, AppInfo>(info));
    });

    test('maps data source failures to UnknownFailure', () async {
      when(
        () => appInfoDataSource.getAppInfo(),
      ).thenThrow(const CacheException('failed'));

      final repository = AppInfoRepositoryImpl(appInfoDataSource);

      expect(
        await repository.getAppInfo(),
        const Left<Failure, AppInfo>(UnknownFailure()),
      );
    });
  });

  group('AccountDeletionRepositoryImpl', () {
    late AccountDeletionRepositoryImpl repository;

    setUp(() {
      repository = AccountDeletionRepositoryImpl(deletionRemote);
    });

    test('returns unit on success', () async {
      when(() => deletionRemote.deleteAccount()).thenAnswer((_) async {});

      expect(
        await repository.deleteAccount(),
        const Right<Failure, Unit>(unit),
      );
    });

    test('maps network, auth and server exceptions', () async {
      when(
        () => deletionRemote.deleteAccount(),
      ).thenThrow(const NetworkException('offline'));
      expect(
        await repository.deleteAccount(),
        const Left<Failure, Unit>(NetworkFailure('offline')),
      );

      when(
        () => deletionRemote.deleteAccount(),
      ).thenThrow(const AuthException('expired', 'not_authenticated'));
      expect(
        await repository.deleteAccount(),
        const Left<Failure, Unit>(
          AuthFailure('expired', 'not_authenticated'),
        ),
      );

      when(() => deletionRemote.deleteAccount()).thenThrow(
        const ServerException(code: 'delete_account_failed'),
      );
      expect(
        await repository.deleteAccount(),
        const Left<Failure, Unit>(
          ServerFailure(code: 'delete_account_failed'),
        ),
      );

      when(() => deletionRemote.deleteAccount()).thenThrow(Exception('boom'));
      expect(
        await repository.deleteAccount(),
        const Left<Failure, Unit>(UnknownFailure()),
      );
    });
  });

  group('UserLocalDataRepositoryImpl', () {
    test('clears user data and maps cache failures', () async {
      when(() => userLocalData.clearUserLocalData()).thenAnswer((_) async {});
      final repository = UserLocalDataRepositoryImpl(userLocalData);

      expect(
        await repository.clearUserLocalData(),
        const Right<Failure, Unit>(unit),
      );

      when(
        () => userLocalData.clearUserLocalData(),
      ).thenThrow(const CacheException('failed'));
      expect(
        await repository.clearUserLocalData(),
        const Left<Failure, Unit>(UnknownFailure('failed')),
      );
    });

    test('removes user keys but preserves device preferences and notice', () async {
      SharedPreferences.setMockInitialValues({
        'app_locale_code': 'ne',
        'app_theme_mode': 'dark',
        'app_language_chosen': true,
        'app_onboarding_seen': true,
        'app_account_deleted_notice': true,
        'device_push_token': 'token-1',
        'recent_hospitals': '[]',
      });
      final sharedPrefs = await SharedPreferences.getInstance();
      final dataSource = SharedPreferencesUserLocalDataDataSource(sharedPrefs);

      await dataSource.clearUserLocalData();

      expect(sharedPrefs.getString('app_locale_code'), 'ne');
      expect(sharedPrefs.getString('app_theme_mode'), 'dark');
      expect(sharedPrefs.getBool('app_language_chosen'), isTrue);
      expect(sharedPrefs.getBool('app_onboarding_seen'), isTrue);
      expect(sharedPrefs.getBool('app_account_deleted_notice'), isTrue);
      expect(sharedPrefs.containsKey('device_push_token'), isFalse);
      expect(sharedPrefs.containsKey('recent_hospitals'), isFalse);
    });
  });

  group('AccountDeletedNoticeRepositoryImpl', () {
    test('delegates mark and consume and maps cache failures', () async {
      when(() => noticeLocal.markDeleted()).thenAnswer((_) async {});
      when(() => noticeLocal.consumeDeleted()).thenAnswer((_) async => true);
      final repository = AccountDeletedNoticeRepositoryImpl(noticeLocal);

      expect(
        await repository.markAccountDeleted(),
        const Right<Failure, Unit>(unit),
      );
      expect(
        await repository.consumeAccountDeleted(),
        const Right<Failure, bool>(true),
      );

      when(
        () => noticeLocal.consumeDeleted(),
      ).thenThrow(const CacheException('failed'));
      expect(
        await repository.consumeAccountDeleted(),
        const Left<Failure, bool>(UnknownFailure('failed')),
      );
    });

    test('persists and consumes the notice once', () async {
      SharedPreferences.setMockInitialValues({});
      final sharedPrefs = await SharedPreferences.getInstance();
      final dataSource = SharedPreferencesAccountDeletedNoticeLocalDataSource(
        sharedPrefs,
      );

      expect(await dataSource.consumeDeleted(), isFalse);
      await dataSource.markDeleted();
      expect(await dataSource.consumeDeleted(), isTrue);
      expect(await dataSource.consumeDeleted(), isFalse);
    });
  });
}
