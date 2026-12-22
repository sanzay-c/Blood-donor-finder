import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_filter.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_page_result.dart';
import 'package:blood_donor_finder/features/request/domain/repositories/request_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Parameters for one page of the signed-in user's requests.
class GetMyRequestsParams extends Equatable {
  const GetMyRequestsParams({required this.filter, required this.page});

  final RequestFilter filter;
  final int page;

  @override
  List<Object?> get props => [filter, page];
}

/// Loads one server-filtered page of the current user's requests.
@injectable
class GetMyRequests implements UseCase<RequestPageResult, GetMyRequestsParams> {
  const GetMyRequests(this._repository);

  final RequestRepository _repository;

  @override
  Future<Either<Failure, RequestPageResult>> call(GetMyRequestsParams params) {
    if (params.page < 0) {
      return Future.value(
        const Left<Failure, RequestPageResult>(
          ValidationFailure('Invalid page number'),
        ),
      );
    }
    return _repository.getMyRequests(filter: params.filter, page: params.page);
  }
}
