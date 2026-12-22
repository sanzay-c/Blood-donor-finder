import 'package:flutter/material.dart';

/// Formats a date and time using the active locale's material localizations.
String formatLocalDateTime(BuildContext context, DateTime dateTime) {
  final local = dateTime.toLocal();
  final localizations = MaterialLocalizations.of(context);
  final date = localizations.formatMediumDate(local);
  final time = localizations.formatTimeOfDay(
    TimeOfDay.fromDateTime(local),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
  return '$date, $time';
}

/// Formats a calendar date using the active locale's material localizations.
String formatLocalDate(BuildContext context, DateTime dateTime) {
  return MaterialLocalizations.of(context).formatMediumDate(dateTime.toLocal());
}

/// Formats a time of day using the active locale's material localizations.
String formatLocalTime(BuildContext context, DateTime dateTime) {
  return MaterialLocalizations.of(context).formatTimeOfDay(
    TimeOfDay.fromDateTime(dateTime.toLocal()),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
}
