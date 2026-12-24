import 'package:blood_donor_finder/features/admin/data/models/admin_json.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_dashboard_stats.dart';

class AdminDashboardStatsModel {
  const AdminDashboardStatsModel({
    required this.totalUsers,
    required this.totalDonors,
    required this.verifiedDonors,
    required this.unverifiedDonors,
    required this.suspendedUsers,
    required this.openRequests,
    required this.openReports,
    required this.totalDonations,
  });

  factory AdminDashboardStatsModel.fromJson(Object? raw) {
    final root = readJsonMap(raw);
    if (root == null) {
      throw const FormatException('Invalid dashboard stats response');
    }
    final stats =
        readChildMap(root, const [
          'stats',
          'counts',
          'metrics',
          'data',
          'result',
        ]) ??
        root;

    int read(List<String> keys) {
      return readInt(stats, keys) ?? readInt(root, keys) ?? 0;
    }

    return AdminDashboardStatsModel(
      totalUsers: read(const ['total_users', 'users_count', 'users']),
      totalDonors: read(const ['total_donors', 'donors_count', 'donors']),
      verifiedDonors: read(const [
        'verified_donors',
        'verified_donor_count',
        'verified_count',
      ]),
      unverifiedDonors: read(const [
        'donors_unverified',
        'unverified_donors',
        'unverified_donor_count',
      ]),
      suspendedUsers: read(const [
        'suspended_users',
        'suspended_count',
        'suspended_accounts',
      ]),
      openRequests: read(const [
        'open_requests',
        'active_requests',
        'open_request_count',
      ]),
      openReports: read(const [
        'open_reports',
        'pending_reports',
        'open_report_count',
      ]),
      totalDonations: read(const [
        'total_donations',
        'donations_count',
        'donations',
      ]),
    );
  }

  final int totalUsers;
  final int totalDonors;
  final int verifiedDonors;
  final int unverifiedDonors;
  final int suspendedUsers;
  final int openRequests;
  final int openReports;
  final int totalDonations;

  AdminDashboardStats toEntity() {
    return AdminDashboardStats(
      totalUsers: totalUsers,
      totalDonors: totalDonors,
      verifiedDonors: verifiedDonors,
      unverifiedDonors: unverifiedDonors,
      suspendedUsers: suspendedUsers,
      openRequests: openRequests,
      openReports: openReports,
      totalDonations: totalDonations,
    );
  }
}
