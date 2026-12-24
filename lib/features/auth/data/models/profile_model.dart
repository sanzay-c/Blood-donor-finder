import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';

/// JSON model for a row in `public.profiles`.
class ProfileModel {
  const ProfileModel({
    required this.id,
    this.email,
    this.fullName,
    this.phone,
    this.isSuspended = false,
    this.preferredLocale = 'en',
    this.pushRequests = true,
    this.pushUpdates = true,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as String,
      email: json['email'] as String?,
      fullName: json['full_name'] as String?,
      phone: json['phone'] as String?,
      isSuspended: (json['is_suspended'] as bool?) ?? false,
      preferredLocale: (json['preferred_locale'] as String?) ?? 'en',
      pushRequests: (json['push_requests'] as bool?) ?? true,
      pushUpdates: (json['push_updates'] as bool?) ?? true,
    );
  }

  final String id;
  final String? email;
  final String? fullName;
  final String? phone;
  final bool isSuspended;
  final String preferredLocale;
  final bool pushRequests;
  final bool pushUpdates;

  Profile toEntity() {
    return Profile(
      id: id,
      email: email,
      fullName: fullName,
      phone: phone,
      isSuspended: isSuspended,
      preferredLocale: preferredLocale,
      pushRequests: pushRequests,
      pushUpdates: pushUpdates,
    );
  }
}
