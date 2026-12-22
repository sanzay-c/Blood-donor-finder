import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_summary.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';

/// Maps a `blood_requests` row to the list entity.
abstract final class RequestSummaryModel {
  static RequestSummary fromRow(
    Map<String, dynamic> row, {
    required int acceptedCount,
    required int donatedCount,
  }) {
    final id = _string(row['id'], 'id');
    final bloodGroup = BloodGroup.tryParse(
      row['patient_blood_group'] as String?,
    );
    if (bloodGroup == null) {
      throw const FormatException('Invalid patient blood group');
    }
    final urgency = RequestUrgency.tryParse(row['urgency'] as String?);
    if (urgency == null) {
      throw const FormatException('Invalid request urgency');
    }
    final status = RequestStatus.tryParse(row['status'] as String?);
    if (status == null) {
      throw const FormatException('Invalid request status');
    }
    final units = _int(row['units'], 'units');
    if (units < 1 || acceptedCount < 0 || donatedCount < 0) {
      throw const FormatException('Invalid request counts');
    }
    return RequestSummary(
      id: id,
      patientBloodGroup: bloodGroup,
      units: units,
      hospitalName: _string(row['hospital_name'], 'hospital_name'),
      urgency: urgency,
      neededBy: _date(row['needed_by'], 'needed_by'),
      status: status,
      createdAt: _date(row['created_at'], 'created_at'),
      closedAt: _optionalDate(row['closed_at'], 'closed_at'),
      expiresAt: _date(row['expires_at'], 'expires_at'),
      acceptedCount: acceptedCount,
      donatedCount: donatedCount,
    );
  }

  static String _string(Object? value, String field) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    throw FormatException('Invalid or missing $field');
  }

  static int _int(Object? value, String field) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      final parsed = int.tryParse(value.trim());
      if (parsed != null) {
        return parsed;
      }
    }
    throw FormatException('Invalid or missing $field');
  }

  static DateTime _date(Object? value, String field) {
    final parsed = _optionalDate(value, field);
    if (parsed == null) {
      throw FormatException('Invalid or missing $field');
    }
    return parsed;
  }

  static DateTime? _optionalDate(Object? value, String field) {
    if (value == null) {
      return null;
    }
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      final parsed = DateTime.tryParse(value.trim());
      if (parsed != null) {
        return parsed;
      }
    }
    throw FormatException('Invalid $field');
  }
}
