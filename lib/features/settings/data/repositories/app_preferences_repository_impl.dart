import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/l10n/locale_cubit.dart';
import 'package:blood_donor_finder/core/theme/theme_cubit.dart';
import 'package:blood_donor_finder/features/settings/domain/entities/app_settings.dart';
import 'package:blood_donor_finder/features/settings/domain/repositories/settings_repositories.dart';
import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AppPreferencesRepository)
class AppPreferencesRepositoryImpl implements AppPreferencesRepository {
  const AppPreferencesRepositoryImpl(this._localeCubit, this._themeCubit);

  final LocaleCubit _localeCubit;
  final ThemeCubit _themeCubit;

  @override
  String readLanguageCode() => _localeCubit.state.languageCode;

  @override
  AppThemeMode readThemeMode() {
    return switch (_themeCubit.state) {
      ThemeMode.light => AppThemeMode.light,
      ThemeMode.dark => AppThemeMode.dark,
      ThemeMode.system => AppThemeMode.system,
    };
  }

  @override
  Future<Either<Failure, Unit>> saveLanguageCode(String languageCode) async {
    try {
      await _localeCubit.setLocale(Locale(languageCode));
      return const Right(unit);
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> saveThemeMode(AppThemeMode mode) async {
    try {
      await _themeCubit.setThemeMode(switch (mode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      });
      return const Right(unit);
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }
}
