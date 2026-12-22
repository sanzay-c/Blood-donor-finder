import 'package:equatable/equatable.dart';

/// One step in the owner-facing request status timeline.
enum TimelineStepKind {
  created,
  donorsNotified,
  firstAccepted,
  donationConfirmed,
  completed,
  cancelled,
  expired,
}

/// Whether a timeline step is done, is the next expected step, or is upcoming.
enum TimelineStepState { completed, next, future }

class TimelineStep extends Equatable {
  const TimelineStep({
    required this.kind,
    required this.state,
    this.timestamp,
    this.count,
  });

  final TimelineStepKind kind;
  final TimelineStepState state;
  final DateTime? timestamp;
  final int? count;

  bool get isCompleted => state == TimelineStepState.completed;

  bool get isNext => state == TimelineStepState.next;

  bool get isFuture => state == TimelineStepState.future;

  @override
  List<Object?> get props => [kind, state, timestamp, count];
}
