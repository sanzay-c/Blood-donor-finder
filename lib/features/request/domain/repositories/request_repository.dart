import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class RequestRepository {
  Future<Either<Failure, String>> createBloodRequest(NewRequestDraft draft);
}

abstract interface class RecentHospitalsRepository {
  Future<Either<Failure, List<String>>> getRecentHospitals();

  Future<Either<Failure, Unit>> saveRecentHospital(String name);
}
