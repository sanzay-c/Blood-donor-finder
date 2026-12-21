import 'dart:async';

import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/profile/domain/constants/nepal_districts.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/district.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/geo_point.dart';
import 'package:blood_donor_finder/features/profile/domain/repositories/location_service.dart';
import 'package:fpdart/fpdart.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';

/// Geolocator-backed implementation of [LocationService].
@LazySingleton(as: LocationService)
class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  static const Duration _timeLimit = Duration(seconds: 20);

  @override
  Future<Either<Failure, GeoPoint>> getCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const Left(
          LocationFailure(LocationFailureReason.servicesDisabled),
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        return const Left(
          LocationFailure(LocationFailureReason.permissionDeniedForever),
        );
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.unableToDetermine) {
        return const Left(
          LocationFailure(LocationFailureReason.permissionDenied),
        );
      }

      final position = await _getPosition();
      if (position == null) {
        return const Left(LocationFailure(LocationFailureReason.unavailable));
      }
      return Right(
        GeoPoint(latitude: position.latitude, longitude: position.longitude),
      );
    } on LocationServiceDisabledException {
      return const Left(
        LocationFailure(LocationFailureReason.servicesDisabled),
      );
    } on PermissionDeniedException {
      final permission = await _safeCheckPermission();
      return Left(
        LocationFailure(
          permission == LocationPermission.deniedForever
              ? LocationFailureReason.permissionDeniedForever
              : LocationFailureReason.permissionDenied,
        ),
      );
    } catch (_) {
      return const Left(LocationFailure(LocationFailureReason.unavailable));
    }
  }

  Future<Position?> _getPosition() async {
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: _timeLimit,
        ),
      );
    } on LocationServiceDisabledException {
      rethrow;
    } on PermissionDeniedException {
      rethrow;
    } catch (_) {
      return _lastKnownPosition();
    }
  }

  Future<Position?> _lastKnownPosition() async {
    try {
      return await Geolocator.getLastKnownPosition();
    } catch (_) {
      return null;
    }
  }

  Future<LocationPermission> _safeCheckPermission() async {
    try {
      return await Geolocator.checkPermission();
    } catch (_) {
      return LocationPermission.denied;
    }
  }

  @override
  Future<District?> resolveDistrict(GeoPoint point) async {
    try {
      if (!await geocoding.isPresent()) {
        return null;
      }
      final placemarks = await geocoding.placemarkFromCoordinates(
        point.latitude,
        point.longitude,
      );
      for (final placemark in placemarks) {
        final district = matchDistrictFromPlaceNames([
          placemark.subAdministrativeArea,
          placemark.locality,
          placemark.administrativeArea,
          placemark.subLocality,
          placemark.name,
        ]);
        if (district != null) {
          return district;
        }
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  @override
  Future<Either<Failure, Unit>> openSettings(
    LocationSettingsTarget target,
  ) async {
    try {
      final opened = switch (target) {
        LocationSettingsTarget.app => await Geolocator.openAppSettings(),
        LocationSettingsTarget.location =>
          await Geolocator.openLocationSettings(),
      };
      return opened
          ? const Right(unit)
          : const Left(LocationFailure(LocationFailureReason.unavailable));
    } catch (_) {
      return const Left(LocationFailure(LocationFailureReason.unavailable));
    }
  }
}
