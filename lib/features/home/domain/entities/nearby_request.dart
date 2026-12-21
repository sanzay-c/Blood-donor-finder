import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:equatable/equatable.dart';

/// Urgency values stored on `blood_requests.urgency`.
enum RequestUrgency {
  normal,
  urgent,
  critical;

  static RequestUrgency? tryParse(String? value) {
    final normalized = value?.trim().toLowerCase();
    for (final urgency in values) {
      if (urgency.name == normalized) {
        return urgency;
      }
    }
    return null;
  }
}

/// A nearby open request returned by the `nearby_requests` RPC.
class NearbyRequest extends Equatable {
  const NearbyRequest({
    required this.id,
    required this.patientBloodGroup,
    required this.hospitalName,
    required this.urgency,
    required this.neededBy,
    required this.distanceKm,
  });

  final String id;
  final BloodGroup patientBloodGroup;
  final String hospitalName;
  final RequestUrgency urgency;
  final DateTime neededBy;
  final double distanceKm;

  bool get isUrgentOrCritical =>
      urgency == RequestUrgency.urgent || urgency == RequestUrgency.critical;

  @override
  List<Object?> get props => [
    id,
    patientBloodGroup,
    hospitalName,
    urgency,
    neededBy,
    distanceKm,
  ];
}
