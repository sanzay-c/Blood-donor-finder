import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_access.dart';
import 'package:blood_donor_finder/features/admin/domain/usecases/check_admin_session.dart';
import 'package:blood_donor_finder/features/admin/domain/usecases/enroll_admin_totp.dart';
import 'package:blood_donor_finder/features/admin/domain/usecases/send_admin_email_otp.dart';
import 'package:blood_donor_finder/features/admin/domain/usecases/sign_out_admin.dart';
import 'package:blood_donor_finder/features/admin/domain/usecases/verify_admin_email_otp.dart';
import 'package:blood_donor_finder/features/admin/domain/usecases/verify_admin_totp.dart';
import 'package:blood_donor_finder/features/auth/domain/validators/auth_validators.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const Object _unset = Object();

enum AdminAuthStatus {
  checking,
  signedOut,
  otpSent,
  mfaEnrollment,
  mfaChallenge,
  authenticated,
}

class AdminAuthState extends Equatable {
  const AdminAuthState({
    this.status = AdminAuthStatus.checking,
    this.email = '',
    this.isBusy = false,
    this.failureCode,
    this.session,
    this.factorId,
    this.enrollment,
    this.signedOutForInactivity = false,
  });

  final AdminAuthStatus status;
  final String email;
  final bool isBusy;
  final String? failureCode;
  final AdminSession? session;
  final String? factorId;
  final AdminMfaEnrollment? enrollment;
  final bool signedOutForInactivity;

  bool get isAuthenticated =>
      status == AdminAuthStatus.authenticated && session != null;

  AdminAuthState copyWith({
    AdminAuthStatus? status,
    String? email,
    bool? isBusy,
    Object? failureCode = _unset,
    Object? session = _unset,
    Object? factorId = _unset,
    Object? enrollment = _unset,
    bool? signedOutForInactivity,
  }) {
    return AdminAuthState(
      status: status ?? this.status,
      email: email ?? this.email,
      isBusy: isBusy ?? this.isBusy,
      failureCode: identical(failureCode, _unset)
          ? this.failureCode
          : failureCode as String?,
      session: identical(session, _unset)
          ? this.session
          : session as AdminSession?,
      factorId: identical(factorId, _unset)
          ? this.factorId
          : factorId as String?,
      enrollment: identical(enrollment, _unset)
          ? this.enrollment
          : enrollment as AdminMfaEnrollment?,
      signedOutForInactivity:
          signedOutForInactivity ?? this.signedOutForInactivity,
    );
  }

  @override
  List<Object?> get props => [
    status,
    email,
    isBusy,
    failureCode,
    session,
    factorId,
    enrollment,
    signedOutForInactivity,
  ];
}

class AdminAuthCubit extends Cubit<AdminAuthState> {
  AdminAuthCubit(
    this._checkSession,
    this._sendEmailOtp,
    this._verifyEmailOtp,
    this._enrollTotp,
    this._verifyTotp,
    this._signOut,
  ) : super(const AdminAuthState());

  final CheckAdminSession _checkSession;
  final SendAdminEmailOtp _sendEmailOtp;
  final VerifyAdminEmailOtp _verifyEmailOtp;
  final EnrollAdminTotp _enrollTotp;
  final VerifyAdminTotp _verifyTotp;
  final SignOutAdmin _signOut;

  Future<void> start() async {
    if (isClosed) {
      return;
    }
    emit(const AdminAuthState());
    await _refreshSession();
  }

  Future<void> _refreshSession({bool allowEnroll = true}) async {
    final result = await _checkSession(const NoParams());
    if (isClosed) {
      return;
    }
    await result.fold<Future<void>>(
      (failure) async {
        final code = errorCodeOf(failure);
        if (code == BackendErrorCode.notAllowed) {
          await _signOutQuietly();
          if (isClosed) {
            return;
          }
          emit(
            AdminAuthState(
              status: AdminAuthStatus.signedOut,
              email: state.email,
              failureCode: BackendErrorCode.notAllowed,
            ),
          );
          return;
        }
        emit(
          AdminAuthState(
            status: AdminAuthStatus.signedOut,
            email: state.email,
            failureCode: code,
          ),
        );
      },
      (check) async {
        await _applyCheck(check, allowEnroll: allowEnroll);
      },
    );
  }

  Future<void> _applyCheck(
    AdminSessionCheck check, {
    required bool allowEnroll,
  }) async {
    if (isClosed) {
      return;
    }
    final session = check.session;
    switch (check.outcome) {
      case AdminAccessOutcome.unauthenticated:
        emit(
          AdminAuthState(
            status: AdminAuthStatus.signedOut,
            email: session?.email ?? state.email,
          ),
        );
      case AdminAccessOutcome.notAdmin:
        await _signOutQuietly();
        if (isClosed) {
          return;
        }
        emit(
          AdminAuthState(
            status: AdminAuthStatus.signedOut,
            email: session?.email ?? state.email,
            failureCode: BackendErrorCode.notAllowed,
          ),
        );
      case AdminAccessOutcome.mfaEnrollmentRequired:
        if (!allowEnroll &&
            state.status == AdminAuthStatus.mfaEnrollment &&
            state.enrollment != null) {
          emit(
            state.copyWith(
              isBusy: false,
              failureCode: BackendErrorCode.mfaRequired,
            ),
          );
          return;
        }
        emit(
          state.copyWith(
            status: AdminAuthStatus.mfaEnrollment,
            email: session?.email ?? state.email,
            isBusy: true,
            failureCode: null,
            session: session,
            factorId: null,
            enrollment: null,
            signedOutForInactivity: false,
          ),
        );
        final enrolled = await _enrollTotp(const NoParams());
        if (isClosed) {
          return;
        }
        enrolled.fold(
          (failure) => emit(
            state.copyWith(
              status: AdminAuthStatus.mfaEnrollment,
              isBusy: false,
              failureCode: errorCodeOf(failure),
              enrollment: null,
            ),
          ),
          (enrollment) => emit(
            state.copyWith(
              status: AdminAuthStatus.mfaEnrollment,
              isBusy: false,
              failureCode: null,
              enrollment: enrollment,
            ),
          ),
        );
      case AdminAccessOutcome.mfaVerificationRequired:
        emit(
          state.copyWith(
            status: AdminAuthStatus.mfaChallenge,
            email: session?.email ?? state.email,
            isBusy: false,
            failureCode: null,
            session: session,
            factorId: check.factorId,
            enrollment: null,
            signedOutForInactivity: false,
          ),
        );
      case AdminAccessOutcome.authenticated:
        if (session == null) {
          emit(
            AdminAuthState(
              status: AdminAuthStatus.signedOut,
              email: state.email,
              failureCode: BackendErrorCode.serverError,
            ),
          );
          return;
        }
        emit(
          AdminAuthState(
            status: AdminAuthStatus.authenticated,
            email: session.email,
            session: session,
          ),
        );
    }
  }

  Future<void> sendOtp(String rawEmail) async {
    if (state.isBusy) {
      return;
    }
    final email = AuthValidators.normalizeEmail(rawEmail);
    final validation = AuthValidators.validateEmail(email);
    if (validation != null) {
      emit(
        state.copyWith(
          status: AdminAuthStatus.signedOut,
          email: email,
          isBusy: false,
          failureCode: validation,
          signedOutForInactivity: false,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: AdminAuthStatus.signedOut,
        email: email,
        isBusy: true,
        failureCode: null,
        session: null,
        factorId: null,
        enrollment: null,
        signedOutForInactivity: false,
      ),
    );
    final result = await _sendEmailOtp(AdminEmailParams(email: email));
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AdminAuthStatus.signedOut,
          isBusy: false,
          failureCode: errorCodeOf(failure),
        ),
      ),
      (_) => emit(
        state.copyWith(
          status: AdminAuthStatus.otpSent,
          isBusy: false,
          failureCode: null,
        ),
      ),
    );
  }

  Future<void> resendOtp() async {
    if (state.isBusy || state.email.isEmpty) {
      return;
    }
    final email = state.email;
    emit(state.copyWith(isBusy: true, failureCode: null));
    final result = await _sendEmailOtp(AdminEmailParams(email: email));
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AdminAuthStatus.otpSent,
          isBusy: false,
          failureCode: errorCodeOf(failure),
        ),
      ),
      (_) => emit(
        state.copyWith(
          status: AdminAuthStatus.otpSent,
          isBusy: false,
          failureCode: null,
        ),
      ),
    );
  }

  Future<void> verifyOtp(String rawToken) async {
    if (state.isBusy || state.status != AdminAuthStatus.otpSent) {
      return;
    }
    final token = rawToken.trim();
    final validation = AuthValidators.validateOtp(token);
    if (validation != null) {
      emit(state.copyWith(failureCode: validation));
      return;
    }
    emit(state.copyWith(isBusy: true, failureCode: null));
    final result = await _verifyEmailOtp(
      VerifyAdminEmailOtpParams(email: state.email, token: token),
    );
    if (isClosed) {
      return;
    }
    await result.fold<Future<void>>(
      (failure) async {
        emit(
          state.copyWith(
            status: AdminAuthStatus.otpSent,
            isBusy: false,
            failureCode: errorCodeOf(failure),
          ),
        );
      },
      (_) async {
        await _refreshSession();
      },
    );
  }

  Future<void> verifyMfa(String rawCode) async {
    if (state.isBusy) {
      return;
    }
    if (state.status != AdminAuthStatus.mfaChallenge &&
        state.status != AdminAuthStatus.mfaEnrollment) {
      return;
    }
    final code = rawCode.trim();
    final validation = AuthValidators.validateOtp(code);
    if (validation != null) {
      emit(state.copyWith(failureCode: validation));
      return;
    }
    final factorId = state.factorId ?? state.enrollment?.factorId;
    if (factorId == null) {
      emit(state.copyWith(failureCode: BackendErrorCode.mfaRequired));
      return;
    }
    emit(state.copyWith(isBusy: true, failureCode: null));
    final result = await _verifyTotp(
      VerifyAdminTotpParams(factorId: factorId, code: code),
    );
    if (isClosed) {
      return;
    }
    await result.fold<Future<void>>(
      (failure) async {
        emit(state.copyWith(isBusy: false, failureCode: errorCodeOf(failure)));
      },
      (_) async {
        await _refreshSession(allowEnroll: false);
      },
    );
  }

  Future<void> retryEnrollment() async {
    if (state.isBusy || state.status != AdminAuthStatus.mfaEnrollment) {
      return;
    }
    await _refreshSession();
  }

  void changeEmail() {
    if (state.isBusy) {
      return;
    }
    emit(AdminAuthState(status: AdminAuthStatus.signedOut, email: state.email));
  }

  Future<void> signOut() async {
    if (state.status == AdminAuthStatus.signedOut) {
      return;
    }
    final email = state.email;
    final result = await _signOut(const NoParams());
    if (isClosed) {
      return;
    }
    final failure = result.fold<Failure?>((failure) => failure, (_) => null);
    emit(
      AdminAuthState(
        status: AdminAuthStatus.signedOut,
        email: email,
        failureCode: failure == null ? null : errorCodeOf(failure),
      ),
    );
  }

  Future<void> signOutForInactivity() async {
    if (state.status == AdminAuthStatus.signedOut ||
        state.status == AdminAuthStatus.checking) {
      return;
    }
    final email = state.email;
    await _signOutQuietly();
    if (isClosed) {
      return;
    }
    emit(
      AdminAuthState(
        status: AdminAuthStatus.signedOut,
        email: email,
        signedOutForInactivity: true,
      ),
    );
  }

  Future<void> _signOutQuietly() async {
    try {
      await _signOut(const NoParams());
    } catch (_) {}
  }
}
