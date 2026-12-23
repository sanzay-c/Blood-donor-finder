import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/history/domain/entities/donation_summary.dart';
import 'package:blood_donor_finder/features/history/domain/repositories/history_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetDonationSummary implements UseCase<DonationSummary, NoParams> {
  const GetDonationSummary(this._repository);

  final HistoryRepository _repository;

  @override
  Future<Either<Failure, DonationSummary>> call(NoParams params) {
    return _repository.getDonationSummary();
  }
}
