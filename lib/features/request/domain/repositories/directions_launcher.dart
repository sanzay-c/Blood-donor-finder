/// Opens an external maps app or web map at a hospital location.
abstract interface class DirectionsLauncher {
  /// Returns `true` when a maps destination was opened.
  Future<bool> launch({
    required double latitude,
    required double longitude,
    required String label,
  });
}
