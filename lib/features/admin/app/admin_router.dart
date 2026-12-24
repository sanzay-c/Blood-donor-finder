import 'dart:async';

import 'package:blood_donor_finder/features/admin/app/admin_routes.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_donor.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_report.dart';
import 'package:blood_donor_finder/features/admin/presentation/bloc/admin_auth_cubit.dart';
import 'package:blood_donor_finder/features/admin/presentation/pages/admin_audit_page.dart';
import 'package:blood_donor_finder/features/admin/presentation/pages/admin_dashboard_page.dart';
import 'package:blood_donor_finder/features/admin/presentation/pages/admin_donors_page.dart';
import 'package:blood_donor_finder/features/admin/presentation/pages/admin_login_page.dart';
import 'package:blood_donor_finder/features/admin/presentation/pages/admin_report_detail_page.dart';
import 'package:blood_donor_finder/features/admin/presentation/pages/admin_reports_page.dart';
import 'package:blood_donor_finder/features/admin/presentation/pages/admin_user_detail_page.dart';
import 'package:blood_donor_finder/features/admin/presentation/widgets/admin_shell.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

class AdminAuthRefreshListenable extends ChangeNotifier {
  AdminAuthRefreshListenable(Stream<AdminAuthState> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  StreamSubscription<AdminAuthState>? _subscription;

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

GoRouter createAdminRouter({
  required AdminAuthCubit authCubit,
  required Listenable refreshListenable,
}) {
  return GoRouter(
    initialLocation: AdminRoutes.loginPath,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final auth = authCubit.state;
      final isAuthenticated = auth.isAuthenticated;
      final isLogin = state.uri.path == AdminRoutes.loginPath;
      if (auth.status == AdminAuthStatus.checking) {
        return isLogin ? null : AdminRoutes.loginPath;
      }
      if (!isAuthenticated) {
        return isLogin ? null : AdminRoutes.loginPath;
      }
      if (isLogin) {
        return AdminRoutes.dashboardPath;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AdminRoutes.loginPath,
        builder: (context, state) => const AdminLoginPage(),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            AdminShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: AdminRoutes.dashboardPath,
            builder: (context, state) => const AdminDashboardPage(),
          ),
          GoRoute(
            path: AdminRoutes.donorsPath,
            builder: (context, state) {
              final filter = switch (state.uri.queryParameters['filter']
                  ?.toLowerCase()) {
                'verified' => AdminDonorFilter.verified,
                'unverified' => AdminDonorFilter.unverified,
                _ => AdminDonorFilter.all,
              };
              return AdminDonorsPage(initialFilter: filter);
            },
          ),
          GoRoute(
            path: AdminRoutes.userDetailPath,
            builder: (context, state) =>
                AdminUserDetailPage(userId: state.pathParameters['id'] ?? ''),
          ),
          GoRoute(
            path: AdminRoutes.reportsPath,
            builder: (context, state) {
              final filter = switch (state.uri.queryParameters['status']
                  ?.toLowerCase()) {
                'open' => AdminReportStatus.open,
                'reviewed' => AdminReportStatus.reviewed,
                'dismissed' => AdminReportStatus.dismissed,
                _ => null,
              };
              return AdminReportsPage(initialFilter: filter);
            },
          ),
          GoRoute(
            path: AdminRoutes.reportDetailPath,
            builder: (context, state) => AdminReportDetailPage(
              reportId: state.pathParameters['id'] ?? '',
            ),
          ),
          GoRoute(
            path: AdminRoutes.auditPath,
            builder: (context, state) => const AdminAuditPage(),
          ),
        ],
      ),
    ],
  );
}
