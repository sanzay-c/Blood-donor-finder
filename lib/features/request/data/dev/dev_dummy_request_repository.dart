import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/request/data/dev/dev_dummy_request_store.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';
import 'package:blood_donor_finder/features/request/domain/repositories/request_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Dev-only request repository that stores created requests in memory.
class DevDummyRequestRepository implements RequestRepository {
  DevDummyRequestRepository(this._store);

  final DevDummyRequestStore _store;

  @override
  Future<Either<Failure, String>> createBloodRequest(
    NewRequestDraft draft,
  ) async {
    return Right(_store.add(draft));
  }
}
