import 'package:blood_donor_finder/features/profile/domain/entities/geo_point.dart';

abstract interface class MapTileProvider {
  String get tileUrlTemplate;

  String get attribution;

  String get userAgentPackageName;

  GeoPoint get fallbackCenter;

  double get initialZoom;

  double get minZoom;

  double get maxZoom;
}
