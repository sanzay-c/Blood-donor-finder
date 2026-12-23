import 'package:equatable/equatable.dart';

class DonationSummary extends Equatable {
  const DonationSummary({required this.totalDonations, this.lastDonatedOn});

  final int totalDonations;
  final DateTime? lastDonatedOn;

  @override
  List<Object?> get props => [totalDonations, lastDonatedOn];
}
