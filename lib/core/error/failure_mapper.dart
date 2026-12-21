import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/l10n/app_localizations.dart';

/// Extracts a machine-readable error code from a [Failure], when available.
String? errorCodeOf(Failure failure) {
  return switch (failure) {
    AuthFailure(:final code) => code,
    ServerFailure(:final code) => code,
    ValidationFailure(:final code) => code,
    LocationFailure(:final code) => code,
    NetworkFailure() => BackendErrorCode.networkError,
    _ => null,
  };
}

/// Maps any [Failure] to a localized user-facing message.
String failureMessage(Failure failure, AppLocalizations l10n) {
  return ErrorCodeMapper.map(errorCodeOf(failure), l10n);
}
