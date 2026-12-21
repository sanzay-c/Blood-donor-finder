import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/home/domain/repositories/home_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Reads `app_config.donation_gap_days` (repository applies the fallback).
@injectable
class GetDonationGapDays implements UseCase<int, NoParams> {
  const GetDonationGapDays(this._repository);

  final HomeRepository _repository;

  @override
  Future<Either<Failure, int>> call(NoParams params) {
    return _repository.getDonationGapDays();
  }
}
