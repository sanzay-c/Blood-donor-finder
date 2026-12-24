import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_donor.dart';
import 'package:blood_donor_finder/features/admin/domain/repositories/admin_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class AdminUserIdParams extends Equatable {
  const AdminUserIdParams({required this.userId});

  final String userId;

  @override
  List<Object?> get props => [userId];
}

class GetAdminUser implements UseCase<AdminUserDetail, AdminUserIdParams> {
  const GetAdminUser(this._repository);

  final AdminRepository _repository;

  @override
  Future<Either<Failure, AdminUserDetail>> call(AdminUserIdParams params) {
    return _repository.getUser(params.userId);
  }
}
