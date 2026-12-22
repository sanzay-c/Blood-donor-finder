import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/incoming/domain/constants/incoming_constants.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_filter.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_page_result.dart';
import 'package:blood_donor_finder/features/incoming/domain/repositories/incoming_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

class ListIncomingRequestsParams extends Equatable {
  const ListIncomingRequestsParams({
    required this.filter,
    this.limit = IncomingConstants.pageSize,
    this.offset = 0,
  });

  final IncomingFilter filter;
  final int limit;
  final int offset;

  @override
  List<Object?> get props => [filter, limit, offset];
}

/// Lists incoming requests matched to the signed-in donor.
@injectable
class ListIncomingRequests
    implements UseCase<IncomingPageResult, ListIncomingRequestsParams> {
  const ListIncomingRequests(this._repository);

  final IncomingRepository _repository;

  @override
  Future<Either<Failure, IncomingPageResult>> call(
    ListIncomingRequestsParams params,
  ) {
    if (params.limit < 1 ||
        params.limit > IncomingConstants.maxLimit ||
        params.offset < 0) {
      return Future.value(
        const Left<Failure, IncomingPageResult>(
          ValidationFailure('Invalid pagination parameters'),
        ),
      );
    }
    return _repository.listIncomingRequests(
      filter: params.filter,
      limit: params.limit,
      offset: params.offset,
    );
  }
}
