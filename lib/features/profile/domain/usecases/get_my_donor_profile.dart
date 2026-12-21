import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/repositories/donor_profile_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Loads the signed-in user's donor profile, or `null` when none exists.
@injectable
class GetMyDonorProfile implements UseCase<DonorProfile?, NoParams> {
  const GetMyDonorProfile(this._repository);

  final DonorProfileRepository _repository;

  @override
  Future<Either<Failure, DonorProfile?>> call(NoParams params) {
    return _repository.getMyDonorProfile();
  }
}
