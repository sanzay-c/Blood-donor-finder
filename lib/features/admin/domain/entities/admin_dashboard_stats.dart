import 'package:equatable/equatable.dart';

class AdminDashboardStats extends Equatable {
  const AdminDashboardStats({
    required this.totalUsers,
    required this.totalDonors,
    required this.verifiedDonors,
    required this.unverifiedDonors,
    required this.suspendedUsers,
    required this.openRequests,
    required this.openReports,
    required this.totalDonations,
  });

  final int totalUsers;
  final int totalDonors;
  final int verifiedDonors;
  final int unverifiedDonors;
  final int suspendedUsers;
  final int openRequests;
  final int openReports;
  final int totalDonations;

  @override
  List<Object?> get props => [
    totalUsers,
    totalDonors,
    verifiedDonors,
    unverifiedDonors,
    suspendedUsers,
    openRequests,
    openReports,
    totalDonations,
  ];
}
