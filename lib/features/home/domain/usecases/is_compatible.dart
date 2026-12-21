import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/home/domain/entities/blood_compatibility.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Parameters for checking red blood cell compatibility.
class IsCompatibleParams extends Equatable {
  const IsCompatibleParams({required this.donor, required this.patient});

  final BloodGroup donor;
  final BloodGroup patient;

  @override
  List<Object?> get props => [donor, patient];
}

/// Whether [IsCompatibleParams.donor] can give red cells to the patient.
@injectable
class IsCompatible implements UseCase<bool, IsCompatibleParams> {
  const IsCompatible();

  @override
  Future<Either<Failure, bool>> call(IsCompatibleParams params) async {
    return Right(BloodCompatibility.canDonate(params.donor, params.patient));
  }
}
