import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/home/domain/entities/eligibility.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Parameters for calculating donor eligibility on a calendar date.
class CalculateEligibilityParams extends Equatable {
  const CalculateEligibilityParams({
    required this.lastDonationDate,
    required this.donationGapDays,
    this.today,
  });

  final DateTime? lastDonationDate;
  final int donationGapDays;
  final DateTime? today;

  @override
  List<Object?> get props => [lastDonationDate, donationGapDays, today];
}

/// Calculates the next eligible donation date and remaining whole days.
@injectable
class CalculateEligibility
    implements UseCase<Eligibility, CalculateEligibilityParams> {
  const CalculateEligibility();

  @override
  Future<Either<Failure, Eligibility>> call(
    CalculateEligibilityParams params,
  ) async {
    final last = params.lastDonationDate;
    if (last == null) {
      return const Right(
        Eligibility(canDonateNow: true, daysRemaining: 0),
      );
    }

    final now = params.today ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastDate = DateTime(last.year, last.month, last.day);
    final gap = params.donationGapDays < 0 ? 0 : params.donationGapDays;

    final nextRaw = lastDate.add(Duration(days: gap));
    final nextDate = DateTime(nextRaw.year, nextRaw.month, nextRaw.day);
    final daysRemaining = _utcDate(
      nextDate,
    ).difference(_utcDate(today)).inDays;

    return Right(
      Eligibility(
        canDonateNow: daysRemaining <= 0,
        daysRemaining: daysRemaining <= 0 ? 0 : daysRemaining,
        nextEligibleDate: nextDate,
      ),
    );
  }

  static DateTime _utcDate(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);
}
