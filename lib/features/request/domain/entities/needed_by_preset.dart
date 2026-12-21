import 'package:blood_donor_finder/features/request/domain/constants/request_constants.dart';

enum NeededByPreset { within3Hours, today, tomorrow, custom }

abstract final class NeededByPresets {
  static DateTime? resolve(NeededByPreset preset, DateTime now) {
    return switch (preset) {
      NeededByPreset.within3Hours => now.add(
        const Duration(hours: RequestConstants.withinHoursPreset),
      ),
      NeededByPreset.today => DateTime(
        now.year,
        now.month,
        now.day,
        RequestConstants.todayPresetHour,
      ),
      NeededByPreset.tomorrow => DateTime(
        now.year,
        now.month,
        now.day + 1,
        RequestConstants.tomorrowPresetHour,
      ),
      NeededByPreset.custom => null,
    };
  }
}
