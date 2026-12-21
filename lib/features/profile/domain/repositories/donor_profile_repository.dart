import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile_input.dart';
import 'package:fpdart/fpdart.dart';

/// Reads and saves the signed-in user's donor profile through Supabase RPCs.
abstract interface class DonorProfileRepository {
  /// Returns `null` when the user has not registered as a donor yet.
  Future<Either<Failure, DonorProfile?>> getMyDonorProfile();

  Future<Either<Failure, DonorProfile>> saveDonorProfile(
    DonorProfileInput input,
  );
}
