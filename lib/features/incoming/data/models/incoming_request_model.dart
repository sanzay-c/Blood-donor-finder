import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_request.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/domain/entities/match_summary.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';

abstract final class IncomingRequestModel {
  static IncomingRequest fromRow(Map<String, dynamic> row) {
    final bloodGroup = BloodGroup.tryParse(
      _string(row['patient_blood_group'], 'patient_blood_group'),
    );
    final matchStatus = MatchStatus.tryParse(
      _string(row['match_status'], 'match_status'),
    );
    final requestStatus = RequestStatus.tryParse(
      _string(row['request_status'], 'request_status'),
    );
    final urgency = RequestUrgency.tryParse(_string(row['urgency'], 'urgency'));
    if (bloodGroup == null ||
        matchStatus == null ||
        requestStatus == null ||
        urgency == null) {
      throw const FormatException('Invalid incoming request status');
    }

    final latitude = _double(row['lat'], 'lat');
    final longitude = _double(row['lng'], 'lng');
    final distanceKm = _double(row['distance_km'], 'distance_km');
    if (!latitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        !longitude.isFinite ||
        longitude < -180 ||
        longitude > 180 ||
        !distanceKm.isFinite ||
        distanceKm < 0) {
      throw const FormatException('Invalid incoming request coordinates');
    }

    final units = _int(row['units'], 'units');
    if (units < 1) {
      throw const FormatException('Invalid incoming request units');
    }
    final rawNote = row['note'];
    if (rawNote != null && rawNote is! String) {
      throw const FormatException('Invalid incoming request note');
    }
    final note = (rawNote as String?)?.trim();

    return IncomingRequest(
      matchId: _string(row['match_id'], 'match_id'),
      matchStatus: matchStatus,
      notifiedAt: _date(row['notified_at'], 'notified_at'),
      respondedAt: _optionalDate(row['responded_at'], 'responded_at'),
      requestId: _string(row['request_id'], 'request_id'),
      patientBloodGroup: bloodGroup,
      units: units,
      hospitalName: _string(row['hospital_name'], 'hospital_name'),
      latitude: latitude,
      longitude: longitude,
      neededBy: _date(row['needed_by'], 'needed_by'),
      urgency: urgency,
      note: note == null || note.isEmpty ? null : note,
      requestStatus: requestStatus,
      expiresAt: _date(row['expires_at'], 'expires_at'),
      distanceKm: distanceKm,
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
    if (value is num && value.isFinite && value == value.roundToDouble()) {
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

  static double _double(Object? value, String field) {
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      final parsed = double.tryParse(value.trim());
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
