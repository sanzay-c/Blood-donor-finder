import 'package:blood_donor_finder/features/matching/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:equatable/equatable.dart';

/// Live server-side matching progress for one request, without donor identity.
class SearchProgress extends Equatable {
  const SearchProgress({
    required this.requestId,
    required this.status,
    required this.patientBloodGroup,
    required this.units,
    required this.hospitalName,
    required this.urgency,
    required this.neededBy,
    required this.radiusKm,
    required this.notifiedCount,
    required this.acceptedCount,
    required this.declinedCount,
    required this.donatedCount,
    required this.lastBatchAt,
    required this.nextBatchAt,
    required this.expiresAt,
  });

  final String requestId;
  final RequestStatus status;
  final BloodGroup patientBloodGroup;
  final int units;
  final String hospitalName;
  final RequestUrgency urgency;
  final DateTime neededBy;
  final int radiusKm;
  final int notifiedCount;
  final int acceptedCount;
  final int declinedCount;
  final int donatedCount;
  final DateTime lastBatchAt;
  final DateTime nextBatchAt;
  final DateTime expiresAt;

  bool get isOpen => status == RequestStatus.open;

  bool get isTerminal => status.isTerminal;

  int get acceptedForUnits => acceptedCount + donatedCount;

  bool get hasEnoughAccepted => acceptedForUnits >= units;

  bool get noDonorsNotified => notifiedCount == 0;

  bool get hasAcceptedDonors => acceptedForUnits > 0;

  bool isNextBatchSoon(DateTime now) => !now.isBefore(nextBatchAt);

  Duration remainingUntilExpiry(DateTime now) {
    final remaining = expiresAt.difference(now);
    return remaining.isNegative ? Duration.zero : remaining;
  }

  /// Copies only the safe request fields needed by the F05 form. The time and
  /// hospital pin are intentionally omitted so both must be entered again.
  NewRequestDraft toSimilarDraft() {
    return NewRequestDraft(
      patientBloodGroup: patientBloodGroup,
      units: units,
      hospitalName: hospitalName,
      urgency: urgency,
    );
  }

  SearchProgress copyWith({RequestStatus? status}) {
    return SearchProgress(
      requestId: requestId,
      status: status ?? this.status,
      patientBloodGroup: patientBloodGroup,
      units: units,
      hospitalName: hospitalName,
      urgency: urgency,
      neededBy: neededBy,
      radiusKm: radiusKm,
      notifiedCount: notifiedCount,
      acceptedCount: acceptedCount,
      declinedCount: declinedCount,
      donatedCount: donatedCount,
      lastBatchAt: lastBatchAt,
      nextBatchAt: nextBatchAt,
      expiresAt: expiresAt,
    );
  }

  @override
  List<Object?> get props => [
    requestId,
    status,
    patientBloodGroup,
    units,
    hospitalName,
    urgency,
    neededBy,
    radiusKm,
    notifiedCount,
    acceptedCount,
    declinedCount,
    donatedCount,
    lastBatchAt,
    nextBatchAt,
    expiresAt,
  ];
}
