import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/search_progress.dart';
import 'package:fpdart/fpdart.dart';

/// Read-only matching progress plus the owner-only request cancellation action.
abstract interface class MatchingRepository {
  Stream<Either<Failure, SearchProgress>> watchSearchProgress(String requestId);

  Future<Either<Failure, Unit>> closeRequest(
    String requestId, {
    required String status,
  });
}
