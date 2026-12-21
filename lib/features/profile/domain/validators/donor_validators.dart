import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/geo_point.dart';

/// Pure validation and privacy helpers for donor profiles.
abstract final class DonorValidators {
  static const int minimumAge = 18;

  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static bool isAtLeast18(DateTime dateOfBirth, {DateTime? today}) {
    final reference = dateOnly(today ?? DateTime.now());
    return DonorProfile.calculateAge(dateOnly(dateOfBirth), reference) >=
        minimumAge;
  }

  /// Returns `must_be_18`, `invalid_date`, or `null` when valid.
  static String? validateDateOfBirth(DateTime? dateOfBirth, {DateTime? today}) {
    if (dateOfBirth == null) {
      return BackendErrorCode.invalidDate;
    }
    final birth = dateOnly(dateOfBirth);
    final reference = dateOnly(today ?? DateTime.now());
    if (birth.isAfter(reference)) {
      return BackendErrorCode.invalidDate;
    }
    return isAtLeast18(birth, today: reference)
        ? null
        : BackendErrorCode.mustBe18;
  }

  /// Returns `invalid_date` when a donation date is in the future.
  static String? validateLastDonationDate(DateTime? date, {DateTime? today}) {
    if (date == null) {
      return null;
    }
    final reference = dateOnly(today ?? DateTime.now());
    return dateOnly(date).isAfter(reference)
        ? BackendErrorCode.invalidDate
        : null;
  }

  /// Returns `district_required` when no district is selected.
  static String? validateDistrict(String? district) {
    return (district?.trim().isEmpty ?? true)
        ? BackendErrorCode.districtRequired
        : null;
  }

  /// Returns `consent_required` when the consent checkbox is unchecked.
  static String? validateConsent(bool consent) {
    return consent ? null : BackendErrorCode.consentRequired;
  }

  static bool isValidCoordinate(double latitude, double longitude) {
    return latitude.isFinite &&
        longitude.isFinite &&
        latitude >= -90 &&
        latitude <= 90 &&
        longitude >= -180 &&
        longitude <= 180;
  }

  /// Rounds a coordinate to two decimal places (about 1 km).
  static double roundCoordinate(double value) {
    if (!value.isFinite) {
      throw ArgumentError.value(value, 'value', 'must be finite');
    }
    final rounded = double.parse(value.toStringAsFixed(2));
    return rounded == 0 ? 0.0 : rounded;
  }

  static GeoPoint roundGeoPoint(GeoPoint point) {
    return GeoPoint(
      latitude: roundCoordinate(point.latitude),
      longitude: roundCoordinate(point.longitude),
    );
  }
}
