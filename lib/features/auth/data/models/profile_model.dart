import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';

/// JSON model for a row in `public.profiles`.
class ProfileModel {
  const ProfileModel({
    required this.id,
    this.email,
    this.fullName,
    this.phone,
    this.preferredLocale = 'en',
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as String,
      email: json['email'] as String?,
      fullName: json['full_name'] as String?,
      phone: json['phone'] as String?,
      preferredLocale: (json['preferred_locale'] as String?) ?? 'en',
    );
  }

  final String id;
  final String? email;
  final String? fullName;
  final String? phone;
  final String preferredLocale;

  Profile toEntity() {
    return Profile(
      id: id,
      email: email,
      fullName: fullName,
      phone: phone,
      preferredLocale: preferredLocale,
    );
  }
}
