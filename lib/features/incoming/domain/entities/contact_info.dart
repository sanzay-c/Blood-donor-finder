import 'package:equatable/equatable.dart';

/// Revealed contact of the matched requester or donor. In-memory only.
class ContactInfo extends Equatable {
  const ContactInfo({required this.fullName, required this.phone});

  final String fullName;
  final String phone;

  @override
  List<Object?> get props => [fullName, phone];

  @override
  String toString() => 'ContactInfo(redacted)';
}
