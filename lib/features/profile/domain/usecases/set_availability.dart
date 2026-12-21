import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile_input.dart';
import 'package:blood_donor_finder/features/profile/domain/repositories/donor_profile_repository.dart';
import 'package:blood_donor_finder/features/profile/domain/validators/donor_validators.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Parameters for toggling donor availability while keeping other fields.
class SetAvailabilityParams extends Equatable {
  const SetAvailabilityParams({
    required this.profile,
    required this.isAvailable,
  });

  final DonorProfile profile;
  final bool isAvailable;

  @override
  List<Object?> get props => [profile, isAvailable];
}

/// Saves only the availability toggle using the current profile values.
@injectable
class SetAvailability implements UseCase<DonorProfile, SetAvailabilityParams> {
  const SetAvailability(this._repository);

  final DonorProfileRepository _repository;

  @override
  Future<Either<Failure, DonorProfile>> call(
    SetAvailabilityParams params,
  ) async {
    final profile = params.profile;
    final latitude = profile.latitude;
    final longitude = profile.longitude;
    if (latitude == null ||
        longitude == null ||
        !DonorValidators.isValidCoordinate(latitude, longitude)) {
      return const Left<Failure, DonorProfile>(
        ValidationFailure(
          'Invalid donor location',
          BackendErrorCode.invalidLocation,
        ),
      );
    }
    final districtError = DonorValidators.validateDistrict(profile.district);
    if (districtError != null) {
      return Left<Failure, DonorProfile>(
        ValidationFailure('Invalid donor profile', districtError),
      );
    }

    return _repository.saveDonorProfile(
      DonorProfileInput(
        bloodGroup: profile.bloodGroup,
        dateOfBirth: DonorValidators.dateOnly(profile.dateOfBirth),
        district: profile.district,
        latitude: DonorValidators.roundCoordinate(latitude),
        longitude: DonorValidators.roundCoordinate(longitude),
        isAvailable: params.isAvailable,
        consent: false,
        lastDonationDate: profile.lastDonationDate == null
            ? null
            : DonorValidators.dateOnly(profile.lastDonationDate!),
      ),
    );
  }
}
