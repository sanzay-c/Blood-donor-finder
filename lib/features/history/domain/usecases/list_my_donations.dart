import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/history/domain/constants/history_constants.dart';
import 'package:blood_donor_finder/features/history/domain/entities/donation_page_result.dart';
import 'package:blood_donor_finder/features/history/domain/repositories/history_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

class ListMyDonationsParams extends Equatable {
  const ListMyDonationsParams({this.limit = historyPageSize, this.offset = 0});

  final int limit;
  final int offset;

  @override
  List<Object?> get props => [limit, offset];
}

@injectable
class ListMyDonations
    implements UseCase<DonationPageResult, ListMyDonationsParams> {
  const ListMyDonations(this._repository);

  final HistoryRepository _repository;

  @override
  Future<Either<Failure, DonationPageResult>> call(
    ListMyDonationsParams params,
  ) {
    if (params.limit < 1 ||
        params.limit > historyMaxLimit ||
        params.offset < 0 ||
        params.offset > historyMaxOffset) {
      return Future.value(
        const Left<Failure, DonationPageResult>(
          ValidationFailure('Invalid pagination parameters'),
        ),
      );
    }
    return _repository.listMyDonations(
      limit: params.limit,
      offset: params.offset,
    );
  }
}
