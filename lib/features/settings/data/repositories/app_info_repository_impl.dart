import 'package:blood_donor_finder/core/config/app_env.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/settings/domain/entities/app_settings.dart';
import 'package:blood_donor_finder/features/settings/domain/repositories/settings_repositories.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:package_info_plus/package_info_plus.dart';

abstract interface class AppInfoDataSource {
  Future<AppInfo> getAppInfo();
}

@LazySingleton(as: AppInfoDataSource)
class PlatformAppInfoDataSource implements AppInfoDataSource {
  const PlatformAppInfoDataSource(this._env);

  final AppEnv _env;

  @override
  Future<AppInfo> getAppInfo() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return AppInfo(
        version: info.version,
        buildNumber: info.buildNumber,
        flavor: _env.flavor.name,
      );
    } catch (_) {
      throw const CacheException('Could not read app information');
    }
  }
}

@LazySingleton(as: AppInfoRepository)
class AppInfoRepositoryImpl implements AppInfoRepository {
  const AppInfoRepositoryImpl(this._dataSource);

  final AppInfoDataSource _dataSource;

  @override
  Future<Either<Failure, AppInfo>> getAppInfo() async {
    try {
      return Right(await _dataSource.getAppInfo());
    } on AppException {
      return const Left(UnknownFailure());
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }
}
