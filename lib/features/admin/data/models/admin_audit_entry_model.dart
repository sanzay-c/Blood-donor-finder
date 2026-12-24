import 'package:blood_donor_finder/features/admin/data/models/admin_json.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_audit_entry.dart';

class AdminAuditEntryModel {
  const AdminAuditEntryModel({
    required this.id,
    required this.action,
    this.adminId,
    this.adminName,
    this.targetType,
    this.targetId,
    this.details,
    this.createdAt,
  });

  factory AdminAuditEntryModel.fromJson(Object? raw) {
    final root = readJsonMap(raw);
    if (root == null) {
      throw const FormatException('Invalid audit row');
    }
    final entry = readChildMap(root, const ['audit', 'entry', 'log']) ?? root;
    final actor =
        readChildMap(entry, const ['admin', 'actor', 'admin_profile']) ??
        readChildMap(root, const ['admin', 'actor', 'admin_profile']);

    final id =
        readString(entry, const ['id', 'audit_id', 'log_id']) ??
        readString(root, const ['id', 'audit_id', 'log_id']);
    if (id == null) {
      throw const FormatException('Invalid audit id');
    }
    final action =
        readString(entry, const ['action', 'event', 'event_type']) ??
        readString(root, const ['action', 'event', 'event_type']);
    if (action == null) {
      throw const FormatException('Invalid audit action');
    }

    return AdminAuditEntryModel(
      id: id,
      adminId:
          readString(entry, const ['admin_id', 'actor_id']) ??
          readString(root, const ['admin_id', 'actor_id']) ??
          (actor == null ? null : readString(actor, const ['id', 'user_id'])),
      adminName:
          (actor == null
              ? null
              : readString(actor, const [
                  'full_name',
                  'fullName',
                  'name',
                  'email',
                ])) ??
          readString(entry, const [
            'admin_name',
            'admin_email',
            'actor_name',
            'actor_email',
          ]) ??
          readString(root, const [
            'admin_name',
            'admin_email',
            'actor_name',
            'actor_email',
          ]),
      action: action,
      targetType:
          readString(entry, const ['target_type', 'entity_type']) ??
          readString(root, const ['target_type', 'entity_type']),
      targetId:
          readString(entry, const ['target_id', 'entity_id']) ??
          readString(root, const ['target_id', 'entity_id']),
      details:
          readString(entry, const ['details', 'note', 'metadata']) ??
          readString(root, const ['details', 'note', 'metadata']),
      createdAt:
          readDate(entry, const ['created_at', 'createdAt']) ??
          readDate(root, const ['created_at', 'createdAt']),
    );
  }

  final String id;
  final String? adminId;
  final String? adminName;
  final String action;
  final String? targetType;
  final String? targetId;
  final String? details;
  final DateTime? createdAt;

  AdminAuditEntry toEntity() {
    return AdminAuditEntry(
      id: id,
      adminId: adminId,
      adminName: adminName,
      action: action,
      targetType: targetType,
      targetId: targetId,
      details: details,
      createdAt: createdAt,
    );
  }
}
