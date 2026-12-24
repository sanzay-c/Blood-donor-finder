import 'package:equatable/equatable.dart';

enum AdminReportStatus {
  open,
  reviewed,
  dismissed;

  static AdminReportStatus fromCode(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'reviewed' => AdminReportStatus.reviewed,
      'dismissed' => AdminReportStatus.dismissed,
      _ => AdminReportStatus.open,
    };
  }
}

class AdminReport extends Equatable {
  const AdminReport({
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

  AdminReport copyWith({
    AdminReportStatus? status,
    String? note,
    bool clearNote = false,
  }) {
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
      status: status ?? this.status,
      note: clearNote ? null : note ?? this.note,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    reporterId,
    reporterName,
    reporterEmail,
    targetId,
    targetName,
    targetEmail,
    targetSuspended,
    reportsAgainstTarget,
    reporterPhone,
    targetPhone,
    requestId,
    requestHospitalName,
    requestBloodGroup,
    requestUrgency,
    requestStatus,
    reason,
    details,
    status,
    note,
    createdAt,
  ];
}
