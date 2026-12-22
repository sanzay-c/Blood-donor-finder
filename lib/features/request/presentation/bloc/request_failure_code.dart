import 'package:blood_donor_finder/core/error/failure_code.dart';
import 'package:blood_donor_finder/core/error/failures.dart';

/// Converts a domain failure to a localizable backend error code.
String requestFailureCode(Failure failure) {
  return failureCode(failure);
}
