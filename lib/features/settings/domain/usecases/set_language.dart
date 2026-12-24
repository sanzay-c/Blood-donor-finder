import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/repositories/profile_repository.dart';
import 'package:blood_donor_finder/features/settings/domain/repositories/settings_repositories.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

final class SetLanguageParams extends Equatable {
  const SetLanguageParams({required this.languageCode});

  final String languageCode;

  @override
  List<Object?> get props => [languageCode];
}

@injectable
class SetLanguage implements UseCase<Unit, SetLanguageParams> {
  const SetLanguage(
    this._preferences,
    this._profiles,
    this._pendingLanguage,
  );

  final AppPreferencesRepository _preferences;
  final ProfileRepository _profiles;
  final PendingLanguageStore _pendingLanguage;

  @override
  Future<Either<Failure, Unit>> call(SetLanguageParams params) async {
    final code = params.languageCode.trim().toLowerCase();
    if (code != 'en' && code != 'ne') {
      return const Left(ValidationFailure('Unsupported language'));
    }
    final Either<Failure, Unit> saved;
    try {
      saved = await _preferences.saveLanguageCode(code);
    } catch (_) {
      return const Left(UnknownFailure());
    }
    if (saved.isLeft()) {
      return saved.fold(
        (failure) => Left<Failure, Unit>(failure),
        (_) => const Right<Failure, Unit>(unit),
      );
    }

    final remote = await _profiles.updatePreferredLocale(locale: code);
    return remote.fold(
      (_) async {
        try {
          await _pendingLanguage.save(code);
          return const Right<Failure, Unit>(unit);
        } catch (_) {
          return const Left<Failure, Unit>(UnknownFailure());
        }
      },
      (_) async {
        try {
          await _pendingLanguage.clear();
        } catch (_) {}
        return const Right<Failure, Unit>(unit);
      },
    );
  }
}
