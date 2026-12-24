import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/notifications/domain/entities/notification_permission.dart';
import 'package:blood_donor_finder/features/notifications/domain/usecases/notification_permission_usecases.dart';
import 'package:blood_donor_finder/features/settings/domain/entities/notification_preferences.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/get_notification_preferences.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/set_push_preferences.dart';
import 'package:blood_donor_finder/features/settings/presentation/bloc/push_preferences_cubit.dart';
import 'package:blood_donor_finder/features/settings/presentation/widgets/notification_settings_section.dart';
import 'package:blood_donor_finder/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetNotificationPreferences extends Mock
    implements GetNotificationPreferences {}

class MockSetPushPreferences extends Mock implements SetPushPreferences {}

class MockGetNotificationPermission extends Mock
    implements GetNotificationPermission {}

class MockRequestNotificationPermission extends Mock
    implements RequestNotificationPermission {}

class MockOpenNotificationSettings extends Mock
    implements OpenNotificationSettings {}

void main() {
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
    registerFallbackValue(
      const SetPushPreferencesParams(preferences: NotificationPreferences()),
    );
  });

  PushPreferencesCubit createCubit() {
    return PushPreferencesCubit(
      getPreferences,
      setPreferences,
      getPermission,
      requestPermission,
      openSettings,
    );
  }

  testWidgets('shows loaded preferences and saves an enabled switch', (
    tester,
  ) async {
    when(() => getPreferences(const NoParams())).thenAnswer(
      (_) async => const Right(
        NotificationPreferences(pushRequests: true, pushUpdates: false),
      ),
    );
    when(() => getPermission(const NoParams())).thenAnswer(
      (_) async => const Right(NotificationPermissionStatus.granted),
    );
    when(() => setPreferences(any())).thenAnswer((invocation) async {
      final params =
          invocation.positionalArguments.first as SetPushPreferencesParams;
      return Right(params.preferences);
    });
    final cubit = createCubit();
    await cubit.load();

    await tester.pumpWidget(_testApp(cubit));
    await tester.pumpAndSettle();

    expect(find.text('Allowed'), findsOneWidget);
    expect(find.text('Requests near me'), findsOneWidget);
    expect(
      find.text('Updates about my requests and donations'),
      findsOneWidget,
    );

    await tester.ensureVisible(
      find.text('Updates about my requests and donations'),
    );
    await tester.tap(find.text('Updates about my requests and donations'));
    await tester.pumpAndSettle();

    final params =
        verify(() => setPreferences(captureAny())).captured.single
            as SetPushPreferencesParams;
    expect(
      params.preferences,
      const NotificationPreferences(pushRequests: true, pushUpdates: true),
    );
    expect(cubit.state.preferences.pushUpdates, isTrue);
    await cubit.close();
  });

  testWidgets('requests permission before enabling notifications', (
    tester,
  ) async {
    when(() => getPreferences(const NoParams())).thenAnswer(
      (_) async => const Right(
        NotificationPreferences(pushRequests: false, pushUpdates: false),
      ),
    );
    when(
      () => getPermission(const NoParams()),
    ).thenAnswer((_) async => const Right(NotificationPermissionStatus.denied));
    when(() => requestPermission(const NoParams())).thenAnswer(
      (_) async => const Right(NotificationPermissionStatus.granted),
    );
    final cubit = createCubit();
    await cubit.load();

    await tester.pumpWidget(_testApp(cubit));
    await tester.pumpAndSettle();

    expect(find.text('Not allowed'), findsOneWidget);
    await tester.ensureVisible(find.text('Allow notifications'));
    await tester.tap(find.text('Allow notifications'));
    await tester.pumpAndSettle();

    verify(() => requestPermission(const NoParams())).called(1);
    verifyNever(() => setPreferences(any()));
    expect(cubit.state.permissionStatus, NotificationPermissionStatus.granted);
    expect(find.text('Allowed'), findsOneWidget);
    await cubit.close();
  });

  testWidgets('offers device settings when permission is blocked', (
    tester,
  ) async {
    when(
      () => getPreferences(const NoParams()),
    ).thenAnswer((_) async => const Right(NotificationPreferences()));
    when(() => getPermission(const NoParams())).thenAnswer(
      (_) async => const Right(NotificationPermissionStatus.permanentlyDenied),
    );
    when(
      () => openSettings(const NoParams()),
    ).thenAnswer((_) async => const Right(unit));
    final cubit = createCubit();
    await cubit.load();

    await tester.pumpWidget(_testApp(cubit));
    await tester.pumpAndSettle();

    expect(find.text('Blocked in device settings'), findsOneWidget);
    await tester.ensureVisible(find.text('Open settings'));
    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();

    verify(() => openSettings(const NoParams())).called(1);
    verifyNever(() => requestPermission(const NoParams()));
    await cubit.close();
  });
}

Widget _testApp(PushPreferencesCubit cubit) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider.value(
        value: cubit,
        child: const Scaffold(
          body: SingleChildScrollView(child: NotificationSettingsSection()),
        ),
      ),
    ),
  );
}
