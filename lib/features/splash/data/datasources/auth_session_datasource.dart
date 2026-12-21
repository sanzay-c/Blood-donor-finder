import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthException;

/// Reads whether the user currently has an active auth session.
abstract interface class AuthSessionDataSource {
  Future<bool> hasActiveSession();
}

/// Supabase-backed implementation of [AuthSessionDataSource].
@LazySingleton(as: AuthSessionDataSource)
class SupabaseAuthSessionDataSource implements AuthSessionDataSource {
  const SupabaseAuthSessionDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<bool> hasActiveSession() async {
    try {
      return _client.auth.currentSession != null;
    } catch (_) {
      throw const AuthException('Could not read the current session');
    }
  }
}
 