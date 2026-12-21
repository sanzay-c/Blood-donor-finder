import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:equatable/equatable.dart';

/// A user's donor profile returned by `get_my_donor_profile`.
class DonorProfile extends Equatable {
  const DonorProfile({
    required this.bloodGroup,
    required this.dateOfBirth,
    required this.district,
    this.latitude,
    this.longitude,
    this.isAvailable = true,
    this.lastDonationDate,
    this.verified = false,
  });

  final BloodGroup bloodGroup;
  final DateTime dateOfBirth;

  /// Canonical English district name stored in the database.
  final String district;

  final double? latitude;
  final double? longitude;
  final bool isAvailable;
  final DateTime? lastDonationDate;
  final bool verified;

  bool get hasLocation => latitude != null && longitude != null;

  /// Returns a copy with the selected fields replaced.
  DonorProfile copyWith({
    BloodGroup? bloodGroup,
    DateTime? dateOfBirth,
    String? district,
    double? latitude,
    double? longitude,
    bool? isAvailable,
    DateTime? lastDonationDate,
    bool? verified,
  }) {
    return DonorProfile(
      bloodGroup: bloodGroup ?? this.bloodGroup,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      district: district ?? this.district,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isAvailable: isAvailable ?? this.isAvailable,
      lastDonationDate: lastDonationDate ?? this.lastDonationDate,
      verified: verified ?? this.verified,
    );
  }

  /// Completed years of age on [today].
  int ageOn(DateTime today) => calculateAge(dateOfBirth, today);

  static int calculateAge(DateTime dateOfBirth, DateTime onDate) {
    var age = onDate.year - dateOfBirth.year;
    if (onDate.month < dateOfBirth.month ||
        (onDate.month == dateOfBirth.month && onDate.day < dateOfBirth.day)) {
      age--;
    }
    return age;
  }

  @override
  List<Object?> get props => [
    bloodGroup,
    dateOfBirth,
    district,
    latitude,
    longitude,
    isAvailable,
    lastDonationDate,
    verified,
  ];
}
