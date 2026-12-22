import 'package:blood_donor_finder/features/matching/domain/constants/matching_constants.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/search_progress.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';

/// Parses the owner request row and anonymous match status rows.
abstract final class SearchProgressModel {
  static SearchProgress fromRows({
    required Map<String, dynamic> request,
    required List<Map<String, dynamic>> matches,
  }) {
    final requestId = _string(request['id'], 'id');
    final status = RequestStatus.tryParse(request['status'] as String?);
    if (status == null) {
      throw const FormatException('Invalid request status');
    }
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

    final units = _int(request['units'], 'units');
    final radiusKm = _int(request['search_radius_km'], 'search_radius_km');
    if (units < 1 || radiusKm < 1) {
      throw const FormatException('Invalid request limits');
    }

    final hospitalName = _string(request['hospital_name'], 'hospital_name');
    final neededBy = _date(request['needed_by'], 'needed_by');
    final lastBatchAt = _date(request['last_batch_at'], 'last_batch_at');
    final expiresAt = _date(request['expires_at'], 'expires_at');

    var acceptedCount = 0;
    var declinedCount = 0;
    var donatedCount = 0;
    for (final match in matches) {
      final matchStatus = _string(match['status'], 'status').toLowerCase();
      switch (matchStatus) {
        case 'notified':
          break;
        case 'accepted':
          acceptedCount++;
          break;
        case 'declined':
          declinedCount++;
          break;
        case 'donated':
          donatedCount++;
          break;
        default:
          throw FormatException('Invalid match status: $matchStatus');
      }
    }

    return SearchProgress(
      requestId: requestId,
      status: status,
      patientBloodGroup: bloodGroup,
      units: units,
      hospitalName: hospitalName,
      urgency: urgency,
      neededBy: neededBy,
      radiusKm: radiusKm,
      notifiedCount: matches.length,
      acceptedCount: acceptedCount,
      declinedCount: declinedCount,
      donatedCount: donatedCount,
      lastBatchAt: lastBatchAt,
      nextBatchAt: lastBatchAt.add(MatchingConstants.batchInterval),
      expiresAt: expiresAt,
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
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      final parsed = DateTime.tryParse(value.trim());
      if (parsed != null) {
        return parsed;
      }
    }
    throw FormatException('Invalid or missing $field');
  }
}
