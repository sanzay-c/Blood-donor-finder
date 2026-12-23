import 'package:blood_donor_finder/features/history/domain/entities/donation_summary.dart';

abstract final class DonationSummaryModel {
  static DonationSummary fromRpcResult(Object? raw) {
    if (raw == null) {
      return const DonationSummary(totalDonations: 0);
    }
    if (raw is List) {
      if (raw.isEmpty) {
        return const DonationSummary(totalDonations: 0);
      }
      final first = raw.first;
      if (first is! Map) {
        throw const FormatException('Invalid donation summary row');
      }
      return fromRow(Map<String, dynamic>.from(first));
    }
    if (raw is Map) {
      return fromRow(Map<String, dynamic>.from(raw));
    }
    throw const FormatException('Invalid donation summary response');
  }

  static DonationSummary fromRow(Map<String, dynamic> row) {
    final total = _int(row['total_donations'], 'total_donations');
    if (total < 0) {
      throw const FormatException('Invalid total donations');
    }
    return DonationSummary(
      totalDonations: total,
      lastDonatedOn: _optionalDateOnly(row['last_donated_on']),
    );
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

  static DateTime? _optionalDateOnly(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is DateTime) {
      return DateTime(value.year, value.month, value.day);
    }
    if (value is String) {
      final parsed = DateTime.tryParse(value.trim());
      if (parsed != null) {
        return DateTime(parsed.year, parsed.month, parsed.day);
      }
    }
    throw const FormatException('Invalid last_donated_on');
  }
}
