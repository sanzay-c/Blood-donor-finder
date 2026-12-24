import 'package:blood_donor_finder/core/error/exceptions.dart'
    as app_exceptions;
import 'package:blood_donor_finder/features/admin/data/models/admin_json.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_access.dart';

class AdminStatusPayload {
  const AdminStatusPayload({
    required this.isAdmin,
    required this.mfaRequired,
    this.userId,
    this.email,
    this.fullName,
    this.role,
  });

  factory AdminStatusPayload.fromJson(Object? raw) {
    final root = readJsonMap(raw);
    if (root == null) {
      throw const FormatException('Invalid admin status response');
    }
    final data =
        readChildMap(root, const [
          'data',
          'result',
          'session',
          'status',
          'admin',
        ]) ??
        root;
    var isAdmin = readBool(data, const ['is_admin', 'isAdmin', 'admin']);
    final role = readString(data, const ['role']);
    if (isAdmin == null && role != null) {
      isAdmin = role.toLowerCase() == 'admin';
    }
    isAdmin ??= readBool(data, const ['ok']);
    final mfaRequired =
        readBool(data, const [
          'mfa_required',
          'mfaRequired',
          'requires_mfa',
          'requiresMfa',
        ]) ??
        true;
    return AdminStatusPayload(
      isAdmin: isAdmin ?? false,
      mfaRequired: mfaRequired,
      userId: readString(data, const ['user_id', 'userId', 'id']),
      email: readString(data, const ['email']),
      fullName: readString(data, const ['full_name', 'fullName', 'name']),
      role: role,
    );
  }

  final bool isAdmin;
  final bool mfaRequired;
  final String? userId;
  final String? email;
  final String? fullName;
  final String? role;

  AdminSession toSession({
    required String fallbackUserId,
    required String fallbackEmail,
  }) {
    return AdminSession(
      userId: userId ?? fallbackUserId,
      email: email ?? fallbackEmail,
      fullName: fullName?.trim() ?? '',
      role: role ?? 'admin',
    );
  }
}

app_exceptions.AppException mapAdminStatusException(Object error) {
  return app_exceptions.ServerException(
    code: 'server_error',
    message: error.toString(),
  );
}
