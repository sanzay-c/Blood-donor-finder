import 'package:equatable/equatable.dart';

/// A user blocked by the signed-in account.
class BlockedUser extends Equatable {
  const BlockedUser({
    required this.blockedId,
    required this.blockedAt,
    this.fullName,
  });

  final String blockedId;
  final String? fullName;
  final DateTime blockedAt;

  @override
  List<Object?> get props => [blockedId, fullName, blockedAt];
}
