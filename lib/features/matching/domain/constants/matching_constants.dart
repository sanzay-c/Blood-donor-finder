/// Timing, radius, and lifecycle constants for request matching progress.
abstract final class MatchingConstants {
  static const Duration pollInterval = Duration(seconds: 15);
  static const Duration realtimeDebounce = Duration(milliseconds: 500);
  static const Duration batchInterval = Duration(minutes: 10);
  static const Duration countdownTick = Duration(seconds: 30);
  static const Duration radarPulseDuration = Duration(seconds: 3);
  static const Duration devExpiryGrace = Duration(hours: 6);

  static const int initialRadiusKm = 5;
  static const int maxRadiusKm = 25;
}
