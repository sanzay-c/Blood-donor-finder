import 'package:blood_donor_finder/features/request/domain/repositories/directions_launcher.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:url_launcher/url_launcher.dart';

/// Builds platform-specific maps URIs for a hospital coordinate.
abstract final class DirectionsUriBuilder {
  static Uri primaryUri({
    required double latitude,
    required double longitude,
    required String label,
    required TargetPlatform platform,
  }) {
    final lat = latitude.toStringAsFixed(6);
    final lng = longitude.toStringAsFixed(6);
    final trimmed = label.trim();
    return switch (platform) {
      TargetPlatform.android => Uri.parse(
        'geo:$lat,$lng?q=$lat,$lng'
        '${trimmed.isEmpty ? '' : '(${Uri.encodeComponent(trimmed)})'}',
      ),
      TargetPlatform.iOS => Uri.https('maps.apple.com', '/', {
        'daddr': '$lat,$lng',
        if (trimmed.isNotEmpty) 'q': trimmed,
      }),
      _ => fallbackUri(latitude: latitude, longitude: longitude),
    };
  }

  static Uri fallbackUri({
    required double latitude,
    required double longitude,
  }) {
    return Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query':
          '${latitude.toStringAsFixed(6)},${longitude.toStringAsFixed(6)}',
    });
  }
}

/// Opens directions with `url_launcher`, falling back to Google Maps web.
@LazySingleton(as: DirectionsLauncher)
class UrlLauncherDirectionsLauncher implements DirectionsLauncher {
  const UrlLauncherDirectionsLauncher();

  @override
  Future<bool> launch({
    required double latitude,
    required double longitude,
    required String label,
  }) async {
    final primary = DirectionsUriBuilder.primaryUri(
      latitude: latitude,
      longitude: longitude,
      label: label,
      platform: defaultTargetPlatform,
    );
    if (await _open(primary)) {
      return true;
    }
    final fallback = DirectionsUriBuilder.fallbackUri(
      latitude: latitude,
      longitude: longitude,
    );
    if (fallback == primary) {
      return false;
    }
    return _open(fallback);
  }

  Future<bool> _open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
