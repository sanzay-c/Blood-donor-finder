import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/admin/domain/repositories/admin_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class SetUserSuspendedParams extends Equatable {
  const SetUserSuspendedParams({
    required this.userId,
    required this.suspended,
    required this.reason,
  });

  final String userId;
  final bool suspended;
  final String reason;

  @override
  List<Object?> get props => [userId, suspended, reason];
}

class SetUserSuspended implements UseCase<Unit, SetUserSuspendedParams> {
  const SetUserSuspended(this._repository);

  final AdminRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(SetUserSuspendedParams params) {
    return _repository.setUserSuspended(
      userId: params.userId,
      suspended: params.suspended,
      reason: params.reason,
    );
  }
}
