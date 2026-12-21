import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/auth/data/dev/dev_dummy_auth.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/app_user.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:blood_donor_finder/features/splash/data/dev/dev_dummy_auth_session_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

void main() {
  late DevDummyBackend backend;
  late DevDummyAuthRepository auth;
  late DevDummyProfileRepository profiles;
  late DevDummyAuthSessionDataSource session;

  const email = 'donor@example.com';
  const user = AppUser(id: DevDummyAuthRepository.userId, email: email);

  setUp(() {
    backend = DevDummyBackend();
    auth = DevDummyAuthRepository(backend);
    profiles = DevDummyProfileRepository(backend);
    session = DevDummyAuthSessionDataSource(backend);
  });

  tearDown(() => backend.dispose());

  group('DevDummyAuthRepository', () {
    test('sendEmailOtp succeeds without creating a user', () async {
      final result = await auth.sendEmailOtp(email);

      expect(result.isRight(), isTrue);
      expect(backend.user, isNull);
    });

    test('verifyEmailOtp signs in and emits the user', () async {
      final events = <AppUser?>[];
      final subscription = auth.watchAuthState().listen(events.add);
      await pumpEventQueue();

      final result = await auth.verifyEmailOtp(email: email, token: '123456');
      await pumpEventQueue();

      expect(result, const Right<Failure, AppUser>(user));
      expect(backend.user, user);
      expect(events, [null, user]);

      await subscription.cancel();
    });

    test('signOut clears the user and emits null', () async {
      await auth.verifyEmailOtp(email: email, token: '123456');
      final events = <AppUser?>[];
      final subscription = auth.watchAuthState().listen(events.add);
      await pumpEventQueue();

      final result = await auth.signOut();
      await pumpEventQueue();

      expect(result.isRight(), isTrue);
      expect(backend.user, isNull);
      expect(events, [user, null]);

      await subscription.cancel();
    });

    test('currentUser returns the dummy user after sign-in', () async {
      expect(await auth.currentUser(), const Right<Failure, AppUser?>(null));

      await auth.verifyEmailOtp(email: email, token: '123456');

      expect(await auth.currentUser(), const Right<Failure, AppUser?>(user));
    });
  });

  group('DevDummyProfileRepository', () {
    test('getMyProfile fails without an active dummy session', () async {
      final result = await profiles.getMyProfile();

      expect(
        result,
        const Left<Failure, Profile>(AuthFailure('No active dummy session')),
      );
    });

    test('getMyProfile returns an incomplete profile after sign-in', () async {
      await auth.verifyEmailOtp(email: email, token: '123456');

      final result = await profiles.getMyProfile();

      expect(
        result,
        const Right<Failure, Profile>(
          Profile(id: DevDummyAuthRepository.userId, email: email),
        ),
      );
      expect(
        result.getOrElse((_) => throw StateError('no profile')).isComplete,
        isFalse,
      );
    });

    test('saveMyProfile stores name and phone in memory', () async {
      await auth.verifyEmailOtp(email: email, token: '123456');

      final saved = await profiles.saveMyProfile(
        fullName: 'Asha Rai',
        phone: '+9779812345678',
      );

      const expected = Profile(
        id: DevDummyAuthRepository.userId,
        email: email,
        fullName: 'Asha Rai',
        phone: '+9779812345678',
      );
      expect(saved, const Right<Failure, Profile>(expected));
      expect(
        await profiles.getMyProfile(),
        const Right<Failure, Profile>(expected),
      );
    });

    test('saveMyProfile fails after sign-out', () async {
      await auth.verifyEmailOtp(email: email, token: '123456');
      await auth.signOut();

      final result = await profiles.saveMyProfile(
        fullName: 'Asha Rai',
        phone: '+9779812345678',
      );

      expect(
        result,
        const Left<Failure, Profile>(AuthFailure('No active dummy session')),
      );
    });
  });

  group('DevDummyAuthSessionDataSource', () {
    test('reflects the dummy sign-in state', () async {
      expect(await session.hasActiveSession(), isFalse);

      await auth.verifyEmailOtp(email: email, token: '123456');
      expect(await session.hasActiveSession(), isTrue);

      await auth.signOut();
      expect(await session.hasActiveSession(), isFalse);
    });
  });
}
