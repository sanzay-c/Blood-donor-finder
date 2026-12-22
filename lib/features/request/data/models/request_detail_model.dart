import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/domain/entities/match_summary.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_detail.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';

/// Maps owner request and anonymous match rows to detail entities.
abstract final class RequestDetailModel {
  static RequestDetail fromRows({
    required Map<String, dynamic> request,
    required List<Map<String, dynamic>> matches,
    String? fallbackRequesterId,
  }) {
    final id = _string(request['id'], 'id');
    final bloodGroup = BloodGroup.tryParse(
      request['patient_blood_group'] as String?,
    );
    if (bloodGroup == null) {
      throw const FormatException('Invalid patient blood group');
    }
    final urgency = RequestUrgency.tryParse(request['urgency'] as String?);
    if (urgency == null) {
      throw const FormatException('Invalid request urgency');
    }
    final status = RequestStatus.tryParse(request['status'] as String?);
    if (status == null) {
      throw const FormatException('Invalid request status');
    }
    final units = _int(request['units'], 'units');
    final radiusKm = _int(request['search_radius_km'], 'search_radius_km');
    if (units < 1 || radiusKm < 1) {
      throw const FormatException('Invalid request limits');
    }
    final latitude = _double(request['lat'], 'lat');
    final longitude = _double(request['lng'], 'lng');
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      throw const FormatException('Invalid coordinates');
    }
    final rawNote = request['note'];
    if (rawNote != null && rawNote is! String) {
      throw const FormatException('Invalid note');
    }
    final note = (rawNote as String?)?.trim();
    final rawRequesterId = request['requester_id'];
    final requesterId =
        rawRequesterId is String && rawRequesterId.trim().isNotEmpty
        ? rawRequesterId.trim()
        : (fallbackRequesterId != null && fallbackRequesterId.trim().isNotEmpty
              ? fallbackRequesterId.trim()
              : throw const FormatException('Invalid or missing requester_id'));

    return RequestDetail(
      id: id,
      requesterId: requesterId,
      patientBloodGroup: bloodGroup,
      units: units,
      hospitalName: _string(request['hospital_name'], 'hospital_name'),
      latitude: latitude,
      longitude: longitude,
      urgency: urgency,
      neededBy: _date(request['needed_by'], 'needed_by'),
      note: note == null || note.isEmpty ? null : note,
      status: status,
      searchRadiusKm: radiusKm,
      createdAt: _date(request['created_at'], 'created_at'),
      closedAt: _optionalDate(request['closed_at'], 'closed_at'),
      expiresAt: _date(request['expires_at'], 'expires_at'),
      matches: List.unmodifiable(matches.map(MatchSummaryModel.fromRow)),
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

/// Maps anonymous match rows without selecting any donor identity column.
abstract final class MatchSummaryModel {
  static MatchSummary fromRow(Map<String, dynamic> row) {
    final id = _string(row['id'], 'id');
    final status = MatchStatus.tryParse(row['status'] as String?);
    if (status == null) {
      throw const FormatException('Invalid match status');
    }
    return MatchSummary(
      id: id,
      status: status,
      notifiedAt: _date(row['notified_at'], 'notified_at'),
      respondedAt: _optionalDate(row['responded_at'], 'responded_at'),
    );
  }

  static String _string(Object? value, String field) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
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
