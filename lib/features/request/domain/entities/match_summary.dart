import 'package:equatable/equatable.dart';

/// Anonymous status of one matched donor. No donor identity is exposed.
enum MatchStatus {
  notified('notified'),
  accepted('accepted'),
  declined('declined'),
  donated('donated');

  const MatchStatus(this.value);

  final String value;

  bool get isAccepted => this == accepted || this == donated;

  static MatchStatus? tryParse(String? value) {
    final normalized = value?.trim().toLowerCase();
    for (final status in values) {
      if (status.value == normalized) {
        return status;
      }
    }
    return null;
  }
}

/// Anonymous match data used for counts, timeline and accepted donor cards.
class MatchSummary extends Equatable {
  const MatchSummary({
    required this.id,
    required this.status,
    required this.notifiedAt,
    required this.respondedAt,
  });

  final String id;
  final MatchStatus status;
  final DateTime notifiedAt;
  final DateTime? respondedAt;

  bool get isAccepted => status.isAccepted;

  bool get isDonated => status == MatchStatus.donated;

  @override
  List<Object?> get props => [id, status, notifiedAt, respondedAt];
}
