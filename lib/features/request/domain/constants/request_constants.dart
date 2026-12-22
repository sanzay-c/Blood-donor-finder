abstract final class RequestConstants {
  static const int minUnits = 1;
  static const int maxUnits = 10;
  static const int hospitalNameMinLength = 2;
  static const int hospitalNameMaxLength = 100;
  static const int noteMaxLength = 200;
  static const Duration minimumLeadTime = Duration(minutes: 15);
  static const Duration maximumAhead = Duration(days: 7);
  static const int withinHoursPreset = 3;
  static const int todayPresetHour = 18;
  static const int tomorrowPresetHour = 9;
  static const int maxRecentHospitals = 5;
  static const int coordinateDecimals = 5;
  static const int initialUnits = 1;
  static const int myRequestsPageSize = 20;
  static const double myRequestsLoadMoreThreshold = 200;
  static const Duration detailTickerInterval = Duration(seconds: 30);
  static const double detailMapHeight = 160;
  static const double detailMapZoom = 15.5;

  static const String recentHospitalsStorageKey = 'request_recent_hospitals';

  static const String osmTileUrlTemplate =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String osmAttribution = 'OpenStreetMap contributors';
  static const String osmUserAgentPackageName = 'com.blooddonorfinder.app';
  static const double fallbackMapLatitude = 27.7172;
  static const double fallbackMapLongitude = 85.3240;
  static const double mapInitialZoom = 15;
  static const double mapMinZoom = 3;
  static const double mapMaxZoom = 19;

  static final RegExp phoneLikePattern = RegExp(
    r'(?:\+?977[\s-]?)?9\d{9}|(?:\d[\s-]?){7,}',
  );
}
