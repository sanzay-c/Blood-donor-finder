import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/domain/entities/match_summary.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:equatable/equatable.dart';

/// Full owner-only request details plus anonymous match rows.
class RequestDetail extends Equatable {
  const RequestDetail({
    required this.id,
    required this.requesterId,
    required this.patientBloodGroup,
    required this.units,
    required this.hospitalName,
    required this.latitude,
    required this.longitude,
    required this.urgency,
    required this.neededBy,
    required this.note,
    required this.status,
    required this.searchRadiusKm,
    required this.createdAt,
    required this.closedAt,
    required this.expiresAt,
    required this.matches,
  });

  final String id;
  final String requesterId;
  final BloodGroup patientBloodGroup;
  final int units;
  final String hospitalName;
  final double latitude;
  final double longitude;
  final RequestUrgency urgency;
  final DateTime neededBy;
  final String? note;
  final RequestStatus status;
  final int searchRadiusKm;
  final DateTime createdAt;
  final DateTime? closedAt;
  final DateTime expiresAt;
  final List<MatchSummary> matches;

  bool get isOpen => status == RequestStatus.open;

  bool get isTerminal => status.isTerminal;

  int get notifiedCount => matches.length;

  int get acceptedCount => matches.where((match) => match.isAccepted).length;

  int get donatedCount => matches.where((match) => match.isDonated).length;

  int get acceptedForUnits => acceptedCount;

  List<MatchSummary> get acceptedDonors {
    final donors = matches.where((match) => match.isAccepted).toList();
    donors.sort((a, b) {
      final aTime = a.respondedAt ?? a.notifiedAt;
      final bTime = b.respondedAt ?? b.notifiedAt;
      return aTime.compareTo(bTime);
    });
    return List.unmodifiable(donors);
  }

  /// Reuses the F05 form prefill without time, hospital pin or note.
  NewRequestDraft toSimilarDraft() {
    return NewRequestDraft(
      patientBloodGroup: patientBloodGroup,
      units: units,
      hospitalName: hospitalName,
      urgency: urgency,
    );
  }

  RequestDetail copyWith({
    RequestStatus? status,
    DateTime? closedAt,
    List<MatchSummary>? matches,
  }) {
    return RequestDetail(
      id: id,
      requesterId: requesterId,
      patientBloodGroup: patientBloodGroup,
      units: units,
      hospitalName: hospitalName,
      latitude: latitude,
      longitude: longitude,
      urgency: urgency,
      neededBy: neededBy,
      note: note,
      status: status ?? this.status,
      searchRadiusKm: searchRadiusKm,
      createdAt: createdAt,
      closedAt: closedAt ?? this.closedAt,
      expiresAt: expiresAt,
      matches: matches ?? this.matches,
    );
  }

  @override
  List<Object?> get props => [
    id,
    requesterId,
    patientBloodGroup,
    units,
    hospitalName,
    latitude,
    longitude,
    urgency,
    neededBy,
    note,
    status,
    searchRadiusKm,
    createdAt,
    closedAt,
    expiresAt,
    matches,
  ];
}
