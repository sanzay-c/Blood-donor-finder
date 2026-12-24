import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_audit_entry.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_page.dart';
import 'package:blood_donor_finder/features/admin/domain/repositories/admin_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class ListAdminAuditParams extends Equatable {
  const ListAdminAuditParams({this.limit = 20, this.offset = 0});

  final int limit;
  final int offset;

  @override
  List<Object?> get props => [limit, offset];
}

class ListAdminAudit
    implements UseCase<AdminPage<AdminAuditEntry>, ListAdminAuditParams> {
  const ListAdminAudit(this._repository);

  final AdminRepository _repository;

  @override
  Future<Either<Failure, AdminPage<AdminAuditEntry>>> call(
    ListAdminAuditParams params,
  ) {
    return _repository.listAudit(limit: params.limit, offset: params.offset);
  }
}
