import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/admin/domain/repositories/admin_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class SetDonorVerifiedParams extends Equatable {
  const SetDonorVerifiedParams({required this.userId, required this.verified});

  final String userId;
  final bool verified;

  @override
  List<Object?> get props => [userId, verified];
}

class SetDonorVerified implements UseCase<Unit, SetDonorVerifiedParams> {
  const SetDonorVerified(this._repository);

  final AdminRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(SetDonorVerifiedParams params) {
    return _repository.setDonorVerified(
      userId: params.userId,
      verified: params.verified,
    );
  }
}
