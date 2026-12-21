import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:blood_donor_finder/features/auth/domain/repositories/profile_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Parameters for [SaveMyProfile].
class SaveMyProfileParams extends Equatable {
  const SaveMyProfileParams({required this.fullName, required this.phone});

  final String fullName;
  final String phone;

  @override
  List<Object?> get props => [fullName, phone];
}

/// Saves the signed-in user's full name and phone number.
@injectable
class SaveMyProfile implements UseCase<Profile, SaveMyProfileParams> {
  const SaveMyProfile(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, Profile>> call(SaveMyProfileParams params) {
    return _repository.saveMyProfile(
      fullName: params.fullName,
      phone: params.phone,
    );
  }
}
