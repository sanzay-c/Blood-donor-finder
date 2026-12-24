import 'package:equatable/equatable.dart';

/// Core profile fields saved in `public.profiles`.
class Profile extends Equatable {
  const Profile({
    required this.id,
    this.email,
    this.fullName,
    this.phone,
    this.isSuspended = false,
    this.preferredLocale = 'en',
    this.pushRequests = true,
    this.pushUpdates = true,
  });

  final String id;
  final String? email;
  final String? fullName;
  final String? phone;
  final bool isSuspended;
  final String preferredLocale;
  final bool pushRequests;
  final bool pushUpdates;

  Profile copyWith({
    String? email,
    String? fullName,
    String? phone,
    bool? isSuspended,
    String? preferredLocale,
    bool? pushRequests,
    bool? pushUpdates,
  }) {
    return Profile(
      id: id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      isSuspended: isSuspended ?? this.isSuspended,
      preferredLocale: preferredLocale ?? this.preferredLocale,
      pushRequests: pushRequests ?? this.pushRequests,
      pushUpdates: pushUpdates ?? this.pushUpdates,
    );
  }

  /// Whether both required completion fields (name and phone) are present.
  bool get isComplete =>
      (fullName?.trim().isNotEmpty ?? false) &&
      (phone?.trim().isNotEmpty ?? false);

  @override
  List<Object?> get props => [
    id,
    email,
    fullName,
    phone,
    isSuspended,
    preferredLocale,
    pushRequests,
    pushUpdates,
  ];
}
