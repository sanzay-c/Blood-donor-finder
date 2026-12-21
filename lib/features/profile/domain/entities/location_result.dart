import 'package:blood_donor_finder/features/profile/domain/entities/district.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/geo_point.dart';
import 'package:equatable/equatable.dart';

/// A rounded device location and the district detected for it, if any.
class LocationResult extends Equatable {
  const LocationResult({required this.point, this.district});

  final GeoPoint point;
  final District? district;

  @override
  List<Object?> get props => [point, district];
}
