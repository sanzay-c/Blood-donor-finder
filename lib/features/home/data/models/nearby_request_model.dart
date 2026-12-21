import 'package:blood_donor_finder/features/home/domain/entities/nearby_request.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';

/// Parses rows returned by the `nearby_requests` RPC.
class NearbyRequestModel {
  const NearbyRequestModel({
    required this.id,
    required this.patientBloodGroup,
    required this.hospitalName,
    required this.urgency,
    required this.neededBy,
    required this.distanceKm,
  });

  factory NearbyRequestModel.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as String?)?.trim();
    if (id == null || id.isEmpty) {
      throw const FormatException('Missing request id');
    }
    final bloodGroup = BloodGroup.tryParse(
      json['patient_blood_group'] as String?,
    );
    if (bloodGroup == null) {
      throw const FormatException('Unknown patient blood group');
    }
    final hospital = (json['hospital_name'] as String?)?.trim();
    if (hospital == null || hospital.isEmpty) {
      throw const FormatException('Missing hospital name');
    }
    final urgency = RequestUrgency.tryParse(json['urgency'] as String?);
    if (urgency == null) {
      throw const FormatException('Unknown urgency');
    }
    final neededBy = _parseDateTime(json['needed_by']);
    if (neededBy == null) {
      throw const FormatException('Invalid needed-by time');
    }
    final distance = _parseDouble(json['distance_km']);
    if (distance == null || distance < 0) {
      throw const FormatException('Invalid distance');
    }
    return NearbyRequestModel(
      id: id,
      patientBloodGroup: bloodGroup,
      hospitalName: hospital,
      urgency: urgency,
      neededBy: neededBy,
      distanceKm: distance,
    );
  }

  final String id;
  final BloodGroup patientBloodGroup;
  final String hospitalName;
  final RequestUrgency urgency;
  final DateTime neededBy;
  final double distanceKm;

  NearbyRequest toEntity() {
    final local = neededBy.toLocal();
    return NearbyRequest(
      id: id,
      patientBloodGroup: patientBloodGroup,
      hospitalName: hospitalName,
      urgency: urgency,
      neededBy: local,
      distanceKm: distanceKm,
    );
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value is! String || value.trim().isEmpty) {
      return null;
    }
    return DateTime.tryParse(value.trim());
  }

  static double? _parseDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value.trim());
    }
    return null;
  }
}
