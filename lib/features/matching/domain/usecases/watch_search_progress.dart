import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/search_progress.dart';
import 'package:blood_donor_finder/features/matching/domain/repositories/matching_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Watches live matching progress for one request.
@injectable
class WatchSearchProgress {
  const WatchSearchProgress(this._repository);

  final MatchingRepository _repository;

  Stream<Either<Failure, SearchProgress>> call(String requestId) {
    return _repository.watchSearchProgress(requestId.trim());
  }
}
