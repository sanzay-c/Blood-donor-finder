import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/home/domain/entities/nearby_request.dart';
import 'package:blood_donor_finder/features/home/domain/entities/my_open_request.dart';
import 'package:fpdart/fpdart.dart';

/// Home data contract: nearby requests, own requests, config and display name.
abstract interface class HomeRepository {
  Future<Either<Failure, List<NearbyRequest>>> getNearbyRequests({
    required double latitude,
    required double longitude,
    required int radiusKm,
  });

  Future<Either<Failure, List<MyOpenRequest>>> getMyOpenRequests();

  Future<Either<Failure, int>> getDonationGapDays();

  Future<Either<Failure, String>> getMyDisplayName();
}
