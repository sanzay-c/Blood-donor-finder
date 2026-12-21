import 'package:equatable/equatable.dart';

/// Authenticated user identity derived from the Supabase session.
class AppUser extends Equatable {
  const AppUser({required this.id, this.email});

  final String id;
  final String? email;

  @override
  List<Object?> get props => [id, email];
}
