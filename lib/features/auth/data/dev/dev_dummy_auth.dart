import 'dart:async';

import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/app_user.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:blood_donor_finder/features/auth/domain/repositories/auth_repository.dart';
import 'package:blood_donor_finder/features/auth/domain/repositories/profile_repository.dart';
import 'package:fpdart/fpdart.dart';

/// In-memory state shared by dev-only mock repositories and auth tests.
///
/// It never talks to Supabase and must not be used for real authentication.
class DevDummyBackend {
  final StreamController<AppUser?> _authChanges =
      StreamController<AppUser?>.broadcast();

  AppUser? _user;
  Profile? _profile;

  AppUser? get user => _user;

  Profile? get profile => _profile;

  Stream<AppUser?> watchAuthState() async* {
    yield _user;
    yield* _authChanges.stream;
  }

  void signIn(AppUser user) {
    _user = user;
    _profile = Profile(id: user.id, email: user.email);
    _authChanges.add(user);
  }

  void signOut() {
    _user = null;
    _profile = null;
    _authChanges.add(null);
  }

  void saveProfile(Profile profile) {
    _profile = profile;
  }

  Future<void> dispose() => _authChanges.close();
}

/// Test-only auth repository: any valid email + any 6-digit code signs in.
class DevDummyAuthRepository implements AuthRepository {
  const DevDummyAuthRepository(this._backend);

  static const String userId = 'dev-user';

  final DevDummyBackend _backend;

  @override
  Future<Either<Failure, Unit>> sendEmailOtp(
    String email, {
    bool shouldCreateUser = true,
  }) async {
    return const Right(unit);
  }

  @override
  Future<Either<Failure, AppUser>> signInWithPassword({
    required String email,
    required String password,
  }) async {
    final user = AppUser(id: userId, email: email);
    _backend.signIn(user);
    return Right(user);
  }

  @override
  Future<Either<Failure, Unit>> updatePassword(String password) async {
    return const Right(unit);
  }

  @override
  Future<Either<Failure, AppUser>> verifyEmailOtp({
    required String email,
    required String token,
  }) async {
    final user = AppUser(id: userId, email: email);
    _backend.signIn(user);
    return Right(user);
  }

  @override
  Future<Either<Failure, Unit>> signOut() async {
    _backend.signOut();
    return const Right(unit);
  }

  @override
  Stream<AppUser?> watchAuthState() => _backend.watchAuthState();

  @override
  Future<Either<Failure, AppUser?>> currentUser() async {
    return Right(_backend.user);
  }
}

/// Dev-only profile repository backed by [DevDummyBackend].
class DevDummyProfileRepository implements ProfileRepository {
  const DevDummyProfileRepository(this._backend);

  final DevDummyBackend _backend;

  @override
  Future<Either<Failure, Profile>> getMyProfile() async {
    final user = _backend.user;
    if (user == null) {
      return const Left<Failure, Profile>(
        AuthFailure('No active dummy session'),
      );
    }
    final profile = _backend.profile ?? Profile(id: user.id, email: user.email);
    return Right(profile);
  }

  @override
  Future<Either<Failure, Profile>> saveMyProfile({
    required String fullName,
    required String phone,
  }) async {
    final user = _backend.user;
    if (user == null) {
      return const Left<Failure, Profile>(
        AuthFailure('No active dummy session'),
      );
    }
    final profile = Profile(
      id: user.id,
      email: user.email,
      fullName: fullName,
      phone: phone,
      preferredLocale: _backend.profile?.preferredLocale ?? 'en',
      pushRequests: _backend.profile?.pushRequests ?? true,
      pushUpdates: _backend.profile?.pushUpdates ?? true,
    );
    _backend.saveProfile(profile);
    return Right(profile);
  }

  @override
  Future<Either<Failure, Profile>> updateMyName({required String fullName}) {
    return _update((profile) => profile.copyWith(fullName: fullName));
  }

  @override
  Future<Either<Failure, Profile>> updateMyPhone({required String phone}) {
    return _update((profile) => profile.copyWith(phone: phone));
  }

  @override
  Future<Either<Failure, Profile>> updatePushPreferences({
    required bool pushRequests,
    required bool pushUpdates,
  }) {
    return _update(
      (profile) => profile.copyWith(
        pushRequests: pushRequests,
        pushUpdates: pushUpdates,
      ),
    );
  }

  @override
  Future<Either<Failure, Profile>> updatePreferredLocale({
    required String locale,
  }) {
    return _update((profile) => profile.copyWith(preferredLocale: locale));
  }

  Future<Either<Failure, Profile>> _update(
    Profile Function(Profile profile) transform,
  ) async {
    final user = _backend.user;
    if (user == null) {
      return const Left<Failure, Profile>(
        AuthFailure('No active dummy session'),
      );
    }
    final current =
        _backend.profile ??
        Profile(
          id: user.id,
          email: user.email,
          pushRequests: true,
          pushUpdates: true,
        );
    final updated = transform(current);
    _backend.saveProfile(updated);
    return Right(updated);
  }
}
