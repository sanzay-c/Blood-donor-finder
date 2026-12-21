import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/validators/donor_validators.dart';

/// Parses rows returned by `get_my_donor_profile` into domain entities.
class DonorProfileModel {
  const DonorProfileModel({
    required this.bloodGroup,
    required this.dateOfBirth,
    required this.district,
    this.latitude,
    this.longitude,
    this.isAvailable = true,
    this.lastDonationDate,
    this.verified = false,
  });

  factory DonorProfileModel.fromJson(Map<String, dynamic> json) {
    final bloodGroup = BloodGroup.tryParse(json['blood_group'] as String?);
    if (bloodGroup == null) {
      throw const FormatException('Unknown blood group');
    }
    final dateOfBirth = _parseDate(json['date_of_birth']);
    if (dateOfBirth == null) {
      throw const FormatException('Invalid date of birth');
    }
    final district = (json['district'] as String?)?.trim();
    if (district == null || district.isEmpty) {
      throw const FormatException('Missing district');
    }

    return DonorProfileModel(
      bloodGroup: bloodGroup,
      dateOfBirth: dateOfBirth,
      district: district,
      latitude: _parseCoordinate(json['lat']),
      longitude: _parseCoordinate(json['lng']),
      isAvailable: _parseBool(json['is_available'], fallback: true),
      lastDonationDate: _parseDate(json['last_donation_date']),
      verified: _parseBool(json['verified'], fallback: false),
    );
  }

  /// Accepts the RPC's single row, row list, or `null`.
  static DonorProfileModel? fromRpcResult(dynamic raw) {
    if (raw == null) {
      return null;
    }
    if (raw is List) {
      if (raw.isEmpty) {
        return null;
      }
      final first = raw.first;
      if (first is! Map) {
        throw const FormatException('Unexpected donor profile row');
      }
      return DonorProfileModel.fromJson(Map<String, dynamic>.from(first));
    }
    if (raw is Map) {
      return DonorProfileModel.fromJson(Map<String, dynamic>.from(raw));
    }
    throw const FormatException('Unexpected donor profile response');
  }

  final BloodGroup bloodGroup;
  final DateTime dateOfBirth;
  final String district;
  final double? latitude;
  final double? longitude;
  final bool isAvailable;
  final DateTime? lastDonationDate;
  final bool verified;

  DonorProfile toEntity() {
    return DonorProfile(
      bloodGroup: bloodGroup,
      dateOfBirth: dateOfBirth,
      district: district,
      latitude: latitude,
      longitude: longitude,
      isAvailable: isAvailable,
      lastDonationDate: lastDonationDate,
      verified: verified,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is! String || value.trim().isEmpty) {
      return null;
    }
    final parsed = DateTime.tryParse(value.trim());
    return parsed == null ? null : DonorValidators.dateOnly(parsed);
  }

  static double? _parseCoordinate(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value.trim());
    }
    return null;
  }

  static bool _parseBool(dynamic value, {required bool fallback}) {
    if (value is bool) {
      return value;
    }
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (normalized == 'true') {
        return true;
      }
      if (normalized == 'false') {
        return false;
      }
    }
    return fallback;
  }
}
