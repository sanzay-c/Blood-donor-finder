import 'package:blood_donor_finder/features/history/domain/entities/donation_record.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';

abstract final class DonationRecordModel {
  static DonationRecord fromRow(Map<String, dynamic> row) {
    final bloodGroup = BloodGroup.tryParse(
      _string(row['patient_blood_group'], 'patient_blood_group'),
    );
    if (bloodGroup == null) {
      throw const FormatException('Invalid patient blood group');
    }
    final donatedOn = _dateOnly(row['donated_on']);
    if (donatedOn == null) {
      throw const FormatException('Invalid donated_on');
    }
    return DonationRecord(
      id: _string(row['donation_id'], 'donation_id'),
      donatedOn: donatedOn,
      requestId: _string(row['request_id'], 'request_id'),
      hospitalName: _string(row['hospital_name'], 'hospital_name'),
      patientBloodGroup: bloodGroup,
    );
  }

  static String _string(Object? value, String field) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    throw FormatException('Invalid or missing $field');
  }

  static DateTime? _dateOnly(Object? value) {
    if (value is DateTime) {
      return DateTime(value.year, value.month, value.day);
    }
    if (value is String) {
      final parsed = DateTime.tryParse(value.trim());
      if (parsed != null) {
        return DateTime(parsed.year, parsed.month, parsed.day);
      }
    }
    return null;
  }
}
