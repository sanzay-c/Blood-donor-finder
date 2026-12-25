import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/app_user.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/send_email_otp.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/sign_in_with_password.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/update_password.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/verify_email_otp.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockSendEmailOtp extends Mock implements SendEmailOtp {}

class MockVerifyEmailOtp extends Mock implements VerifyEmailOtp {}

class MockSignInWithPassword extends Mock implements SignInWithPassword {}

class MockUpdatePassword extends Mock implements UpdatePassword {}

void main() {
  late MockSendEmailOtp sendEmailOtp;
  late MockVerifyEmailOtp verifyEmailOtp;
  late MockSignInWithPassword signInWithPassword;
  late MockUpdatePassword updatePassword;

  const user = AppUser(id: 'user-1', email: 'donor@example.com');

  setUpAll(() {
    registerFallbackValue(const SendEmailOtpParams(email: ''));
    registerFallbackValue(const VerifyEmailOtpParams(email: '', token: ''));
    registerFallbackValue(
      const SignInWithPasswordParams(email: '', password: ''),
    );
    registerFallbackValue(const UpdatePasswordParams(password: ''));
  });

  setUp(() {
    sendEmailOtp = MockSendEmailOtp();
    verifyEmailOtp = MockVerifyEmailOtp();
    signInWithPassword = MockSignInWithPassword();
    updatePassword = MockUpdatePassword();
  });

  AuthCubit buildCubit() => AuthCubit(
    sendEmailOtp,
    verifyEmailOtp,
    signInWithPassword,
    updatePassword,
  );

  group('sendCode', () {
    blocTest<AuthCubit, AuthState>(
      'rejects an invalid email without calling the use case',
      build: buildCubit,
      act: (cubit) => cubit.sendCode('not-an-email'),
      expect: () => const [AuthError(BackendErrorCode.invalidEmail)],
      verify: (_) {
        verifyNever(() => sendEmailOtp(any()));
      },
    );

    blocTest<AuthCubit, AuthState>(
      'normalizes the email and emits sending then code sent',
      setUp: () {
        when(
          () => sendEmailOtp(any()),
        ).thenAnswer((_) async => const Right(unit));
      },
      build: buildCubit,
      act: (cubit) => cubit.sendCode('  Donor@Example.COM '),
      expect: () => const [AuthSendingCode(), AuthCodeSent()],
      verify: (_) {
        final params =
            verify(() => sendEmailOtp(captureAny())).captured.single
                as SendEmailOtpParams;
        expect(params.email, 'donor@example.com');
      },
    );

    blocTest<AuthCubit, AuthState>(
      'emits the failure code when sending fails',
      setUp: () {
        when(() => sendEmailOtp(any())).thenAnswer(
          (_) async => const Left(
            AuthFailure('rate limited', BackendErrorCode.tooManyRequests),
          ),
        );
      },
      build: buildCubit,
      act: (cubit) => cubit.sendCode('donor@example.com'),
      expect: () => const [
        AuthSendingCode(),
        AuthError(BackendErrorCode.tooManyRequests),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'emits a null code for failures without a backend code',
      setUp: () {
        when(
          () => sendEmailOtp(any()),
        ).thenAnswer((_) async => const Left(UnknownFailure()));
      },
      build: buildCubit,
      act: (cubit) => cubit.sendCode('donor@example.com'),
      expect: () => const [AuthSendingCode(), AuthError(null)],
    );
  });

  group('verifyCode', () {
    blocTest<AuthCubit, AuthState>(
      'rejects a token that is not six digits',
      build: buildCubit,
      act: (cubit) =>
          cubit.verifyCode(email: 'donor@example.com', token: '12345'),
      expect: () => const [AuthError(BackendErrorCode.otpInvalid)],
      verify: (_) {
        verifyNever(() => verifyEmailOtp(any()));
      },
    );

    blocTest<AuthCubit, AuthState>(
      'emits verifying then verified with normalized params',
      setUp: () {
        when(
          () => verifyEmailOtp(any()),
        ).thenAnswer((_) async => const Right(user));
      },
      build: buildCubit,
      act: (cubit) =>
          cubit.verifyCode(email: '  Donor@Example.COM ', token: ' 123456 '),
      expect: () => const [AuthVerifying(), AuthVerified(user)],
      verify: (_) {
        final params =
            verify(() => verifyEmailOtp(captureAny())).captured.single
                as VerifyEmailOtpParams;
        expect(params.email, 'donor@example.com');
        expect(params.token, '123456');
      },
    );

    blocTest<AuthCubit, AuthState>(
      'emits the failure code when verification fails',
      setUp: () {
        when(() => verifyEmailOtp(any())).thenAnswer(
          (_) async =>
              const Left(AuthFailure('expired', BackendErrorCode.otpExpired)),
        );
      },
      build: buildCubit,
      act: (cubit) =>
          cubit.verifyCode(email: 'donor@example.com', token: '123456'),
      expect: () => const [
        AuthVerifying(),
        AuthError(BackendErrorCode.otpExpired),
      ],
    );

    test('ignores sendCode while verification is in flight', () async {
      final completer = Completer<Either<Failure, AppUser>>();
      when(() => verifyEmailOtp(any())).thenAnswer((_) => completer.future);
      final cubit = buildCubit();

      final states = <AuthState>[];
      final subscription = cubit.stream.listen(states.add);

      final verification = cubit.verifyCode(
        email: 'donor@example.com',
        token: '123456',
      );
      await cubit.sendCode('donor@example.com');

      expect(cubit.state, isA<AuthVerifying>());
      verifyNever(() => sendEmailOtp(any()));

      completer.complete(const Right(user));
      await verification;
      await pumpEventQueue();

      expect(states, const [AuthVerifying(), AuthVerified(user)]);

      await subscription.cancel();
      await cubit.close();
    });

    group('signInWithPassword', () {
      blocTest<AuthCubit, AuthState>(
        'emits verified after successful password login',
        setUp: () {
          when(
            () => signInWithPassword(any()),
          ).thenAnswer((_) async => const Right(user));
        },
        build: buildCubit,
        act: (cubit) => cubit.signInWithPassword(
          rawEmail: ' Donor@Example.COM ',
          password: 'securepass1',
        ),
        expect: () => const [AuthVerifying(), AuthVerified(user)],
        verify: (_) {
          final params =
              verify(() => signInWithPassword(captureAny())).captured.single
                  as SignInWithPasswordParams;
          expect(params.email, 'donor@example.com');
          expect(params.password, 'securepass1');
        },
      );

      blocTest<AuthCubit, AuthState>(
        'validates password before calling the sign-in use case',
        build: buildCubit,
        act: (cubit) => cubit.signInWithPassword(
          rawEmail: 'donor@example.com',
          password: 'short',
        ),
        expect: () => const [AuthError(BackendErrorCode.passwordTooShort)],
        verify: (_) {
          verifyNever(() => signInWithPassword(any()));
        },
      );
    });

    group('setPassword', () {
      blocTest<AuthCubit, AuthState>(
        'rejects mismatched confirmation without calling update',
        build: buildCubit,
        act: (cubit) => cubit.setPassword(
          password: 'securepass1',
          confirmation: 'securepass2',
        ),
        expect: () => const [AuthError(BackendErrorCode.passwordMismatch)],
        verify: (_) {
          verifyNever(() => updatePassword(any()));
        },
      );

      blocTest<AuthCubit, AuthState>(
        'updates the password after validation',
        setUp: () {
          when(
            () => updatePassword(any()),
          ).thenAnswer((_) async => const Right(unit));
        },
        build: buildCubit,
        act: (cubit) => cubit.setPassword(
          password: 'securepass1',
          confirmation: 'securepass1',
        ),
        expect: () => const [AuthUpdatingPassword(), AuthPasswordUpdated()],
      );
    });
  });

  group('resetError', () {
    blocTest<AuthCubit, AuthState>(
      'clears an error back to initial',
      build: buildCubit,
      act: (cubit) async {
        await cubit.sendCode('not-an-email');
        cubit.resetError();
      },
      expect: () => const [
        AuthError(BackendErrorCode.invalidEmail),
        AuthInitial(),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'does nothing when there is no error',
      build: buildCubit,
      act: (cubit) => cubit.resetError(),
      expect: () => const [],
    );
  });
}
