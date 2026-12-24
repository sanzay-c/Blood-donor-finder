import 'package:bloc_test/bloc_test.dart';
import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/sign_out.dart';
import 'package:blood_donor_finder/features/notifications/domain/entities/notification_permission.dart';
import 'package:blood_donor_finder/features/notifications/domain/usecases/notification_permission_usecases.dart';
import 'package:blood_donor_finder/features/notifications/domain/usecases/push_token_usecases.dart';
import 'package:blood_donor_finder/features/settings/domain/constants/app_links.dart';
import 'package:blood_donor_finder/features/settings/domain/entities/app_settings.dart';
import 'package:blood_donor_finder/features/settings/domain/entities/notification_preferences.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/clear_user_local_data.dart';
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
import 'package:blood_donor_finder/features/settings/presentation/bloc/delete_account_cubit.dart';
import 'package:blood_donor_finder/features/settings/presentation/bloc/edit_account_cubit.dart';
import 'package:blood_donor_finder/features/settings/presentation/bloc/push_preferences_cubit.dart';
import 'package:blood_donor_finder/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetMyAccount extends Mock implements GetMyAccount {}

class MockGetAppInfo extends Mock implements GetAppInfo {}

class MockGetLanguagePreference extends Mock implements GetLanguagePreference {}

class MockGetThemePreference extends Mock implements GetThemePreference {}

class MockSetLanguage extends Mock implements SetLanguage {}

class MockSetThemeMode extends Mock implements SetThemeMode {}

class MockSyncPendingLanguage extends Mock implements SyncPendingLanguage {}

class MockOpenAppLink extends Mock implements OpenAppLink {}

class MockSignOut extends Mock implements SignOut {}

class MockUnregisterPushToken extends Mock implements UnregisterPushToken {}

class MockDeleteLocalPushToken extends Mock implements DeleteLocalPushToken {}

class MockClearUserLocalData extends Mock implements ClearUserLocalData {}

class MockGetNotificationPreferences extends Mock
    implements GetNotificationPreferences {}

class MockSetPushPreferences extends Mock implements SetPushPreferences {}

class MockGetNotificationPermission extends Mock
    implements GetNotificationPermission {}

class MockRequestNotificationPermission extends Mock
    implements RequestNotificationPermission {}

class MockOpenNotificationSettings extends Mock
    implements OpenNotificationSettings {}

class MockUpdateMyName extends Mock implements UpdateMyName {}

class MockUpdateMyPhone extends Mock implements UpdateMyPhone {}

class MockDeleteAccount extends Mock implements DeleteAccount {}

class MockMarkAccountDeletedNotice extends Mock
    implements MarkAccountDeletedNotice {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const profile = Profile(
    id: 'user-1',
    email: 'donor@example.com',
    fullName: 'Asha Rai',
    phone: '+9779812345678',
    preferredLocale: 'en',
  );
  const info = AppInfo(version: '1.0.0', buildNumber: '1', flavor: 'dev');
  const preferences = NotificationPreferences(
    pushRequests: true,
    pushUpdates: false,
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const SetLanguageParams(languageCode: 'en'));
    registerFallbackValue(const SetThemeModeParams(mode: AppThemeMode.system));
    registerFallbackValue(
      const OpenAppLinkParams(target: AppLinkTarget.privacyPolicy),
    );
    registerFallbackValue(
      const SetPushPreferencesParams(preferences: NotificationPreferences()),
    );
    registerFallbackValue(const UpdateMyNameParams(fullName: 'Asha Rai'));
    registerFallbackValue(const UpdateMyPhoneParams(phone: '+9779812345678'));
  });

  group('SettingsCubit', () {
    late MockGetMyAccount getMyAccount;
    late MockGetAppInfo getAppInfo;
    late MockGetLanguagePreference getLanguagePreference;
    late MockGetThemePreference getThemePreference;
    late MockSetLanguage setLanguage;
    late MockSetThemeMode setThemeMode;
    late MockSyncPendingLanguage syncPendingLanguage;
    late MockOpenAppLink openAppLink;
    late MockSignOut signOut;
    late MockUnregisterPushToken unregisterPushToken;
    late MockClearUserLocalData clearUserLocalData;

    setUp(() {
      getMyAccount = MockGetMyAccount();
      getAppInfo = MockGetAppInfo();
      getLanguagePreference = MockGetLanguagePreference();
      getThemePreference = MockGetThemePreference();
      setLanguage = MockSetLanguage();
      setThemeMode = MockSetThemeMode();
      syncPendingLanguage = MockSyncPendingLanguage();
      openAppLink = MockOpenAppLink();
      signOut = MockSignOut();
      unregisterPushToken = MockUnregisterPushToken();
      clearUserLocalData = MockClearUserLocalData();

      when(
        () => getMyAccount(any()),
      ).thenAnswer((_) async => const Right(profile));
      when(
        () => getAppInfo(any()),
      ).thenAnswer((_) async => const Right(info));
      when(
        () => getLanguagePreference(any()),
      ).thenAnswer((_) async => const Right('en'));
      when(
        () => getThemePreference(any()),
      ).thenAnswer((_) async => const Right(AppThemeMode.system));
      when(
        () => syncPendingLanguage(any()),
      ).thenAnswer((_) async => const Right(unit));
      when(
        () => setLanguage(any()),
      ).thenAnswer((_) async => const Right(unit));
      when(
        () => setThemeMode(any()),
      ).thenAnswer((_) async => const Right(unit));
      when(
        () => openAppLink(any()),
      ).thenAnswer((_) async => const Right(unit));
      when(
        () => signOut(any()),
      ).thenAnswer((_) async => const Right(unit));
      when(
        () => unregisterPushToken(any()),
      ).thenAnswer((_) async => const Right(unit));
      when(
        () => clearUserLocalData(any()),
      ).thenAnswer((_) async => const Right(unit));
    });

    SettingsCubit buildCubit() => SettingsCubit(
      getMyAccount,
      getAppInfo,
      getLanguagePreference,
      getThemePreference,
      setLanguage,
      setThemeMode,
      syncPendingLanguage,
      openAppLink,
      signOut,
      unregisterPushToken,
      clearUserLocalData,
    );

    blocTest<SettingsCubit, SettingsState>(
      'load syncs pending language and loads account, info and preferences',
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<SettingsState>().having(
          (state) => state.status,
          'status',
          SettingsStatus.loading,
        ),
        isA<SettingsState>()
            .having((state) => state.status, 'status', SettingsStatus.ready)
            .having((state) => state.account, 'account', profile)
            .having((state) => state.appInfo, 'appInfo', info)
            .having((state) => state.languageCode, 'language', 'en')
            .having((state) => state.themeMode, 'theme', AppThemeMode.system),
      ],
      verify: (_) {
        verify(() => syncPendingLanguage(any())).called(1);
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'load failure stops before reading app info or preferences',
      setUp: () {
        when(
          () => getMyAccount(any()),
        ).thenAnswer((_) async => const Left(NetworkFailure()));
      },
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<SettingsState>().having(
          (state) => state.status,
          'status',
          SettingsStatus.loading,
        ),
        isA<SettingsState>()
            .having((state) => state.status, 'status', SettingsStatus.failure)
            .having((state) => state.failure, 'failure', isA<NetworkFailure>()),
      ],
      verify: (_) {
        verifyNever(() => getAppInfo(any()));
        verifyNever(() => syncPendingLanguage(any()));
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'setLanguage updates immediately on success',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        await cubit.setLanguage('ne');
      },
      skip: 2,
      expect: () => [
        isA<SettingsState>().having(
          (state) => state.languageCode,
          'language',
          'ne',
        ),
      ],
    );

    blocTest<SettingsCubit, SettingsState>(
      'setLanguage rolls back on failure',
      setUp: () {
        when(
          () => setLanguage(any()),
        ).thenAnswer((_) async => const Left(NetworkFailure()));
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        await cubit.setLanguage('ne');
      },
      skip: 2,
      expect: () => [
        isA<SettingsState>().having(
          (state) => state.languageCode,
          'language',
          'ne',
        ),
        isA<SettingsState>()
            .having((state) => state.languageCode, 'language', 'en')
            .having((state) => state.actionFailure, 'failure', isA<NetworkFailure>()),
      ],
    );

    blocTest<SettingsCubit, SettingsState>(
      'setThemeMode rolls back on failure',
      setUp: () {
        when(
          () => setThemeMode(any()),
        ).thenAnswer((_) async => const Left(UnknownFailure()));
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        await cubit.setThemeMode(AppThemeMode.dark);
      },
      skip: 2,
      expect: () => [
        isA<SettingsState>().having(
          (state) => state.themeMode,
          'theme',
          AppThemeMode.dark,
        ),
        isA<SettingsState>()
            .having((state) => state.themeMode, 'theme', AppThemeMode.system)
            .having((state) => state.actionFailure, 'failure', isA<UnknownFailure>()),
      ],
    );

    blocTest<SettingsCubit, SettingsState>(
      'openLink reports failures and can clear them',
      setUp: () {
        when(
          () => openAppLink(any()),
        ).thenAnswer((_) async => const Left(ServerFailure(code: 'link_open_failed')));
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        await cubit.openLink(AppLinkTarget.privacyPolicy);
        cubit.clearActionFailure();
      },
      skip: 2,
      expect: () => [
        isA<SettingsState>().having(
          (state) => state.actionFailure,
          'failure',
          isA<ServerFailure>(),
        ),
        isA<SettingsState>().having(
          (state) => state.actionFailure,
          'failure',
          isNull,
        ),
      ],
    );

    blocTest<SettingsCubit, SettingsState>(
      'logout unregisters push, clears local data, then signs out',
      build: buildCubit,
      act: (cubit) => cubit.logout(),
      verify: (_) {
        verifyInOrder([
          () => unregisterPushToken(any()),
          () => clearUserLocalData(any()),
          () => signOut(any()),
        ]);
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'logout sets logoutCompleted after sign out succeeds',
      build: buildCubit,
      act: (cubit) => cubit.logout(),
      skip: 1,
      expect: () => [
        isA<SettingsState>().having(
          (state) => state.logoutCompleted,
          'logoutCompleted',
          true,
        ),
      ],
    );

    blocTest<SettingsCubit, SettingsState>(
      'logout ignores cleanup failures and still signs out',
      setUp: () {
        when(() => unregisterPushToken(any())).thenAnswer(
          (_) async => const Left(UnknownFailure()),
        );
        when(() => clearUserLocalData(any())).thenThrow(Exception('boom'));
      },
      build: buildCubit,
      act: (cubit) => cubit.logout(),
      skip: 1,
      expect: () => [
        isA<SettingsState>().having(
          (state) => state.logoutCompleted,
          'logoutCompleted',
          true,
        ),
      ],
      verify: (_) {
        verify(() => signOut(any())).called(1);
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'logout emits failure when sign out fails',
      setUp: () {
        when(
          () => signOut(any()),
        ).thenAnswer((_) async => const Left(NetworkFailure()));
      },
      build: buildCubit,
      act: (cubit) => cubit.logout(),
      expect: () => [
        isA<SettingsState>().having(
          (state) => state.isLoggingOut,
          'isLoggingOut',
          true,
        ),
        isA<SettingsState>()
            .having((state) => state.isLoggingOut, 'isLoggingOut', false)
            .having((state) => state.logoutCompleted, 'logoutCompleted', false)
            .having((state) => state.actionFailure, 'failure', isA<NetworkFailure>()),
      ],
    );
  });

  group('PushPreferencesCubit', () {
    late MockGetNotificationPreferences getPreferences;
    late MockSetPushPreferences setPreferences;
    late MockGetNotificationPermission getPermission;
    late MockRequestNotificationPermission requestPermission;
    late MockOpenNotificationSettings openSettings;

    setUp(() {
      getPreferences = MockGetNotificationPreferences();
      setPreferences = MockSetPushPreferences();
      getPermission = MockGetNotificationPermission();
      requestPermission = MockRequestNotificationPermission();
      openSettings = MockOpenNotificationSettings();

      when(
        () => getPreferences(any()),
      ).thenAnswer((_) async => const Right(preferences));
      when(
        () => setPreferences(any()),
      ).thenAnswer((_) async => const Right(preferences));
      when(
        () => getPermission(any()),
      ).thenAnswer((_) async => const Right(NotificationPermissionStatus.granted));
      when(
        () => requestPermission(any()),
      ).thenAnswer((_) async => const Right(NotificationPermissionStatus.granted));
      when(
        () => openSettings(any()),
      ).thenAnswer((_) async => const Right(unit));
    });

    PushPreferencesCubit buildCubit() => PushPreferencesCubit(
      getPreferences,
      setPreferences,
      getPermission,
      requestPermission,
      openSettings,
    );

    blocTest<PushPreferencesCubit, PushPreferencesState>(
      'load emits preferences and permission status',
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<PushPreferencesState>().having(
          (state) => state.status,
          'status',
          PushPreferencesStatus.loading,
        ),
        isA<PushPreferencesState>()
            .having((state) => state.status, 'status', PushPreferencesStatus.ready)
            .having((state) => state.preferences, 'preferences', preferences)
            .having(
              (state) => state.permissionStatus,
              'permission',
              NotificationPermissionStatus.granted,
            ),
      ],
    );

    blocTest<PushPreferencesCubit, PushPreferencesState>(
      'load failure emits failure state',
      setUp: () {
        when(
          () => getPreferences(any()),
        ).thenAnswer((_) async => const Left(NetworkFailure()));
      },
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<PushPreferencesState>().having(
          (state) => state.status,
          'status',
          PushPreferencesStatus.loading,
        ),
        isA<PushPreferencesState>().having(
          (state) => state.status,
          'status',
          PushPreferencesStatus.failure,
        ),
      ],
    );

    blocTest<PushPreferencesCubit, PushPreferencesState>(
      'setPushRequests saves optimistically and emits returned preferences',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        await cubit.setPushRequests(false);
      },
      skip: 2,
      expect: () => [
        isA<PushPreferencesState>().having(
          (state) => state.isSaving,
          'isSaving',
          true,
        ),
        isA<PushPreferencesState>().having(
          (state) => state.isSaving,
          'isSaving',
          false,
        ),
      ],
      verify: (_) {
        verify(
          () => setPreferences(
            const SetPushPreferencesParams(
              preferences: NotificationPreferences(
                pushRequests: false,
                pushUpdates: false,
              ),
            ),
          ),
        ).called(1);
      },
    );

    blocTest<PushPreferencesCubit, PushPreferencesState>(
      'setPushRequests rolls back on save failure',
      setUp: () {
        when(
          () => setPreferences(any()),
        ).thenAnswer((_) async => const Left(ServerFailure(code: 'failed')));
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        await cubit.setPushRequests(false);
      },
      skip: 2,
      expect: () => [
        isA<PushPreferencesState>().having(
          (state) => state.isSaving,
          'isSaving',
          true,
        ),
        isA<PushPreferencesState>()
            .having((state) => state.isSaving, 'isSaving', false)
            .having((state) => state.preferences, 'preferences', preferences)
            .having((state) => state.saveFailure, 'failure', isA<ServerFailure>()),
      ],
    );

    blocTest<PushPreferencesCubit, PushPreferencesState>(
      'enabling without permission requests permission and marks blocked when denied',
      setUp: () {
        when(
          () => getPermission(any()),
        ).thenAnswer((_) async => const Right(NotificationPermissionStatus.denied));
        when(
          () => requestPermission(any()),
        ).thenAnswer(
          (_) async => const Right(
            NotificationPermissionStatus.permanentlyDenied,
          ),
        );
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        await cubit.setPushUpdates(true);
      },
      skip: 2,
      expect: () => [
        isA<PushPreferencesState>()
            .having((state) => state.preferences, 'preferences', preferences)
            .having(
              (state) => state.permissionStatus,
              'permission',
              NotificationPermissionStatus.permanentlyDenied,
            )
            .having((state) => state.permissionBlocked, 'blocked', true),
      ],
      verify: (_) {
        verify(() => requestPermission(any())).called(1);
        verifyNever(() => setPreferences(any()));
      },
    );

    blocTest<PushPreferencesCubit, PushPreferencesState>(
      'enabling without permission saves after permission is granted',
      setUp: () {
        when(
          () => getPermission(any()),
        ).thenAnswer((_) async => const Right(NotificationPermissionStatus.denied));
        when(
          () => requestPermission(any()),
        ).thenAnswer((_) async => const Right(NotificationPermissionStatus.granted));
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        await cubit.setPushUpdates(true);
      },
      skip: 3,
      expect: () => [
        isA<PushPreferencesState>().having(
          (state) => state.isSaving,
          'isSaving',
          false,
        ),
      ],
      verify: (_) {
        verify(() => setPreferences(any())).called(1);
      },
    );

    blocTest<PushPreferencesCubit, PushPreferencesState>(
      'requestPermission updates status and marks permanently denied as blocked',
      setUp: () {
        when(
          () => requestPermission(any()),
        ).thenAnswer(
          (_) async => const Right(
            NotificationPermissionStatus.permanentlyDenied,
          ),
        );
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        await cubit.requestPermission();
      },
      skip: 2,
      expect: () => [
        isA<PushPreferencesState>().having(
          (state) => state.isSaving,
          'isSaving',
          true,
        ),
        isA<PushPreferencesState>()
            .having((state) => state.isSaving, 'isSaving', false)
            .having(
              (state) => state.permissionStatus,
              'permission',
              NotificationPermissionStatus.permanentlyDenied,
            )
            .having((state) => state.permissionBlocked, 'blocked', true),
      ],
    );

    blocTest<PushPreferencesCubit, PushPreferencesState>(
      'refreshPermission updates status without saving preferences',
      setUp: () {
        var checks = 0;
        when(() => getPermission(any())).thenAnswer((_) async {
          checks++;
          return Right(
            checks == 1
                ? NotificationPermissionStatus.denied
                : NotificationPermissionStatus.granted,
          );
        });
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        await cubit.refreshPermission();
      },
      skip: 2,
      expect: () => [
        isA<PushPreferencesState>().having(
          (state) => state.permissionStatus,
          'permission',
          NotificationPermissionStatus.granted,
        ),
      ],
      verify: (_) {
        verifyNever(() => setPreferences(any()));
      },
    );

    blocTest<PushPreferencesCubit, PushPreferencesState>(
      'openSettings failure emits saveFailure',
      setUp: () {
        when(
          () => openSettings(any()),
        ).thenAnswer((_) async => const Left(UnknownFailure()));
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        await cubit.openSettings();
      },
      skip: 2,
      expect: () => [
        isA<PushPreferencesState>().having(
          (state) => state.saveFailure,
          'failure',
          isA<UnknownFailure>(),
        ),
      ],
    );
  });

  group('EditAccountCubit', () {
    late MockGetMyAccount getMyAccount;
    late MockUpdateMyName updateMyName;
    late MockUpdateMyPhone updateMyPhone;

    setUp(() {
      getMyAccount = MockGetMyAccount();
      updateMyName = MockUpdateMyName();
      updateMyPhone = MockUpdateMyPhone();

      when(
        () => getMyAccount(any()),
      ).thenAnswer((_) async => const Right(profile));
      when(
        () => updateMyName(any()),
      ).thenAnswer(
        (_) async => const Right(
          Profile(
            id: 'user-1',
            email: 'donor@example.com',
            fullName: 'New Name',
            phone: '+9779812345678',
          ),
        ),
      );
      when(
        () => updateMyPhone(any()),
      ).thenAnswer(
        (_) async => const Right(
          Profile(
            id: 'user-1',
            email: 'donor@example.com',
            fullName: 'Asha Rai',
            phone: '+9779800000000',
          ),
        ),
      );
    });

    EditAccountCubit buildCubit() =>
        EditAccountCubit(getMyAccount, updateMyName, updateMyPhone);

    blocTest<EditAccountCubit, EditAccountState>(
      'load populates email, name and local phone',
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<EditAccountState>().having(
          (state) => state.status,
          'status',
          EditAccountStatus.loading,
        ),
        isA<EditAccountState>()
            .having((state) => state.status, 'status', EditAccountStatus.ready)
            .having((state) => state.email, 'email', 'donor@example.com')
            .having((state) => state.fullName, 'fullName', 'Asha Rai')
            .having((state) => state.phoneLocal, 'phoneLocal', '9812345678'),
      ],
    );

    blocTest<EditAccountCubit, EditAccountState>(
      'load failure emits mapped failure code',
      setUp: () {
        when(
          () => getMyAccount(any()),
        ).thenAnswer((_) async => const Left(NetworkFailure()));
      },
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<EditAccountState>().having(
          (state) => state.status,
          'status',
          EditAccountStatus.loading,
        ),
        isA<EditAccountState>()
            .having((state) => state.status, 'status', EditAccountStatus.loadFailure)
            .having(
              (state) => state.failureCode,
              'failureCode',
              BackendErrorCode.networkError,
            ),
      ],
    );

    blocTest<EditAccountCubit, EditAccountState>(
      'saveName rejects too-short names locally',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        await cubit.saveName(' A ');
      },
      skip: 2,
      expect: () => [
        isA<EditAccountState>().having(
          (state) => state.fullNameErrorCode,
          'error',
          BackendErrorCode.nameInvalid,
        ),
      ],
      verify: (_) {
        verifyNever(() => updateMyName(any()));
      },
    );

    blocTest<EditAccountCubit, EditAccountState>(
      'saveName trims input and marks the name field saved',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        await cubit.saveName('  New Name  ');
      },
      skip: 2,
      expect: () => [
        isA<EditAccountState>().having(
          (state) => state.status,
          'status',
          EditAccountStatus.savingName,
        ),
        isA<EditAccountState>()
            .having((state) => state.status, 'status', EditAccountStatus.ready)
            .having((state) => state.fullName, 'fullName', 'New Name')
            .having((state) => state.savedField, 'savedField', EditAccountField.name),
      ],
      verify: (_) {
        verify(
          () => updateMyName(const UpdateMyNameParams(fullName: 'New Name')),
        ).called(1);
      },
    );

    blocTest<EditAccountCubit, EditAccountState>(
      'saveName maps server name errors to the field and others globally',
      setUp: () {
        when(() => updateMyName(any())).thenAnswer(
          (_) async => const Left(ServerFailure(code: BackendErrorCode.nameInvalid)),
        );
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        await cubit.saveName('New Name');
      },
      skip: 3,
      expect: () => [
        isA<EditAccountState>().having(
          (state) => state.fullNameErrorCode,
          'error',
          BackendErrorCode.nameInvalid,
        ),
      ],
    );

    blocTest<EditAccountCubit, EditAccountState>(
      'savePhone validates local format before calling the server',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        await cubit.savePhone('12345');
      },
      skip: 2,
      expect: () => [
        isA<EditAccountState>().having(
          (state) => state.phoneLocalErrorCode,
          'error',
          BackendErrorCode.phoneInvalid,
        ),
      ],
      verify: (_) {
        verifyNever(() => updateMyPhone(any()));
      },
    );

    blocTest<EditAccountCubit, EditAccountState>(
      'savePhone sends stored format and marks the phone field saved',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        await cubit.savePhone('9800000000');
      },
      skip: 2,
      expect: () => [
        isA<EditAccountState>().having(
          (state) => state.status,
          'status',
          EditAccountStatus.savingPhone,
        ),
        isA<EditAccountState>()
            .having((state) => state.status, 'status', EditAccountStatus.ready)
            .having((state) => state.phoneLocal, 'phoneLocal', '9800000000')
            .having((state) => state.savedField, 'savedField', EditAccountField.phone),
      ],
      verify: (_) {
        verify(
          () => updateMyPhone(
            const UpdateMyPhoneParams(phone: '+9779800000000'),
          ),
        ).called(1);
      },
    );

    blocTest<EditAccountCubit, EditAccountState>(
      'savePhone maps phone_taken to the field',
      setUp: () {
        when(() => updateMyPhone(any())).thenAnswer(
          (_) async => const Left(
            ServerFailure(code: BackendErrorCode.phoneTaken),
          ),
        );
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        await cubit.savePhone('9800000000');
      },
      skip: 3,
      expect: () => [
        isA<EditAccountState>()
            .having(
              (state) => state.phoneLocalErrorCode,
              'error',
              BackendErrorCode.phoneTaken,
            )
            .having((state) => state.phoneLocal, 'phoneLocal', '9812345678'),
      ],
    );

    test('clearErrors and acknowledgeSaved clear transient state', () async {
      final cubit = buildCubit();
      await cubit.load();
      await cubit.saveName(' A ');
      expect(cubit.state.fullNameErrorCode, BackendErrorCode.nameInvalid);
      cubit.clearErrors();
      expect(cubit.state.fullNameErrorCode, isNull);

      await cubit.saveName('New Name');
      expect(cubit.state.savedField, EditAccountField.name);
      cubit.acknowledgeSaved();
      expect(cubit.state.savedField, isNull);
      await cubit.close();
    });
  });

  group('DeleteAccountCubit', () {
    late MockGetMyAccount getMyAccount;
    late MockDeleteAccount deleteAccount;
    late MockDeleteLocalPushToken deleteLocalPushToken;
    late MockMarkAccountDeletedNotice markNotice;
    late MockSignOut signOut;
    late MockClearUserLocalData clearLocalData;

    setUp(() {
      getMyAccount = MockGetMyAccount();
      deleteAccount = MockDeleteAccount();
      deleteLocalPushToken = MockDeleteLocalPushToken();
      markNotice = MockMarkAccountDeletedNotice();
      signOut = MockSignOut();
      clearLocalData = MockClearUserLocalData();

      when(
        () => getMyAccount(any()),
      ).thenAnswer((_) async => const Right(profile));
      when(
        () => deleteAccount(any()),
      ).thenAnswer((_) async => const Right(unit));
      when(
        () => deleteLocalPushToken(any()),
      ).thenAnswer((_) async => const Right(unit));
      when(() => markNotice()).thenAnswer((_) async => const Right(unit));
      when(
        () => signOut(any()),
      ).thenAnswer((_) async => const Right(unit));
      when(
        () => clearLocalData(any()),
      ).thenAnswer((_) async => const Right(unit));
    });

    DeleteAccountCubit buildCubit() => DeleteAccountCubit(
      getMyAccount,
      deleteAccount,
      deleteLocalPushToken,
      markNotice,
      signOut,
      clearLocalData,
    );

    blocTest<DeleteAccountCubit, DeleteAccountState>(
      'load exposes the account email for typed confirmation',
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<DeleteAccountState>().having(
          (state) => state.status,
          'status',
          DeleteAccountStatus.loading,
        ),
        isA<DeleteAccountState>()
            .having((state) => state.status, 'status', DeleteAccountStatus.ready)
            .having((state) => state.email, 'email', 'donor@example.com'),
      ],
    );

    blocTest<DeleteAccountCubit, DeleteAccountState>(
      'load failure emits loadFailure',
      setUp: () {
        when(
          () => getMyAccount(any()),
        ).thenAnswer((_) async => const Left(NetworkFailure()));
      },
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<DeleteAccountState>().having(
          (state) => state.status,
          'status',
          DeleteAccountStatus.loading,
        ),
        isA<DeleteAccountState>().having(
          (state) => state.status,
          'status',
          DeleteAccountStatus.loadFailure,
        ),
      ],
    );

    blocTest<DeleteAccountCubit, DeleteAccountState>(
      'requestConfirmation and cancelConfirmation toggle confirmation state',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        cubit.requestConfirmation();
        cubit.cancelConfirmation();
      },
      skip: 2,
      expect: () => [
        isA<DeleteAccountState>().having(
          (state) => state.status,
          'status',
          DeleteAccountStatus.confirming,
        ),
        isA<DeleteAccountState>().having(
          (state) => state.status,
          'status',
          DeleteAccountStatus.ready,
        ),
      ],
    );

    blocTest<DeleteAccountCubit, DeleteAccountState>(
      'confirmDeletion cleans up in order and emits success',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        cubit.requestConfirmation();
        await cubit.confirmDeletion();
      },
      skip: 3,
      expect: () => [
        isA<DeleteAccountState>().having(
          (state) => state.status,
          'status',
          DeleteAccountStatus.deleting,
        ),
        isA<DeleteAccountState>().having(
          (state) => state.status,
          'status',
          DeleteAccountStatus.success,
        ),
      ],
      verify: (_) {
        verifyInOrder([
          () => deleteAccount(any()),
          () => deleteLocalPushToken(any()),
          () => markNotice(),
          () => signOut(any()),
          () => clearLocalData(any()),
        ]);
      },
    );

    blocTest<DeleteAccountCubit, DeleteAccountState>(
      'delete failure emits failure without running cleanup',
      setUp: () {
        when(
          () => deleteAccount(any()),
        ).thenAnswer((_) async => const Left(NetworkFailure()));
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        cubit.requestConfirmation();
        await cubit.confirmDeletion();
      },
      skip: 3,
      expect: () => [
        isA<DeleteAccountState>().having(
          (state) => state.status,
          'status',
          DeleteAccountStatus.deleting,
        ),
        isA<DeleteAccountState>()
            .having((state) => state.status, 'status', DeleteAccountStatus.failure)
            .having((state) => state.failure, 'failure', isA<NetworkFailure>()),
      ],
      verify: (_) {
        verifyNever(() => deleteLocalPushToken(any()));
        verifyNever(() => markNotice());
        verifyNever(() => signOut(any()));
        verifyNever(() => clearLocalData(any()));
      },
    );

    blocTest<DeleteAccountCubit, DeleteAccountState>(
      'retry repeats deletion after a failure',
      setUp: () {
        var attempts = 0;
        when(() => deleteAccount(any())).thenAnswer((_) async {
          attempts++;
          if (attempts == 1) {
            return const Left(NetworkFailure());
          }
          return const Right(unit);
        });
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        cubit.requestConfirmation();
        await cubit.confirmDeletion();
        await cubit.retry();
      },
      skip: 3,
      expect: () => [
        isA<DeleteAccountState>().having(
          (state) => state.status,
          'status',
          DeleteAccountStatus.deleting,
        ),
        isA<DeleteAccountState>().having(
          (state) => state.status,
          'status',
          DeleteAccountStatus.failure,
        ),
        isA<DeleteAccountState>().having(
          (state) => state.status,
          'status',
          DeleteAccountStatus.deleting,
        ),
        isA<DeleteAccountState>().having(
          (state) => state.status,
          'status',
          DeleteAccountStatus.success,
        ),
      ],
      verify: (_) {
        verify(() => deleteAccount(any())).called(2);
      },
    );

    blocTest<DeleteAccountCubit, DeleteAccountState>(
      'cleanup failures are ignored after server deletion',
      setUp: () {
        when(
          () => deleteLocalPushToken(any()),
        ).thenAnswer((_) async => const Left(UnknownFailure()));
        when(() => markNotice()).thenThrow(Exception('cache'));
        when(
          () => signOut(any()),
        ).thenThrow(Exception('network'));
        when(
          () => clearLocalData(any()),
        ).thenThrow(Exception('cache'));
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        cubit.requestConfirmation();
        await cubit.confirmDeletion();
      },
      skip: 3,
      expect: () => [
        isA<DeleteAccountState>().having(
          (state) => state.status,
          'status',
          DeleteAccountStatus.deleting,
        ),
        isA<DeleteAccountState>().having(
          (state) => state.status,
          'status',
          DeleteAccountStatus.success,
        ),
      ],
    );
  });
}
