import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/settings/domain/repositories/settings_repositories.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetLanguagePreference implements UseCase<String, NoParams> {
  const GetLanguagePreference(this._preferences);

  final AppPreferencesRepository _preferences;

  @override
  Future<Either<Failure, String>> call(NoParams params) async {
    try {
      return Right(_preferences.readLanguageCode());
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }
}
