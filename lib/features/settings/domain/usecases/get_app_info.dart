import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/settings/domain/entities/app_settings.dart';
import 'package:blood_donor_finder/features/settings/domain/repositories/settings_repositories.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetAppInfo implements UseCase<AppInfo, NoParams> {
  const GetAppInfo(this._repository);

  final AppInfoRepository _repository;

  @override
  Future<Either<Failure, AppInfo>> call(NoParams params) {
    return _repository.getAppInfo();
  }
}
