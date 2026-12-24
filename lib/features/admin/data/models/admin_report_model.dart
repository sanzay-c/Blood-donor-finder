import 'package:blood_donor_finder/features/admin/data/models/admin_json.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_report.dart';

class AdminReportModel {
  const AdminReportModel({
    required this.id,
    required this.reason,
    required this.status,
    this.reporterId,
    this.reporterName,
    this.reporterEmail,
    this.targetId,
    this.targetName,
    this.targetEmail,
    this.targetSuspended = false,
    this.reportsAgainstTarget = 0,
    this.reporterPhone,
    this.targetPhone,
    this.requestId,
    this.requestHospitalName,
    this.requestBloodGroup,
    this.requestUrgency,
    this.requestStatus,
    this.details,
    this.note,
    this.createdAt,
  });

  factory AdminReportModel.fromJson(Object? raw) {
    final root = readJsonMap(raw);
    if (root == null) {
      throw const FormatException('Invalid report row');
    }
    final unwrapped = readChildMap(root, const ['data', 'result']) ?? root;
    final report =
        readChildMap(unwrapped, const ['report', 'item', 'data']) ?? unwrapped;
    final context = unwrapped;

    final id =
        readString(report, const ['id', 'report_id', 'reportId']) ??
        readString(context, const ['id', 'report_id', 'reportId']);
    if (id == null) {
      throw const FormatException('Invalid report id');
    }

    final reporter =
        readChildMap(report, const [
          'reporter',
          'reporter_profile',
          'reporterProfile',
        ]) ??
        readChildMap(context, const [
          'reporter',
          'reporter_profile',
          'reporterProfile',
        ]);
    final target =
        readChildMap(report, const [
          'target',
          'target_profile',
          'targetProfile',
          'reported_user',
          'reportedUser',
        ]) ??
        readChildMap(context, const [
          'target',
          'target_profile',
          'targetProfile',
          'reported_user',
          'reportedUser',
        ]);
    final request =
        readChildMap(report, const [
          'request',
          'blood_request',
          'bloodRequest',
        ]) ??
        readChildMap(context, const [
          'request',
          'blood_request',
          'bloodRequest',
        ]);

    String? text(
      List<String> keys, {
      Map<String, dynamic>? nested,
      Map<String, dynamic>? fallback,
    }) {
      return readString(report, keys) ??
          readString(context, keys) ??
          (nested == null ? null : readString(nested, keys)) ??
          (fallback == null ? null : readString(fallback, keys));
    }

    final reason = text(const ['reason', 'report_reason']) ?? 'other';
    final statusRaw = text(const ['status', 'report_status']);

    return AdminReportModel(
      id: id,
      reporterId:
          text(const ['reporter_id', 'reporterId']) ??
          (reporter == null
              ? null
              : readString(reporter, const ['id', 'user_id', 'userId'])),
      reporterName:
          (reporter == null
              ? null
              : readString(reporter, const [
                  'full_name',
                  'fullName',
                  'name',
                ])) ??
          text(const ['reporter_name', 'reporterName']),
      reporterEmail:
          (reporter == null ? null : readString(reporter, const ['email'])) ??
          text(const ['reporter_email', 'reporterEmail']),
      targetId:
          text(const ['target_id', 'targetId']) ??
          (target == null
              ? null
              : readString(target, const ['id', 'user_id', 'userId'])),
      targetName:
          (target == null
              ? null
              : readString(target, const ['full_name', 'fullName', 'name'])) ??
          text(const ['target_name', 'targetName']),
      targetEmail:
          (target == null ? null : readString(target, const ['email'])) ??
          text(const ['target_email', 'targetEmail']),
      targetSuspended:
          readBool(report, const ['target_suspended', 'targetSuspended']) ??
          false,
      reportsAgainstTarget:
          readInt(report, const [
            'reports_against_target',
            'reportsAgainstTarget',
          ]) ??
          0,
      reporterPhone:
          (reporter == null
              ? null
              : readString(reporter, const ['phone', 'phone_masked'])) ??
          text(const ['reporter_phone', 'reporterPhoneMasked']),
      targetPhone:
          (target == null
              ? null
              : readString(target, const ['phone', 'phone_masked'])) ??
          text(const ['target_phone', 'targetPhoneMasked']),
      requestId:
          text(const ['request_id', 'requestId']) ??
          (request == null
              ? null
              : readString(request, const ['id', 'request_id'])),
      requestHospitalName:
          (request == null
              ? null
              : readString(request, const ['hospital_name', 'hospitalName'])) ??
          text(const ['hospital_name', 'hospitalName']),
      requestBloodGroup:
          (request == null
              ? null
              : readString(request, const [
                  'patient_blood_group',
                  'blood_group',
                  'bloodGroup',
                ])) ??
          text(const ['patient_blood_group', 'blood_group', 'bloodGroup']),
      requestUrgency:
          (request == null ? null : readString(request, const ['urgency'])) ??
          text(const ['urgency']),
      requestStatus:
          (request == null ? null : readString(request, const ['status'])) ??
          text(const ['request_status', 'requestStatus']),
      reason: reason,
      details: text(const ['details', 'description']),
      status: AdminReportStatus.fromCode(statusRaw),
      note: text(const ['admin_note', 'adminNote', 'resolution_note']),
      createdAt:
          readDate(report, const ['created_at', 'createdAt']) ??
          readDate(context, const ['created_at', 'createdAt']),
    );
  }

  final String id;
  final String? reporterId;
  final String? reporterName;
  final String? reporterEmail;
  final String? targetId;
  final String? targetName;
  final String? targetEmail;
  final bool targetSuspended;
  final int reportsAgainstTarget;
  final String? reporterPhone;
  final String? targetPhone;
  final String? requestId;
  final String? requestHospitalName;
  final String? requestBloodGroup;
  final String? requestUrgency;
  final String? requestStatus;
  final String reason;
  final String? details;
  final AdminReportStatus status;
  final String? note;
  final DateTime? createdAt;

  AdminReport toEntity() {
    return AdminReport(
      id: id,
      reporterId: reporterId,
      reporterName: reporterName,
      reporterEmail: reporterEmail,
      targetId: targetId,
      targetName: targetName,
      targetEmail: targetEmail,
      targetSuspended: targetSuspended,
      reportsAgainstTarget: reportsAgainstTarget,
      reporterPhone: reporterPhone,
      targetPhone: targetPhone,
      requestId: requestId,
      requestHospitalName: requestHospitalName,
      requestBloodGroup: requestBloodGroup,
      requestUrgency: requestUrgency,
      requestStatus: requestStatus,
      reason: reason,
      details: details,
      status: status,
      note: note,
      createdAt: createdAt,
    );
  }
}
