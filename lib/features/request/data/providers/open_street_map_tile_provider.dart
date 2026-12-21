import 'package:blood_donor_finder/features/profile/domain/entities/geo_point.dart';
import 'package:blood_donor_finder/features/request/domain/constants/request_constants.dart';
import 'package:blood_donor_finder/features/request/domain/repositories/map_tile_provider.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: MapTileProvider)
class OpenStreetMapTileProvider implements MapTileProvider {
  const OpenStreetMapTileProvider();

  @override
  String get tileUrlTemplate => RequestConstants.osmTileUrlTemplate;

  @override
  String get attribution => RequestConstants.osmAttribution;

  @override
  String get userAgentPackageName => RequestConstants.osmUserAgentPackageName;

  @override
  GeoPoint get fallbackCenter => const GeoPoint(
    latitude: RequestConstants.fallbackMapLatitude,
    longitude: RequestConstants.fallbackMapLongitude,
  );

  @override
  double get initialZoom => RequestConstants.mapInitialZoom;

  @override
  double get minZoom => RequestConstants.mapMinZoom;

  @override
  double get maxZoom => RequestConstants.mapMaxZoom;
}
