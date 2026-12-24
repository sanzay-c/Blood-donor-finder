import 'package:equatable/equatable.dart';

class NotificationPreferences extends Equatable {
  const NotificationPreferences({
    this.pushRequests = true,
    this.pushUpdates = true,
  });

  final bool pushRequests;
  final bool pushUpdates;

  NotificationPreferences copyWith({
    bool? pushRequests,
    bool? pushUpdates,
  }) {
    return NotificationPreferences(
      pushRequests: pushRequests ?? this.pushRequests,
      pushUpdates: pushUpdates ?? this.pushUpdates,
    );
  }

  @override
  List<Object?> get props => [pushRequests, pushUpdates];
}
