import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:fpdart/fpdart.dart';

/// Read and update the signed-in user's core profile.
abstract interface class ProfileRepository {
  Future<Either<Failure, Profile>> getMyProfile();

  Future<Either<Failure, Profile>> saveMyProfile({
    required String fullName,
    required String phone,
  });

  Future<Either<Failure, Profile>> updateMyName({required String fullName});

  Future<Either<Failure, Profile>> updateMyPhone({required String phone});

  Future<Either<Failure, Profile>> updatePushPreferences({
    required bool pushRequests,
    required bool pushUpdates,
  });

  Future<Either<Failure, Profile>> updatePreferredLocale({
    required String locale,
  });
}
