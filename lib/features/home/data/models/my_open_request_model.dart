import 'package:blood_donor_finder/features/home/domain/entities/my_open_request.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';

/// Parses the signed-in user's own `blood_requests` rows.
class MyOpenRequestModel {
  const MyOpenRequestModel({
    required this.id,
    required this.patientBloodGroup,
    required this.units,
    required this.hospitalName,
    required this.neededBy,
  });

  factory MyOpenRequestModel.fromJson(Map<String, dynamic> json) {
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
    final units = _parseInt(json['units']);
    if (units == null || units < 1) {
      throw const FormatException('Invalid units');
    }
    final hospital = (json['hospital_name'] as String?)?.trim();
    if (hospital == null || hospital.isEmpty) {
      throw const FormatException('Missing hospital name');
    }
    final neededBy = _parseDateTime(json['needed_by']);
    if (neededBy == null) {
      throw const FormatException('Invalid needed-by time');
    }
    return MyOpenRequestModel(
      id: id,
      patientBloodGroup: bloodGroup,
      units: units,
      hospitalName: hospital,
      neededBy: neededBy,
    );
  }

  final String id;
  final BloodGroup patientBloodGroup;
  final int units;
  final String hospitalName;
  final DateTime neededBy;

  MyOpenRequest toEntity() {
    return MyOpenRequest(
      id: id,
      patientBloodGroup: patientBloodGroup,
      units: units,
      hospitalName: hospitalName,
      neededBy: neededBy.toLocal(),
    );
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value is! String || value.trim().isEmpty) {
      return null;
    }
    return DateTime.tryParse(value.trim());
  }

  static int? _parseInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value.trim());
    }
    return null;
  }
}
