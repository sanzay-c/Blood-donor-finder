import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_donor.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_page.dart';
import 'package:blood_donor_finder/features/admin/domain/repositories/admin_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class ListAdminDonorsParams extends Equatable {
  const ListAdminDonorsParams({
    this.filter = AdminDonorFilter.all,
    this.search = '',
    this.limit = 20,
    this.offset = 0,
  });

  final String search;
  final AdminDonorFilter filter;
  final int limit;
  final int offset;

  @override
  List<Object?> get props => [filter, search, limit, offset];
}

class ListAdminDonors
    implements UseCase<AdminPage<AdminDonorSummary>, ListAdminDonorsParams> {
  const ListAdminDonors(this._repository);

  final AdminRepository _repository;

  @override
  Future<Either<Failure, AdminPage<AdminDonorSummary>>> call(
    ListAdminDonorsParams params,
  ) {
    return _repository.listDonors(
      filter: params.filter,
      search: params.search,
      limit: params.limit,
      offset: params.offset,
    );
  }
}
