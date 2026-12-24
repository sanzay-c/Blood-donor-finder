import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_access.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class AdminAuthRepository {
  Future<Either<Failure, AdminSessionCheck>> checkSession();

  Future<Either<Failure, Unit>> sendEmailOtp(String email);

  Future<Either<Failure, Unit>> verifyEmailOtp({
    required String email,
    required String token,
  });

  Future<Either<Failure, AdminMfaEnrollment>> enrollTotp();

  Future<Either<Failure, Unit>> verifyTotp({
    required String factorId,
    required String code,
  });

  Future<Either<Failure, Unit>> signOut();
}
