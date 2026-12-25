import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/app_user.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/send_email_otp.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/sign_in_with_password.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/update_password.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/verify_email_otp.dart';
import 'package:blood_donor_finder/features/auth/domain/validators/auth_validators.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Base state for [AuthCubit].
sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => const [];
}

/// Nothing requested yet or errors were cleared.
final class AuthInitial extends AuthState {
  const AuthInitial();
}

/// An email OTP is being sent (initial send or resend).
final class AuthSendingCode extends AuthState {
  const AuthSendingCode();
}

/// An email OTP was accepted for delivery.
final class AuthCodeSent extends AuthState {
  const AuthCodeSent();
}

/// The entered OTP is being verified.
final class AuthVerifying extends AuthState {
  const AuthVerifying();
}

/// The OTP verified and a session user is available.
final class AuthVerified extends AuthState {
  const AuthVerified(this.user);

  final AppUser user;

  @override
  List<Object?> get props => [user];
}

final class AuthUpdatingPassword extends AuthState {
  const AuthUpdatingPassword();
}

final class AuthPasswordUpdated extends AuthState {
  const AuthPasswordUpdated();
}

/// The last auth action failed with an optional localized-error code.
final class AuthError extends AuthState {
  const AuthError(this.code);

  final String? code;

  @override
  List<Object?> get props => [code];
}

/// Handles the email OTP send, resend, and verification flow.
@injectable
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(
    this._sendEmailOtp,
    this._verifyEmailOtp,
    this._signInWithPassword,
    this._updatePassword,
  ) : super(const AuthInitial());

  final SendEmailOtp _sendEmailOtp;
  final VerifyEmailOtp _verifyEmailOtp;
  final SignInWithPassword _signInWithPassword;
  final UpdatePassword _updatePassword;

  /// Validates [rawEmail], asks Supabase to send a 6-digit OTP.
  Future<void> sendCode(String rawEmail, {bool shouldCreateUser = true}) async {
    if (state is AuthSendingCode ||
        state is AuthVerifying ||
        state is AuthVerified) {
      return;
    }
    final email = AuthValidators.normalizeEmail(rawEmail);
    final validationCode = AuthValidators.validateEmail(email);
    if (validationCode != null) {
      emit(AuthError(validationCode));
      return;
    }

    emit(const AuthSendingCode());
    final result = await _sendEmailOtp(
      SendEmailOtpParams(email: email, shouldCreateUser: shouldCreateUser),
    );
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(AuthError(errorCodeOf(failure))),
      (_) => emit(const AuthCodeSent()),
    );
  }

  Future<void> signInWithPassword({
    required String rawEmail,
    required String password,
  }) async {
    if (state is AuthSendingCode ||
        state is AuthVerifying ||
        state is AuthVerified ||
        state is AuthUpdatingPassword) {
      return;
    }
    final email = AuthValidators.normalizeEmail(rawEmail);
    final emailError = AuthValidators.validateEmail(email);
    final passwordError = AuthValidators.validatePassword(password);
    if (emailError != null) {
      emit(AuthError(emailError));
      return;
    }
    if (passwordError != null) {
      emit(AuthError(passwordError));
      return;
    }
    emit(const AuthVerifying());
    final result = await _signInWithPassword(
      SignInWithPasswordParams(email: email, password: password),
    );
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(AuthError(errorCodeOf(failure))),
      (user) => emit(AuthVerified(user)),
    );
  }

  Future<void> setPassword({
    required String password,
    required String confirmation,
  }) async {
    if (state is AuthUpdatingPassword) {
      return;
    }
    final passwordError = AuthValidators.validatePassword(password);
    final confirmationError = AuthValidators.validatePasswordConfirmation(
      password,
      confirmation,
    );
    if (passwordError != null) {
      emit(AuthError(passwordError));
      return;
    }
    if (confirmationError != null) {
      emit(AuthError(confirmationError));
      return;
    }
    emit(const AuthUpdatingPassword());
    final result = await _updatePassword(
      UpdatePasswordParams(password: password),
    );
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(AuthError(errorCodeOf(failure))),
      (_) => emit(const AuthPasswordUpdated()),
    );
  }

  /// Validates and verifies [token] for [email].
  Future<void> verifyCode({
    required String email,
    required String token,
  }) async {
    if (state is AuthVerifying ||
        state is AuthVerified ||
        state is AuthSendingCode) {
      return;
    }
    final normalizedEmail = AuthValidators.normalizeEmail(email);
    final normalizedToken = token.trim();

    final emailError = AuthValidators.validateEmail(normalizedEmail);
    if (emailError != null) {
      emit(AuthError(emailError));
      return;
    }
    final otpError = AuthValidators.validateOtp(normalizedToken);
    if (otpError != null) {
      emit(AuthError(otpError));
      return;
    }

    emit(const AuthVerifying());
    final result = await _verifyEmailOtp(
      VerifyEmailOtpParams(email: normalizedEmail, token: normalizedToken),
    );
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(AuthError(errorCodeOf(failure))),
      (user) => emit(AuthVerified(user)),
    );
  }

  /// Clears a visible error when the user edits an input.
  void resetError() {
    if (state is AuthError) {
      emit(const AuthInitial());
    }
  }
}
