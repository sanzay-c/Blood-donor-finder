import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/domain/constants/request_constants.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';

class CreateRequestRpcParams {
  const CreateRequestRpcParams({
    required this.bloodGroup,
    required this.units,
    required this.hospital,
    required this.latitude,
    required this.longitude,
    required this.neededBy,
    required this.urgency,
    this.note,
  });

  factory CreateRequestRpcParams.fromDraft(NewRequestDraft draft) {
    final bloodGroup = draft.patientBloodGroup;
    final latitude = draft.latitude;
    final longitude = draft.longitude;
    final neededBy = draft.neededBy;
    if (bloodGroup == null ||
        latitude == null ||
        longitude == null ||
        neededBy == null) {
      throw const FormatException('The request draft is incomplete');
    }
    if (!latitude.isFinite || !longitude.isFinite) {
      throw const FormatException('The request coordinate is invalid');
    }
    final note = draft.note.trim();
    return CreateRequestRpcParams(
      bloodGroup: bloodGroup,
      units: draft.units,
      hospital: draft.hospitalName.trim(),
      latitude: latitude,
      longitude: longitude,
      neededBy: neededBy,
      urgency: draft.urgency,
      note: note.isEmpty ? null : note,
    );
  }

  final BloodGroup bloodGroup;
  final int units;
  final String hospital;
  final double latitude;
  final double longitude;
  final DateTime neededBy;
  final RequestUrgency urgency;
  final String? note;

  Map<String, dynamic> toMap() {
    return {
      'p_blood_group': bloodGroup.value,
      'p_units': units,
      'p_hospital': hospital,
      'p_lat': _coordinate(latitude),
      'p_lng': _coordinate(longitude),
      'p_needed_by': neededBy.toUtc().toIso8601String(),
      'p_urgency': urgency.value,
      'p_note': note,
    };
  }

  double _coordinate(double value) {
    if (!value.isFinite) {
      throw const FormatException('The request coordinate is invalid');
    }
    return double.parse(
      value.toStringAsFixed(RequestConstants.coordinateDecimals),
    );
  }
}
