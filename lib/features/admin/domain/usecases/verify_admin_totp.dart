import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/admin/domain/repositories/admin_auth_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class VerifyAdminTotpParams extends Equatable {
  const VerifyAdminTotpParams({required this.factorId, required this.code});

  final String factorId;
  final String code;

  @override
  List<Object?> get props => [factorId, code];
}

class VerifyAdminTotp implements UseCase<Unit, VerifyAdminTotpParams> {
  const VerifyAdminTotp(this._repository);

  final AdminAuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(VerifyAdminTotpParams params) {
    return _repository.verifyTotp(factorId: params.factorId, code: params.code);
  }
}
