import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/domain/entities/match_summary.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:equatable/equatable.dart';

/// One blood request matched to the signed-in donor.
class IncomingRequest extends Equatable {
  const IncomingRequest({
    required this.matchId,
    required this.matchStatus,
    required this.notifiedAt,
    required this.respondedAt,
    required this.requestId,
    required this.patientBloodGroup,
    required this.units,
    required this.hospitalName,
    required this.latitude,
    required this.longitude,
    required this.neededBy,
    required this.urgency,
    required this.note,
    required this.requestStatus,
    required this.expiresAt,
    required this.distanceKm,
  });

  final String matchId;
  final MatchStatus matchStatus;
  final DateTime notifiedAt;
  final DateTime? respondedAt;
  final String requestId;
  final BloodGroup patientBloodGroup;
  final int units;
  final String hospitalName;
  final double latitude;
  final double longitude;
  final DateTime neededBy;
  final RequestUrgency urgency;
  final String? note;
  final RequestStatus requestStatus;
  final DateTime expiresAt;
  final double distanceKm;

  bool get isPending =>
      matchStatus == MatchStatus.notified &&
      requestStatus == RequestStatus.open;

  bool get canRespond => isPending;

  bool get canShowContact =>
      (matchStatus == MatchStatus.accepted &&
          requestStatus == RequestStatus.open) ||
      matchStatus == MatchStatus.donated;

  bool get canWithdraw =>
      matchStatus == MatchStatus.accepted &&
      requestStatus == RequestStatus.open;

  bool get isRequestClosed => requestStatus.isTerminal;

  Duration remainingUntilExpiry(DateTime now) {
    final diff = expiresAt.difference(now);
    return diff.isNegative ? Duration.zero : diff;
  }

  IncomingRequest copyWith({
    MatchStatus? matchStatus,
    Object? respondedAt = _unset,
    RequestStatus? requestStatus,
  }) {
    return IncomingRequest(
      matchId: matchId,
      matchStatus: matchStatus ?? this.matchStatus,
      notifiedAt: notifiedAt,
      respondedAt: identical(respondedAt, _unset)
          ? this.respondedAt
          : respondedAt as DateTime?,
      requestId: requestId,
      patientBloodGroup: patientBloodGroup,
      units: units,
      hospitalName: hospitalName,
      latitude: latitude,
      longitude: longitude,
      neededBy: neededBy,
      urgency: urgency,
      note: note,
      requestStatus: requestStatus ?? this.requestStatus,
      expiresAt: expiresAt,
      distanceKm: distanceKm,
    );
  }

  @override
  List<Object?> get props => [
    matchId,
    matchStatus,
    notifiedAt,
    respondedAt,
    requestId,
    patientBloodGroup,
    units,
    hospitalName,
    latitude,
    longitude,
    neededBy,
    urgency,
    note,
    requestStatus,
    expiresAt,
    distanceKm,
  ];

  @override
  String toString() => 'IncomingRequest(redacted)';
}

const Object _unset = Object();
