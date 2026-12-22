import 'package:blood_donor_finder/features/request/domain/entities/request_detail.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/request/domain/entities/timeline_step.dart';
import 'package:injectable/injectable.dart';

/// Builds the owner-facing request progress timeline from anonymous matches.
@injectable
class BuildTimeline {
  const BuildTimeline();

  List<TimelineStep> call(RequestDetail detail) {
    final matches = detail.matches;
    final notifiedCount = matches.length;
    final acceptedMatches = matches.where((match) => match.isAccepted).toList();
    final acceptedCount = acceptedMatches.length;
    final donatedCount = matches.where((match) => match.isDonated).length;

    final createdAt = detail.createdAt;
    DateTime? earliestNotifiedAt;
    for (final match in matches) {
      if (earliestNotifiedAt == null ||
          match.notifiedAt.isBefore(earliestNotifiedAt)) {
        earliestNotifiedAt = match.notifiedAt;
      }
    }
    DateTime? firstAcceptedAt;
    for (final match in acceptedMatches) {
      final respondedAt = match.respondedAt;
      if (respondedAt != null &&
          (firstAcceptedAt == null || respondedAt.isBefore(firstAcceptedAt))) {
        firstAcceptedAt = respondedAt;
      }
    }

    final isOpen = detail.isOpen;
    var nextAssigned = false;
    TimelineStepState stateFor(bool completed) {
      if (completed) {
        return TimelineStepState.completed;
      }
      if (isOpen && !nextAssigned) {
        nextAssigned = true;
        return TimelineStepState.next;
      }
      return TimelineStepState.future;
    }

    final steps = <TimelineStep>[
      TimelineStep(
        kind: TimelineStepKind.created,
        state: TimelineStepState.completed,
        timestamp: createdAt,
      ),
      TimelineStep(
        kind: TimelineStepKind.donorsNotified,
        state: stateFor(notifiedCount > 0),
        timestamp: earliestNotifiedAt,
        count: notifiedCount,
      ),
      TimelineStep(
        kind: TimelineStepKind.firstAccepted,
        state: stateFor(acceptedCount > 0),
        timestamp: firstAcceptedAt,
        count: acceptedCount,
      ),
    ];

    if (donatedCount > 0 || (isOpen && acceptedCount > 0)) {
      steps.add(
        TimelineStep(
          kind: TimelineStepKind.donationConfirmed,
          state: stateFor(donatedCount > 0),
          count: donatedCount,
        ),
      );
    }

    switch (detail.status) {
      case RequestStatus.open:
        if (donatedCount > 0) {
          steps.add(
            TimelineStep(
              kind: TimelineStepKind.completed,
              state: stateFor(false),
            ),
          );
        }
      case RequestStatus.fulfilled:
        steps.add(
          TimelineStep(
            kind: TimelineStepKind.completed,
            state: TimelineStepState.completed,
            timestamp: detail.closedAt,
          ),
        );
      case RequestStatus.cancelled:
        steps.add(
          TimelineStep(
            kind: TimelineStepKind.cancelled,
            state: TimelineStepState.completed,
            timestamp: detail.closedAt,
          ),
        );
      case RequestStatus.expired:
        steps.add(
          TimelineStep(
            kind: TimelineStepKind.expired,
            state: TimelineStepState.completed,
            timestamp: detail.closedAt,
          ),
        );
    }

    return List.unmodifiable(steps);
  }
}
