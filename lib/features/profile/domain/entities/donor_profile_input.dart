import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:equatable/equatable.dart';

/// Values sent to `save_donor_profile`.
class DonorProfileInput extends Equatable {
  const DonorProfileInput({
    required this.bloodGroup,
    required this.dateOfBirth,
    required this.district,
    required this.latitude,
    required this.longitude,
    required this.isAvailable,
    required this.consent,
    this.lastDonationDate,
  });

  final BloodGroup bloodGroup;
  final DateTime dateOfBirth;

  /// Canonical English district name.
  final String district;

  final double latitude;
  final double longitude;
  final bool isAvailable;
  final bool consent;
  final DateTime? lastDonationDate;

  @override
  List<Object?> get props => [
    bloodGroup,
    dateOfBirth,
    district,
    latitude,
    longitude,
    isAvailable,
    consent,
    lastDonationDate,
  ];
}
