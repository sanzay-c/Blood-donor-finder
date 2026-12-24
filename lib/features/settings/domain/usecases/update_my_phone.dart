import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:blood_donor_finder/features/auth/domain/repositories/profile_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

final class UpdateMyPhoneParams extends Equatable {
  const UpdateMyPhoneParams({required this.phone});

  final String phone;

  @override
  List<Object?> get props => [phone];
}

@injectable
class UpdateMyPhone implements UseCase<Profile, UpdateMyPhoneParams> {
  const UpdateMyPhone(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, Profile>> call(UpdateMyPhoneParams params) {
    return _repository.updateMyPhone(phone: params.phone);
  }
}
