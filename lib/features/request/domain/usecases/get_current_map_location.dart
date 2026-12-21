import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/geo_point.dart';
import 'package:blood_donor_finder/features/profile/domain/repositories/location_service.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetCurrentMapLocation implements UseCase<GeoPoint, NoParams> {
  const GetCurrentMapLocation(this._locationService);

  final LocationService _locationService;

  @override
  Future<Either<Failure, GeoPoint>> call(NoParams params) async {
    final result = await _locationService.getCurrentLocation();
    return result.fold((failure) => Left(failure), (point) {
      if (!point.latitude.isFinite ||
          !point.longitude.isFinite ||
          point.latitude < -90 ||
          point.latitude > 90 ||
          point.longitude < -180 ||
          point.longitude > 180) {
        return const Left(LocationFailure(LocationFailureReason.unavailable));
      }
      return Right(point);
    });
  }
}
