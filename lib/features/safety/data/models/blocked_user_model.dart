import 'package:blood_donor_finder/features/safety/domain/entities/blocked_user.dart';

class BlockedUserModel {
  const BlockedUserModel({
    required this.blockedId,
    required this.blockedAt,
    this.fullName,
  });

  factory BlockedUserModel.fromRow(Map<String, dynamic> row) {
    final blockedId = (row['blocked_id'] as String?)?.trim();
    if (blockedId == null || blockedId.isEmpty) {
      throw const FormatException('Invalid blocked user id');
    }
    final rawName = row['full_name'];
    final fullName = rawName is String && rawName.trim().isNotEmpty
        ? rawName.trim()
        : null;
    final rawDate = row['blocked_at'];
    final blockedAt = rawDate is String ? DateTime.tryParse(rawDate) : null;
    if (blockedAt == null) {
      throw const FormatException('Invalid blocked at timestamp');
    }
    return BlockedUserModel(
      blockedId: blockedId,
      fullName: fullName,
      blockedAt: blockedAt,
    );
  }

  final String blockedId;
  final String? fullName;
  final DateTime blockedAt;

  BlockedUser toEntity() => BlockedUser(
    blockedId: blockedId,
    fullName: fullName,
    blockedAt: blockedAt,
  );
}
