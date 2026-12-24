import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:blood_donor_finder/features/auth/domain/repositories/profile_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

final class UpdateMyNameParams extends Equatable {
  const UpdateMyNameParams({required this.fullName});

  final String fullName;

  @override
  List<Object?> get props => [fullName];
}

@injectable
class UpdateMyName implements UseCase<Profile, UpdateMyNameParams> {
  const UpdateMyName(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, Profile>> call(UpdateMyNameParams params) {
    return _repository.updateMyName(fullName: params.fullName.trim());
  }
}
