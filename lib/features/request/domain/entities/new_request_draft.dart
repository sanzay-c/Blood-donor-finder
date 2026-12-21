import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/domain/constants/request_constants.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:equatable/equatable.dart';

const Object _unset = Object();

class NewRequestDraft extends Equatable {
  const NewRequestDraft({
    this.patientBloodGroup,
    this.units = RequestConstants.initialUnits,
    this.hospitalName = '',
    this.latitude,
    this.longitude,
    this.neededBy,
    this.urgency = RequestUrgency.normal,
    this.note = '',
  });

  final BloodGroup? patientBloodGroup;
  final int units;
  final String hospitalName;
  final double? latitude;
  final double? longitude;
  final DateTime? neededBy;
  final RequestUrgency urgency;
  final String note;

  bool get hasLocation => latitude != null && longitude != null;

  bool get isDirty =>
      patientBloodGroup != null ||
      units != RequestConstants.initialUnits ||
      hospitalName.trim().isNotEmpty ||
      hasLocation ||
      neededBy != null ||
      urgency != RequestUrgency.normal ||
      note.trim().isNotEmpty;

  bool get noteLooksSensitive =>
      RequestConstants.phoneLikePattern.hasMatch(note);

  NewRequestDraft copyWith({
    Object? patientBloodGroup = _unset,
    int? units,
    String? hospitalName,
    Object? latitude = _unset,
    Object? longitude = _unset,
    Object? neededBy = _unset,
    RequestUrgency? urgency,
    String? note,
  }) {
    return NewRequestDraft(
      patientBloodGroup: identical(patientBloodGroup, _unset)
          ? this.patientBloodGroup
          : patientBloodGroup as BloodGroup?,
      units: units ?? this.units,
      hospitalName: hospitalName ?? this.hospitalName,
      latitude: identical(latitude, _unset)
          ? this.latitude
          : latitude as double?,
      longitude: identical(longitude, _unset)
          ? this.longitude
          : longitude as double?,
      neededBy: identical(neededBy, _unset)
          ? this.neededBy
          : neededBy as DateTime?,
      urgency: urgency ?? this.urgency,
      note: note ?? this.note,
    );
  }

  @override
  List<Object?> get props => [
    patientBloodGroup,
    units,
    hospitalName,
    latitude,
    longitude,
    neededBy,
    urgency,
    note,
  ];
}
