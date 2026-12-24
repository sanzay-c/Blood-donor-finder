import 'package:equatable/equatable.dart';

enum AdminAccessOutcome {
  unauthenticated,
  notAdmin,
  mfaEnrollmentRequired,
  mfaVerificationRequired,
  authenticated,
}

class AdminSession extends Equatable {
  const AdminSession({
    required this.userId,
    required this.email,
    required this.fullName,
    required this.role,
  });

  final String userId;
  final String email;
  final String fullName;
  final String role;

  @override
  List<Object?> get props => [userId, email, fullName, role];
}

class AdminSessionCheck extends Equatable {
  const AdminSessionCheck({required this.outcome, this.session, this.factorId});

  final AdminAccessOutcome outcome;
  final AdminSession? session;
  final String? factorId;

  @override
  List<Object?> get props => [outcome, session, factorId];
}

class AdminMfaEnrollment extends Equatable {
  const AdminMfaEnrollment({
    required this.factorId,
    required this.secret,
    required this.uri,
  });

  final String factorId;
  final String secret;
  final String uri;

  @override
  List<Object?> get props => [factorId, secret, uri];
}
