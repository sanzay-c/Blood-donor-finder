import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/app_user.dart';
import 'package:blood_donor_finder/features/auth/domain/repositories/auth_repository.dart';
import 'package:injectable/injectable.dart';

/// Streams the current user and all subsequent auth state changes.
@injectable
class WatchAuthState {
  const WatchAuthState(this._repository);

  final AuthRepository _repository;

  Stream<AppUser?> call(NoParams params) => _repository.watchAuthState();
}
