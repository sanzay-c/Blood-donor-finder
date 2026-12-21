/// Base exception for data-layer and infrastructure errors.
sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Thrown when a network request fails due to connectivity or timeout.
final class NetworkException extends AppException {
  const NetworkException([super.message = 'Network connection failed']);
}

/// Thrown when authentication or session validation fails.
final class AuthException extends AppException {
  const AuthException([super.message = 'Authentication failed', this.code]);

  /// Optional machine-readable error code mapped to a user-facing message.
  final String? code;
}

/// Thrown when local or remote input validation fails.
final class ValidationException extends AppException {
  const ValidationException([super.message = 'Validation failed']);
}

/// Thrown when the backend returns an error response with a structured code.
final class ServerException extends AppException {
  const ServerException({required this.code, String message = 'Server error'})
    : super(message);

  final String code;
}

/// Thrown when reading or writing local cache/preferences fails.
final class CacheException extends AppException {
  const CacheException([super.message = 'Local storage error']);
}
