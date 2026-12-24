import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_page.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_report.dart';
import 'package:blood_donor_finder/features/admin/domain/repositories/admin_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class ListAdminReportsParams extends Equatable {
  const ListAdminReportsParams({this.status, this.limit = 20, this.offset = 0});

  final AdminReportStatus? status;
  final int limit;
  final int offset;

  @override
  List<Object?> get props => [status, limit, offset];
}

class ListAdminReports
    implements UseCase<AdminPage<AdminReport>, ListAdminReportsParams> {
  const ListAdminReports(this._repository);

  final AdminRepository _repository;

  @override
  Future<Either<Failure, AdminPage<AdminReport>>> call(
    ListAdminReportsParams params,
  ) {
    return _repository.listReports(
      status: params.status,
      limit: params.limit,
      offset: params.offset,
    );
  }
}
