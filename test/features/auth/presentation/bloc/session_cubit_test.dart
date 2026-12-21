import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/app_user.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/get_current_user.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/get_my_profile.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/sign_out.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/session_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockWatchAuthState extends Mock implements WatchAuthState {}

class MockGetCurrentUser extends Mock implements GetCurrentUser {}

class MockGetMyProfile extends Mock implements GetMyProfile {}

class MockSignOut extends Mock implements SignOut {}

void main() {
  late MockWatchAuthState watchAuthState;
  late MockGetCurrentUser getCurrentUser;
  late MockGetMyProfile getMyProfile;
  late MockSignOut signOut;
  late StreamController<AppUser?> authController;

  const user = AppUser(id: 'user-1', email: 'donor@example.com');
  const completeProfile = Profile(
    id: 'user-1',
    email: 'donor@example.com',
    fullName: 'Asha Rai',
    phone: '+9779812345678',
  );
  const incompleteProfile = Profile(id: 'user-1', email: 'donor@example.com');

  setUpAll(() {
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    watchAuthState = MockWatchAuthState();
    getCurrentUser = MockGetCurrentUser();
    getMyProfile = MockGetMyProfile();
    signOut = MockSignOut();
    authController = StreamController<AppUser?>.broadcast();

    when(() => watchAuthState(any())).thenAnswer((_) => authController.stream);
    when(
      () => getCurrentUser(any()),
    ).thenAnswer((_) async => const Right<Failure, AppUser?>(null));
    when(
      () => getMyProfile(any()),
    ).thenAnswer((_) async => const Right(completeProfile));
    when(() => signOut(any())).thenAnswer((_) async => const Right(unit));
  });

  tearDown(() async {
    await authController.close();
  });

  SessionCubit buildCubit() =>
      SessionCubit(watchAuthState, getCurrentUser, getMyProfile, signOut);

  test('starts in SessionLoading', () async {
    final cubit = buildCubit();
    expect(cubit.state, isA<SessionLoading>());
    await cubit.close();
  });

  group('start', () {
    blocTest<SessionCubit, SessionState>(
      'emits unauthenticated when the auth stream emits null',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        authController.add(null);
        await pumpEventQueue();
      },
      expect: () => const [SessionUnauthenticated()],
    );

    blocTest<SessionCubit, SessionState>(
      'loads the profile when the auth stream emits a user',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        authController.add(user);
        await pumpEventQueue();
      },
      expect: () => const [
        SessionAuthenticated(user: user, profile: completeProfile),
      ],
    );

    blocTest<SessionCubit, SessionState>(
      'emits SessionFailure when the profile cannot be loaded',
      setUp: () {
        when(
          () => getMyProfile(any()),
        ).thenAnswer((_) async => const Left(NetworkFailure()));
      },
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        authController.add(user);
        await pumpEventQueue();
      },
      expect: () => const [SessionFailure(NetworkFailure())],
    );

    blocTest<SessionCubit, SessionState>(
      'emits SessionFailure when the auth stream errors while loading',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        authController.addError(Exception('stream failed'));
        await pumpEventQueue();
      },
      expect: () => const [SessionFailure(UnknownFailure())],
    );

    blocTest<SessionCubit, SessionState>(
      'ignores duplicate auth events for the already loaded user',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        authController.add(user);
        await pumpEventQueue();
        authController.add(user);
        await pumpEventQueue();
      },
      expect: () => const [
        SessionAuthenticated(user: user, profile: completeProfile),
      ],
      verify: (_) {
        verify(() => getMyProfile(any())).called(1);
      },
    );

    blocTest<SessionCubit, SessionState>(
      'is idempotent',
      build: buildCubit,
      act: (cubit) {
        cubit.start();
        cubit.start();
      },
      expect: () => const [],
      verify: (_) {
        verify(() => watchAuthState(any())).called(1);
      },
    );
  });

  group('handleSignedIn', () {
    blocTest<SessionCubit, SessionState>(
      'loads the profile for the signed-in user',
      build: buildCubit,
      act: (cubit) => cubit.handleSignedIn(user),
      expect: () => const [
        SessionAuthenticated(user: user, profile: completeProfile),
      ],
    );

    blocTest<SessionCubit, SessionState>(
      'keeps incomplete profiles detectable through the state getter',
      setUp: () {
        when(
          () => getMyProfile(any()),
        ).thenAnswer((_) async => const Right(incompleteProfile));
      },
      build: buildCubit,
      act: (cubit) => cubit.handleSignedIn(user),
      expect: () => const [
        SessionAuthenticated(user: user, profile: incompleteProfile),
      ],
      verify: (cubit) {
        final state = cubit.state as SessionAuthenticated;
        expect(state.isProfileComplete, isFalse);
      },
    );
  });

  group('refresh', () {
    blocTest<SessionCubit, SessionState>(
      'emits unauthenticated when there is no persisted user',
      build: buildCubit,
      act: (cubit) => cubit.refresh(),
      expect: () => const [SessionUnauthenticated()],
      verify: (_) {
        verifyNever(() => getMyProfile(any()));
      },
    );

    blocTest<SessionCubit, SessionState>(
      'loads the profile when a persisted user exists',
      setUp: () {
        when(
          () => getCurrentUser(any()),
        ).thenAnswer((_) async => const Right<Failure, AppUser?>(user));
      },
      build: buildCubit,
      act: (cubit) => cubit.refresh(),
      expect: () => const [
        SessionAuthenticated(user: user, profile: completeProfile),
      ],
    );

    blocTest<SessionCubit, SessionState>(
      'emits SessionFailure when reading the current user fails',
      setUp: () {
        when(
          () => getCurrentUser(any()),
        ).thenAnswer((_) async => const Left(AuthFailure('no session')));
      },
      build: buildCubit,
      act: (cubit) => cubit.refresh(),
      expect: () => const [SessionFailure(AuthFailure('no session'))],
    );
  });

  group('applyProfile', () {
    blocTest<SessionCubit, SessionState>(
      'updates an authenticated session without reloading the profile',
      seed: () =>
          const SessionAuthenticated(user: user, profile: incompleteProfile),
      build: buildCubit,
      act: (cubit) => cubit.applyProfile(completeProfile),
      expect: () => const [
        SessionAuthenticated(user: user, profile: completeProfile),
      ],
      verify: (_) {
        verifyNever(() => getMyProfile(any()));
      },
    );

    blocTest<SessionCubit, SessionState>(
      'refreshes when no authenticated session is loaded yet',
      setUp: () {
        when(
          () => getCurrentUser(any()),
        ).thenAnswer((_) async => const Right<Failure, AppUser?>(user));
      },
      build: buildCubit,
      act: (cubit) => cubit.applyProfile(completeProfile),
      expect: () => const [
        SessionAuthenticated(user: user, profile: completeProfile),
      ],
      verify: (_) {
        verify(() => getCurrentUser(any())).called(1);
      },
    );
  });

  group('signOut', () {
    blocTest<SessionCubit, SessionState>(
      'emits unauthenticated on success',
      build: buildCubit,
      act: (cubit) => cubit.signOut(),
      expect: () => const [SessionUnauthenticated()],
      verify: (_) {
        verify(() => signOut(any())).called(1);
      },
    );

    test('returns the failure without changing state', () async {
      const failure = AuthFailure('could not sign out');
      when(() => signOut(any())).thenAnswer((_) async => const Left(failure));
      final cubit = buildCubit();

      final result = await cubit.signOut();

      expect(result, failure);
      expect(cubit.state, isA<SessionLoading>());
      await cubit.close();
    });
  });
}
