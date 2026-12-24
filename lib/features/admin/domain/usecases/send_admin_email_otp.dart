import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/admin/domain/repositories/admin_auth_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class AdminEmailParams extends Equatable {
  const AdminEmailParams({required this.email});

  final String email;

  @override
  List<Object?> get props => [email];
}

class SendAdminEmailOtp implements UseCase<Unit, AdminEmailParams> {
  const SendAdminEmailOtp(this._repository);

  final AdminAuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(AdminEmailParams params) {
    return _repository.sendEmailOtp(params.email);
  }
}
