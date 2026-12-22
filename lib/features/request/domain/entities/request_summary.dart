import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:equatable/equatable.dart';

/// A single row in the signed-in user's My Requests list.
class RequestSummary extends Equatable {
  const RequestSummary({
    required this.id,
    required this.patientBloodGroup,
    required this.units,
    required this.hospitalName,
    required this.urgency,
    required this.neededBy,
    required this.status,
    required this.createdAt,
    required this.closedAt,
    required this.expiresAt,
    required this.acceptedCount,
    required this.donatedCount,
  });

  final String id;
  final BloodGroup patientBloodGroup;
  final int units;
  final String hospitalName;
  final RequestUrgency urgency;
  final DateTime neededBy;
  final RequestStatus status;
  final DateTime createdAt;
  final DateTime? closedAt;
  final DateTime expiresAt;
  final int acceptedCount;
  final int donatedCount;

  bool get isOpen => status == RequestStatus.open;

  /// Donors who accepted or already donated toward the requested units.
  int get acceptedForUnits => acceptedCount + donatedCount;

  @override
  List<Object?> get props => [
    id,
    patientBloodGroup,
    units,
    hospitalName,
    urgency,
    neededBy,
    status,
    createdAt,
    closedAt,
    expiresAt,
    acceptedCount,
    donatedCount,
  ];
}
