import 'package:equatable/equatable.dart';

class AdminAuditEntry extends Equatable {
  const AdminAuditEntry({
    required this.id,
    required this.action,
    this.adminId,
    this.adminName,
    this.targetType,
    this.targetId,
    this.details,
    this.createdAt,
  });

  final String id;
  final String? adminId;
  final String? adminName;
  final String action;
  final String? targetType;
  final String? targetId;
  final String? details;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [
    id,
    adminId,
    adminName,
    action,
    targetType,
    targetId,
    details,
    createdAt,
  ];
}
