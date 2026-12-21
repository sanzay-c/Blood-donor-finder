import 'package:equatable/equatable.dart';

/// Base failure returned by domain repositories and use cases.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Failure caused by missing connectivity or network transport errors.
final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Network connection error']);
}

/// Failure caused by invalid, expired, or unauthorized authentication state.
final class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Authentication error', this.code]);

  /// Optional machine-readable error code for localized presentation.
  final String? code;

  @override
  List<Object?> get props => [message, code];
}

/// Failure caused by invalid user or domain input.
final class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'Invalid input', this.code]);

  /// Optional machine-readable error code for localized presentation.
  final String? code;

  @override
  List<Object?> get props => [message, code];
}

/// Reason a device location could not be obtained.
enum LocationFailureReason {
  servicesDisabled,
  permissionDenied,
  permissionDeniedForever,
  unavailable,
}

/// Failure caused by location services, permission, or a position lookup.
final class LocationFailure extends Failure {
  const LocationFailure(this.reason, [String message = 'Location error'])
    : super(message);

  final LocationFailureReason reason;

  String get code => switch (reason) {
    LocationFailureReason.servicesDisabled => 'location_services_disabled',
    LocationFailureReason.permissionDenied => 'location_permission_denied',
    LocationFailureReason.permissionDeniedForever =>
      'location_permission_denied_forever',
    LocationFailureReason.unavailable => 'location_unavailable',
  };

  @override
  List<Object?> get props => [reason, message];
}

/// Failure returned by the backend carrying a machine-readable [code].
final class ServerFailure extends Failure {
  const ServerFailure({required this.code, String message = 'Server error'})
    : super(message);

  final String code;

  @override
  List<Object?> get props => [code, message];
}

/// Fallback failure for unexpected errors.
final class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'An unexpected error occurred']);
}
