import 'package:equatable/equatable.dart';

/// Donation eligibility derived from the last donation date and config gap.
class Eligibility extends Equatable {
  const Eligibility({
    required this.canDonateNow,
    required this.daysRemaining,
    this.nextEligibleDate,
  });

  final bool canDonateNow;
  final int daysRemaining;
  final DateTime? nextEligibleDate;

  @override
  List<Object?> get props => [canDonateNow, daysRemaining, nextEligibleDate];
}
