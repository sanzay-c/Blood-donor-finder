import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/history/domain/entities/donation_page_result.dart';
import 'package:blood_donor_finder/features/history/domain/entities/donation_summary.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class HistoryRepository {
  Future<Either<Failure, DonationSummary>> getDonationSummary();

  Future<Either<Failure, DonationPageResult>> listMyDonations({
    required int limit,
    required int offset,
  });

  Future<Either<Failure, Unit>> markDonated(String matchId);
}
