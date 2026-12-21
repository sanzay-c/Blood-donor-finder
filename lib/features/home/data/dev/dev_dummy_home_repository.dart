import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/auth/data/dev/dev_dummy_auth.dart';
import 'package:blood_donor_finder/features/home/domain/constants/home_constants.dart';
import 'package:blood_donor_finder/features/home/domain/entities/my_open_request.dart';
import 'package:blood_donor_finder/features/home/domain/entities/nearby_request.dart';
import 'package:blood_donor_finder/features/home/domain/repositories/home_repository.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/data/dev/dev_dummy_request_store.dart';
import 'package:fpdart/fpdart.dart';

/// Dev-only in-memory home data for debug builds of the `dev` flavor.
class DevDummyHomeRepository implements HomeRepository {
  DevDummyHomeRepository(this._backend, this._requestStore);

  final DevDummyBackend _backend;
  final DevDummyRequestStore _requestStore;

  @override
  Future<Either<Failure, List<NearbyRequest>>> getNearbyRequests({
    required double latitude,
    required double longitude,
    required int radiusKm,
  }) async {
    final now = DateTime.now();
    final requests = [
      NearbyRequest(
        id: 'dev-nearby-1',
        patientBloodGroup: BloodGroup.oPositive,
        hospitalName: 'Test Hospital',
        urgency: RequestUrgency.urgent,
        neededBy: now.add(const Duration(hours: 5)),
        distanceKm: 2.4,
      ),
      NearbyRequest(
        id: 'dev-nearby-2',
        patientBloodGroup: BloodGroup.aNegative,
        hospitalName: 'Patan Hospital',
        urgency: RequestUrgency.critical,
        neededBy: now.add(const Duration(hours: 2)),
        distanceKm: 3.8,
      ),
      NearbyRequest(
        id: 'dev-nearby-3',
        patientBloodGroup: BloodGroup.oNegative,
        hospitalName: 'Bir Hospital',
        urgency: RequestUrgency.normal,
        neededBy: now.add(const Duration(hours: 22)),
        distanceKm: 6.1,
      ),
    ];
    return Right(
      requests
          .where((request) => request.distanceKm <= radiusKm)
          .toList(growable: false),
    );
  }

  @override
  Future<Either<Failure, List<MyOpenRequest>>> getMyOpenRequests() async {
    return Right(_requestStore.openRequests.take(3).toList(growable: false));
  }

  @override
  Future<Either<Failure, int>> getDonationGapDays() async {
    return const Right(donationGapFallbackDays);
  }

  @override
  Future<Either<Failure, String>> getMyDisplayName() async {
    return Right(_backend.profile?.fullName?.trim() ?? '');
  }
}
