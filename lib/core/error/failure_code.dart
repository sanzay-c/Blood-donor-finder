import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';

String failureCode(Failure failure) {
  return switch (failure) {
    NetworkFailure() => BackendErrorCode.networkError,
    AuthFailure(:final code) => code ?? BackendErrorCode.notAuthenticated,
    ValidationFailure(:final code) => code ?? 'validation_error',
    ServerFailure(:final code) => code,
    LocationFailure() => failure.code,
    UnknownFailure() => 'server_error',
  };
}
