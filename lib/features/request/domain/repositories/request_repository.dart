import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_detail.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_filter.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_page_result.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class RequestRepository {
  Future<Either<Failure, String>> createBloodRequest(NewRequestDraft draft);

  Future<Either<Failure, RequestPageResult>> getMyRequests({
    required RequestFilter filter,
    required int page,
  });

  Future<Either<Failure, RequestDetail>> getRequestDetail(String requestId);
}

abstract interface class RecentHospitalsRepository {
  Future<Either<Failure, List<String>>> getRecentHospitals();

  Future<Either<Failure, Unit>> saveRecentHospital(String name);
}
