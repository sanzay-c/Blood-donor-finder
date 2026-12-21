import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/district.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/geo_point.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/location_result.dart';
import 'package:blood_donor_finder/features/profile/domain/repositories/location_service.dart';
import 'package:blood_donor_finder/features/profile/domain/validators/donor_validators.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Reads the current device position, rounds it to two decimals, and tries to
/// resolve the matching Nepali district.
@injectable
class GetCurrentLocation implements UseCase<LocationResult, NoParams> {
  const GetCurrentLocation(this._locationService);

  final LocationService _locationService;

  @override
  Future<Either<Failure, LocationResult>> call(NoParams params) async {
    final result = await _locationService.getCurrentLocation();
    if (result.isLeft()) {
      final failure = result.fold<Failure?>((value) => value, (_) => null);
      return Left<Failure, LocationResult>(failure!);
    }
    final point = result.fold<GeoPoint?>((_) => null, (value) => value)!;
    if (!DonorValidators.isValidCoordinate(point.latitude, point.longitude)) {
      return const Left<Failure, LocationResult>(
        LocationFailure(LocationFailureReason.unavailable),
      );
    }

    District? district;
    try {
      district = await _locationService.resolveDistrict(point);
    } catch (_) {
      district = null;
    }
    return Right<Failure, LocationResult>(
      LocationResult(
        point: DonorValidators.roundGeoPoint(point),
        district: district,
      ),
    );
  }
}
