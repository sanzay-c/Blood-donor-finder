import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/settings/domain/entities/app_settings.dart';
import 'package:blood_donor_finder/features/settings/domain/repositories/settings_repositories.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

final class SetThemeModeParams extends Equatable {
  const SetThemeModeParams({required this.mode});

  final AppThemeMode mode;

  @override
  List<Object?> get props => [mode];
}

@injectable
class SetThemeMode implements UseCase<Unit, SetThemeModeParams> {
  const SetThemeMode(this._preferences);

  final AppPreferencesRepository _preferences;

  @override
  Future<Either<Failure, Unit>> call(SetThemeModeParams params) async {
    try {
      return await _preferences.saveThemeMode(params.mode);
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }
}
