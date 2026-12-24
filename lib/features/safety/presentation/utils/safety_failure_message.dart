import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/l10n/app_localizations.dart';

/// Localized safety action errors, with report/block-specific rate-limit copy.
String safetyFailureMessage(Failure failure, AppLocalizations l10n) {
  return switch (errorCodeOf(failure)) {
    BackendErrorCode.rateLimited => l10n.safetyErrorRateLimited,
    BackendErrorCode.notAllowed => l10n.safetyErrorNotAllowed,
    _ => failureMessage(failure, l10n),
  };
}
