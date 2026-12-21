import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/district.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/geo_point.dart';
import 'package:fpdart/fpdart.dart';

/// Which platform settings screen to open after a location denial.
enum LocationSettingsTarget { app, location }

/// Platform location access contract.
abstract interface class LocationService {
  Future<Either<Failure, GeoPoint>> getCurrentLocation();

  /// Best-effort reverse geocoding to a known Nepali district.
  Future<District?> resolveDistrict(GeoPoint point);

  Future<Either<Failure, Unit>> openSettings(LocationSettingsTarget target);
}
