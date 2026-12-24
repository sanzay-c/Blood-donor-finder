import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/settings/domain/entities/app_settings.dart';
import 'package:blood_donor_finder/features/settings/domain/repositories/settings_repositories.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetThemePreference implements UseCase<AppThemeMode, NoParams> {
  const GetThemePreference(this._preferences);

  final AppPreferencesRepository _preferences;

  @override
  Future<Either<Failure, AppThemeMode>> call(NoParams params) async {
    try {
      return Right(_preferences.readThemeMode());
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }
}
