import 'package:intl/intl.dart';

String formatAdminDateTime(DateTime? value) {
  if (value == null) {
    return '';
  }
  return DateFormat('MMM d, y • h:mm a').format(value.toLocal());
}

String formatAdminDate(DateTime? value) {
  if (value == null) {
    return '';
  }
  return DateFormat('MMM d, y').format(value.toLocal());
}

String maskAdminEmail(String? raw) {
  final value = raw?.trim() ?? '';
  final atIndex = value.indexOf('@');
  if (atIndex <= 0) {
    return value;
  }
  final local = value.substring(0, atIndex);
  final domain = value.substring(atIndex);
  if (local.length <= 2) {
    return '••$domain';
  }
  return '${local.substring(0, 2)}•••$domain';
}

String maskAdminPhone(String? raw) {
  final value = raw?.trim() ?? '';
  if (value.isEmpty) {
    return '';
  }
  final digits = value.replaceAll(RegExp(r'\D'), '');
  if (digits.length <= 4) {
    return '••••';
  }
  final prefix = digits.substring(0, digits.length >= 9 ? 5 : 2);
  final suffix = digits.substring(digits.length - 2);
  return '$prefix••••$suffix';
}
