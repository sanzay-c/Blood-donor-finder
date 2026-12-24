import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/repositories/profile_repository.dart';
import 'package:blood_donor_finder/features/settings/domain/repositories/settings_repositories.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@injectable
class SyncPendingLanguage implements UseCase<Unit, NoParams> {
  const SyncPendingLanguage(this._profiles, this._pendingLanguage);

  final ProfileRepository _profiles;
  final PendingLanguageStore _pendingLanguage;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    final String? pending;
    try {
      pending = await _pendingLanguage.read();
    } catch (_) {
      return const Left(UnknownFailure());
    }
    if (pending == null || (pending != 'en' && pending != 'ne')) {
      return const Right(unit);
    }
    final result = await _profiles.updatePreferredLocale(locale: pending);
    return result.fold(
      (failure) async => Left<Failure, Unit>(failure),
      (_) async {
        try {
          await _pendingLanguage.clear();
        } catch (_) {}
        return const Right<Failure, Unit>(unit);
      },
    );
  }
}
