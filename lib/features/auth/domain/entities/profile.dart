import 'package:equatable/equatable.dart';

/// Core profile fields saved in `public.profiles`.
class Profile extends Equatable {
  const Profile({
    required this.id,
    this.email,
    this.fullName,
    this.phone,
    this.preferredLocale = 'en',
  });

  final String id;
  final String? email;
  final String? fullName;
  final String? phone;
  final String preferredLocale;

  /// Whether both required completion fields (name and phone) are present.
  bool get isComplete =>
      (fullName?.trim().isNotEmpty ?? false) &&
      (phone?.trim().isNotEmpty ?? false);

  @override
  List<Object?> get props => [id, email, fullName, phone, preferredLocale];
}
