import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/district.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile_input.dart';
import 'package:blood_donor_finder/features/profile/domain/repositories/donor_profile_repository.dart';
import 'package:blood_donor_finder/features/profile/domain/validators/donor_validators.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Input for creating or updating a donor profile.
class SaveDonorProfileParams extends Equatable {
  const SaveDonorProfileParams({
    required this.bloodGroup,
    required this.dateOfBirth,
    required this.district,
    required this.latitude,
    required this.longitude,
    required this.isAvailable,
    required this.consent,
    this.lastDonationDate,
  });

  final BloodGroup bloodGroup;
  final DateTime dateOfBirth;
  final District district;
  final double latitude;
  final double longitude;
  final bool isAvailable;
  final bool consent;
  final DateTime? lastDonationDate;

  @override
  List<Object?> get props => [
    bloodGroup,
    dateOfBirth,
    district,
    latitude,
    longitude,
    isAvailable,
    consent,
    lastDonationDate,
  ];
}

/// Validates, rounds coordinates, and saves the donor profile.
@injectable
class SaveDonorProfile
    implements UseCase<DonorProfile, SaveDonorProfileParams> {
  const SaveDonorProfile(this._repository);

  final DonorProfileRepository _repository;

  @override
  Future<Either<Failure, DonorProfile>> call(
    SaveDonorProfileParams params,
  ) async {
    final dateError = DonorValidators.validateDateOfBirth(params.dateOfBirth);
    if (dateError != null) {
      return _invalid(dateError);
    }
    final districtError = DonorValidators.validateDistrict(params.district.en);
    if (districtError != null) {
      return _invalid(districtError);
    }
    if (!DonorValidators.isValidCoordinate(params.latitude, params.longitude)) {
      return _invalid(BackendErrorCode.invalidLocation);
    }
    final lastDonationError = DonorValidators.validateLastDonationDate(
      params.lastDonationDate,
    );
    if (lastDonationError != null) {
      return _invalid(lastDonationError);
    }

    final input = DonorProfileInput(
      bloodGroup: params.bloodGroup,
      dateOfBirth: DonorValidators.dateOnly(params.dateOfBirth),
      district: params.district.en,
      latitude: DonorValidators.roundCoordinate(params.latitude),
      longitude: DonorValidators.roundCoordinate(params.longitude),
      isAvailable: params.isAvailable,
      consent: params.consent,
      lastDonationDate: params.lastDonationDate == null
          ? null
          : DonorValidators.dateOnly(params.lastDonationDate!),
    );
    return _repository.saveDonorProfile(input);
  }

  Either<Failure, DonorProfile> _invalid(String code) {
    return Left<Failure, DonorProfile>(
      ValidationFailure('Invalid donor profile', code),
    );
  }
}
