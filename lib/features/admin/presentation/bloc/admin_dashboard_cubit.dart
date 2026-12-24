import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_dashboard_stats.dart';
import 'package:blood_donor_finder/features/admin/domain/usecases/get_admin_dashboard_stats.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum AdminDashboardStatus { loading, success, failure }

class AdminDashboardState extends Equatable {
  const AdminDashboardState({
    this.status = AdminDashboardStatus.loading,
    this.stats,
    this.failure,
  });

  final AdminDashboardStatus status;
  final AdminDashboardStats? stats;
  final Failure? failure;

  @override
  List<Object?> get props => [status, stats, failure];
}

class AdminDashboardCubit extends Cubit<AdminDashboardState> {
  AdminDashboardCubit(this._getStats) : super(const AdminDashboardState());

  final GetAdminDashboardStats _getStats;

  Future<void> load() async {
    emit(const AdminDashboardState());
    final result = await _getStats(const NoParams());
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        AdminDashboardState(
          status: AdminDashboardStatus.failure,
          failure: failure,
        ),
      ),
      (stats) => emit(
        AdminDashboardState(status: AdminDashboardStatus.success, stats: stats),
      ),
    );
  }
}
