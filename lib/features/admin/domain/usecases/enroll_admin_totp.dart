import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_access.dart';
import 'package:blood_donor_finder/features/admin/domain/repositories/admin_auth_repository.dart';
import 'package:fpdart/fpdart.dart';

class EnrollAdminTotp implements UseCase<AdminMfaEnrollment, NoParams> {
  const EnrollAdminTotp(this._repository);

  final AdminAuthRepository _repository;

  @override
  Future<Either<Failure, AdminMfaEnrollment>> call(NoParams params) {
    return _repository.enrollTotp();
  }
}
