import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/app_user.dart';
import 'package:fpdart/fpdart.dart';

/// Authentication operations backed by Supabase Auth.
abstract interface class AuthRepository {
  /// Sends a 6-digit email OTP, creating the account if needed.
  Future<Either<Failure, Unit>> sendEmailOtp(
    String email, {
    bool shouldCreateUser = true,
  });

  /// Verifies the email OTP and returns the signed-in user.
  Future<Either<Failure, AppUser>> verifyEmailOtp({
    required String email,
    required String token,
  });

  Future<Either<Failure, AppUser>> signInWithPassword({
    required String email,
    required String password,
  });

  Future<Either<Failure, Unit>> updatePassword(String password);

  /// Signs the current user out of this device.
  Future<Either<Failure, Unit>> signOut();

  /// Emits the current user on start and on every auth state change.
  Stream<AppUser?> watchAuthState();

  /// Reads the currently persisted user without network access.
  Future<Either<Failure, AppUser?>> currentUser();
}
