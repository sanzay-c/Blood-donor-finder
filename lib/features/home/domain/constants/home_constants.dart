/// Database-config key for the minimum days between donations.
const String donationGapConfigKey = 'donation_gap_days';

/// Used only when `app_config.donation_gap_days` is missing or invalid.
const int donationGapFallbackDays = 90;

/// Selectable Nearby Requests radii in kilometres.
const List<int> nearbyRadiusOptionsKm = [5, 10, 25, 50];

/// Default Nearby Requests radius in kilometres.
const int defaultNearbyRadiusKm = 25;

/// Minimum interval between manual/foreground nearby refreshes.
const Duration nearbyRefreshThrottle = Duration(seconds: 10);
