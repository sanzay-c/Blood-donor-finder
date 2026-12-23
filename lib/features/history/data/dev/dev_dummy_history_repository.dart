import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/history/domain/entities/donation_page_result.dart';
import 'package:blood_donor_finder/features/history/domain/entities/donation_record.dart';
import 'package:blood_donor_finder/features/history/domain/entities/donation_summary.dart';
import 'package:blood_donor_finder/features/history/domain/repositories/history_repository.dart';
import 'package:blood_donor_finder/features/profile/data/dev/dev_dummy_donor_profile_repository.dart';
import 'package:blood_donor_finder/features/request/data/dev/dev_dummy_request_store.dart';
import 'package:fpdart/fpdart.dart';

/// Dev-only in-memory donation history backed by shared dummy stores.
class DevDummyHistoryRepository implements HistoryRepository {
  DevDummyHistoryRepository(this._requestStore, this._profileRepository);

  final DevDummyRequestStore _requestStore;
  final DevDummyDonorProfileRepository _profileRepository;
  final List<DonationRecord> _donations = [];
  int _nextId = 0;

  @override
  Future<Either<Failure, DonationSummary>> getDonationSummary() async {
    final last = _donations.isEmpty ? null : _donations.first.donatedOn;
    return Right(
      DonationSummary(totalDonations: _donations.length, lastDonatedOn: last),
    );
  }

  @override
  Future<Either<Failure, DonationPageResult>> listMyDonations({
    required int limit,
    required int offset,
  }) async {
    final sorted = [..._donations]
      ..sort((a, b) => b.donatedOn.compareTo(a.donatedOn));
    if (offset >= sorted.length) {
      return const Right(DonationPageResult(items: [], hasMore: false));
    }
    final end = (offset + limit).clamp(0, sorted.length);
    return Right(
      DonationPageResult(
        items: List.unmodifiable(sorted.sublist(offset, end)),
        hasMore: end < sorted.length,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> markDonated(String matchId) async {
    final completed = _requestStore.markDonated(matchId);
    if (completed == null) {
      return const Left(ServerFailure(code: BackendErrorCode.notAllowed));
    }
    final now = DateTime.now();
    final donatedOn = DateTime(now.year, now.month, now.day);
    _donations.insert(
      0,
      DonationRecord(
        id: 'dev-donation-${_nextId++}',
        donatedOn: donatedOn,
        requestId: completed.requestId,
        hospitalName: completed.hospitalName,
        patientBloodGroup: completed.bloodGroup,
      ),
    );
    _profileRepository.recordDonation(donatedOn);
    return const Right(unit);
  }
}
