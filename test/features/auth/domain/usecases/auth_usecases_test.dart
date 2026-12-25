import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/app_user.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:blood_donor_finder/features/auth/domain/repositories/auth_repository.dart';
import 'package:blood_donor_finder/features/auth/domain/repositories/profile_repository.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/get_current_user.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/get_my_profile.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/save_my_profile.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/send_email_otp.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/sign_out.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/verify_email_otp.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockProfileRepository extends Mock implements ProfileRepository {}

void main() {
  late MockAuthRepository authRepository;
  late MockProfileRepository profileRepository;

  const user = AppUser(id: 'user-1', email: 'donor@example.com');
  const profile = Profile(
    id: 'user-1',
    email: 'donor@example.com',
    fullName: 'Asha Rai',
    phone: '+9779812345678',
  );

  setUp(() {
    authRepository = MockAuthRepository();
    profileRepository = MockProfileRepository();
  });

  test('SendEmailOtp delegates the email to the repository', () async {
    when(
      () => authRepository.sendEmailOtp(
        'donor@example.com',
        shouldCreateUser: true,
      ),
    ).thenAnswer((_) async => const Right(unit));

    final result = await SendEmailOtp(authRepository)(
      const SendEmailOtpParams(email: 'donor@example.com'),
    );

    expect(result.isRight(), isTrue);
    verify(
      () => authRepository.sendEmailOtp(
        'donor@example.com',
        shouldCreateUser: true,
      ),
    ).called(1);
  });

  test('VerifyEmailOtp delegates email and token to the repository', () async {
    when(
      () => authRepository.verifyEmailOtp(
        email: 'donor@example.com',
        token: '123456',
      ),
    ).thenAnswer((_) async => const Right(user));

    final result = await VerifyEmailOtp(authRepository)(
      const VerifyEmailOtpParams(email: 'donor@example.com', token: '123456'),
    );

    expect(result, const Right<Failure, AppUser>(user));
    verify(
      () => authRepository.verifyEmailOtp(
        email: 'donor@example.com',
        token: '123456',
      ),
    ).called(1);
  });

  test('SignOut delegates to the repository', () async {
    when(
      () => authRepository.signOut(),
    ).thenAnswer((_) async => const Right(unit));

    final result = await SignOut(authRepository)(const NoParams());

    expect(result.isRight(), isTrue);
    verify(() => authRepository.signOut()).called(1);
  });

  test('WatchAuthState forwards the repository stream', () async {
    when(
      () => authRepository.watchAuthState(),
    ).thenAnswer((_) => Stream.value(user));

    final stream = WatchAuthState(authRepository)(const NoParams());

    await expectLater(stream, emits(user));
  });

  test('GetCurrentUser returns the persisted user', () async {
    when(
      () => authRepository.currentUser(),
    ).thenAnswer((_) async => const Right(user));

    final result = await GetCurrentUser(authRepository)(const NoParams());

    expect(result, const Right<Failure, AppUser?>(user));
  });

  test('GetCurrentUser returns null when signed out', () async {
    when(
      () => authRepository.currentUser(),
    ).thenAnswer((_) async => const Right(null));

    final result = await GetCurrentUser(authRepository)(const NoParams());

    expect(result, const Right<Failure, AppUser?>(null));
  });

  test('GetMyProfile delegates to the profile repository', () async {
    when(
      () => profileRepository.getMyProfile(),
    ).thenAnswer((_) async => const Right(profile));

    final result = await GetMyProfile(profileRepository)(const NoParams());

    expect(result, const Right<Failure, Profile>(profile));
    verify(() => profileRepository.getMyProfile()).called(1);
  });

  test('SaveMyProfile delegates name and stored phone', () async {
    when(
      () => profileRepository.saveMyProfile(
        fullName: 'Asha Rai',
        phone: '+9779812345678',
      ),
    ).thenAnswer((_) async => const Right(profile));

    final result = await SaveMyProfile(profileRepository)(
      const SaveMyProfileParams(fullName: 'Asha Rai', phone: '+9779812345678'),
    );

    expect(result, const Right<Failure, Profile>(profile));
    verify(
      () => profileRepository.saveMyProfile(
        fullName: 'Asha Rai',
        phone: '+9779812345678',
      ),
    ).called(1);
  });

  test('use cases propagate repository failures', () async {
    const failure = NetworkFailure();
    when(
      () => profileRepository.getMyProfile(),
    ).thenAnswer((_) async => const Left(failure));

    final result = await GetMyProfile(profileRepository)(const NoParams());

    expect(result, const Left<Failure, Profile>(failure));
  });
}
