import 'package:equatable/equatable.dart';

/// A rounded latitude/longitude pair (two decimal places, about 1 km).
class GeoPoint extends Equatable {
  const GeoPoint({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [latitude, longitude];
}
