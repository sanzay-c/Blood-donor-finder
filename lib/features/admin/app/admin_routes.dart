abstract final class AdminRoutes {
  static const String loginPath = '/admin/login';
  static const String dashboardPath = '/admin';
  static const String donorsPath = '/admin/donors';
  static const String userDetailPath = '/admin/users/:id';
  static const String reportsPath = '/admin/reports';
  static const String reportDetailPath = '/admin/reports/:id';
  static const String auditPath = '/admin/audit';

  static String userDetailLocation(String id) =>
      '/admin/users/${Uri.encodeComponent(id)}';

  static String reportDetailLocation(String id) =>
      '/admin/reports/${Uri.encodeComponent(id)}';
}
