import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:fpdart/fpdart.dart';

/// Read and update the signed-in user's core profile.
abstract interface class ProfileRepository {
  Future<Either<Failure, Profile>> getMyProfile();

  /// Saves [fullName] and the stored `+9779XXXXXXXXX` [phone] for the user.
  Future<Either<Failure, Profile>> saveMyProfile({
    required String fullName,
    required String phone,
  });
}
