import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_request.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/domain/entities/match_summary.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';

IncomingRequest incomingRequest({
  MatchStatus matchStatus = MatchStatus.notified,
  RequestStatus requestStatus = RequestStatus.open,
}) {
  return IncomingRequest(
    matchId: 'match-1',
    matchStatus: matchStatus,
    notifiedAt: DateTime(2026, 12, 22, 9),
    respondedAt: matchStatus == MatchStatus.notified
        ? null
        : DateTime(2026, 12, 22, 9, 15),
    requestId: 'request-1',
    patientBloodGroup: BloodGroup.oPositive,
    units: 2,
    hospitalName: 'Bir Hospital',
    latitude: 27.7172,
    longitude: 85.324,
    neededBy: DateTime(2026, 12, 22, 15),
    urgency: RequestUrgency.urgent,
    note: 'Ward 2',
    requestStatus: requestStatus,
    expiresAt: DateTime(2026, 12, 22, 18),
    distanceKm: 2.4,
  );
}

Map<String, dynamic> incomingRequestRow({
  String matchStatus = 'notified',
  String requestStatus = 'open',
}) {
  return {
    'match_id': 'match-1',
    'match_status': matchStatus,
    'notified_at': '2026-12-22T09:00:00Z',
    'responded_at': matchStatus == 'notified' ? null : '2026-12-22T09:15:00Z',
    'request_id': 'request-1',
    'patient_blood_group': 'O+',
    'units': 2,
    'hospital_name': 'Bir Hospital',
    'lat': 27.7172,
    'lng': 85.324,
    'location': '0101000020E6100000',
    'needed_by': '2026-12-22T15:00:00Z',
    'urgency': 'urgent',
    'note': ' Ward 2 ',
    'request_status': requestStatus,
    'expires_at': '2026-12-22T18:00:00Z',
    'distance_km': 2.4,
  };
}

MatchSummary matchSummary({required String id, required MatchStatus status}) {
  return MatchSummary(
    id: id,
    status: status,
    notifiedAt: DateTime(2026, 12, 22, 9),
    respondedAt: DateTime(2026, 12, 22, 9, 15),
  );
}
