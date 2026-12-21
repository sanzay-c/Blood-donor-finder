import 'package:blood_donor_finder/features/auth/data/dev/dev_dummy_auth.dart';
import 'package:blood_donor_finder/features/splash/data/datasources/auth_session_datasource.dart';

/// Dev-only session check aligned with [DevDummyBackend].
class DevDummyAuthSessionDataSource implements AuthSessionDataSource {
  const DevDummyAuthSessionDataSource(this._backend);

  final DevDummyBackend _backend;

  @override
  Future<bool> hasActiveSession() async => _backend.user != null;
}
