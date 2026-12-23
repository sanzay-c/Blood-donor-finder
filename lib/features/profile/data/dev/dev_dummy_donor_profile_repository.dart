import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile_input.dart';
import 'package:blood_donor_finder/features/profile/domain/repositories/donor_profile_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Dev-only in-memory donor profile repository.
///
/// Registered only for debug builds of the `dev` flavor, where the dummy
/// auth session has no Supabase user. It never talks to Supabase.
class DevDummyDonorProfileRepository implements DonorProfileRepository {
  DevDummyDonorProfileRepository();

  DonorProfile? _profile;

  @override
  Future<Either<Failure, DonorProfile?>> getMyDonorProfile() async {
    return Right(_profile);
  }

  void recordDonation(DateTime donatedOn) {
    final profile = _profile;
    if (profile != null) {
      _profile = profile.copyWith(lastDonationDate: donatedOn);
    }
  }

  @override
  Future<Either<Failure, DonorProfile>> saveDonorProfile(
    DonorProfileInput input,
  ) async {
    final saved = DonorProfile(
      bloodGroup: input.bloodGroup,
      dateOfBirth: input.dateOfBirth,
      district: input.district,
      latitude: input.latitude,
      longitude: input.longitude,
      isAvailable: input.isAvailable,
      lastDonationDate: input.lastDonationDate,
      verified: _profile?.verified ?? false,
    );
    _profile = saved;
    return Right(saved);
  }
}
