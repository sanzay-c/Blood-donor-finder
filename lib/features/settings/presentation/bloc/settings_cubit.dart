import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/sign_out.dart';
import 'package:blood_donor_finder/features/notifications/domain/usecases/push_token_usecases.dart';
import 'package:blood_donor_finder/features/settings/domain/constants/app_links.dart';
import 'package:blood_donor_finder/features/settings/domain/entities/app_settings.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/clear_user_local_data.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/get_app_info.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/get_language_preference.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/get_my_account.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/get_theme_preference.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/open_app_link.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/set_language.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/set_theme_mode.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/sync_pending_language.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

enum SettingsStatus { initial, loading, ready, failure }

class SettingsState extends Equatable {
  const SettingsState({
    this.status = SettingsStatus.initial,
    this.account,
    this.appInfo,
    this.languageCode = 'en',
    this.themeMode = AppThemeMode.system,
    this.failure,
    this.actionFailure,
    this.isLoggingOut = false,
    this.logoutCompleted = false,
  });

  final SettingsStatus status;
  final Profile? account;
  final AppInfo? appInfo;
  final String languageCode;
  final AppThemeMode themeMode;
  final Failure? failure;
  final Failure? actionFailure;
  final bool isLoggingOut;
  final bool logoutCompleted;

  SettingsState copyWith({
    SettingsStatus? status,
    Profile? account,
    AppInfo? appInfo,
    String? languageCode,
    AppThemeMode? themeMode,
    Failure? failure,
    Failure? actionFailure,
    bool? isLoggingOut,
    bool? logoutCompleted,
    bool clearFailure = false,
    bool clearActionFailure = false,
  }) {
    return SettingsState(
      status: status ?? this.status,
      account: account ?? this.account,
      appInfo: appInfo ?? this.appInfo,
      languageCode: languageCode ?? this.languageCode,
      themeMode: themeMode ?? this.themeMode,
      failure: clearFailure ? null : failure ?? this.failure,
      actionFailure: clearActionFailure
          ? null
          : actionFailure ?? this.actionFailure,
      isLoggingOut: isLoggingOut ?? this.isLoggingOut,
      logoutCompleted: logoutCompleted ?? this.logoutCompleted,
    );
  }

  @override
  List<Object?> get props => [
    status,
    account,
    appInfo,
    languageCode,
    themeMode,
    failure,
    actionFailure,
    isLoggingOut,
    logoutCompleted,
  ];
}

@injectable
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(
    this._getMyAccount,
    this._getAppInfo,
    this._getLanguagePreference,
    this._getThemePreference,
    this._setLanguage,
    this._setThemeMode,
    this._syncPendingLanguage,
    this._openAppLink,
    this._signOut,
    this._unregisterPushToken,
    this._clearUserLocalData,
  ) : super(const SettingsState());

  final GetMyAccount _getMyAccount;
  final GetAppInfo _getAppInfo;
  final GetLanguagePreference _getLanguagePreference;
  final GetThemePreference _getThemePreference;
  final SetLanguage _setLanguage;
  final SetThemeMode _setThemeMode;
  final SyncPendingLanguage _syncPendingLanguage;
  final OpenAppLink _openAppLink;
  final SignOut _signOut;
  final UnregisterPushToken _unregisterPushToken;
  final ClearUserLocalData _clearUserLocalData;

  Future<void> load() async {
    if (state.isLoggingOut) {
      return;
    }
    emit(
      SettingsState(
        status: SettingsStatus.loading,
        account: state.account,
        appInfo: state.appInfo,
        languageCode: state.languageCode,
        themeMode: state.themeMode,
      ),
    );

    final accountResult = await _getMyAccount(const NoParams());
    if (isClosed) {
      return;
    }
    final account = _valueOrNull(accountResult);
    if (account == null) {
      _emitLoadFailure(_failureOrNull(accountResult));
      return;
    }

    await _syncPendingLanguage(const NoParams());
    if (isClosed) {
      return;
    }

    final appInfoResult = await _getAppInfo(const NoParams());
    if (isClosed) {
      return;
    }
    final appInfo = _valueOrNull(appInfoResult);
    if (appInfo == null) {
      _emitLoadFailure(_failureOrNull(appInfoResult));
      return;
    }

    final languageResult = await _getLanguagePreference(const NoParams());
    if (isClosed) {
      return;
    }
    final languageCode = _valueOrNull(languageResult);
    if (languageCode == null) {
      _emitLoadFailure(_failureOrNull(languageResult));
      return;
    }

    final themeResult = await _getThemePreference(const NoParams());
    if (isClosed) {
      return;
    }
    final themeMode = _valueOrNull(themeResult);
    if (themeMode == null) {
      _emitLoadFailure(_failureOrNull(themeResult));
      return;
    }

    emit(
      state.copyWith(
        status: SettingsStatus.ready,
        account: account,
        appInfo: appInfo,
        languageCode: languageCode,
        themeMode: themeMode,
        clearFailure: true,
      ),
    );
  }

  void updateAccount(Profile account) {
    if (isClosed) {
      return;
    }
    emit(state.copyWith(account: account));
  }

  Future<void> setLanguage(String languageCode) async {
    if (state.status != SettingsStatus.ready ||
        state.isLoggingOut ||
        languageCode == state.languageCode) {
      return;
    }
    if (languageCode != 'en' && languageCode != 'ne') {
      return;
    }
    final previous = state.languageCode;
    emit(
      state.copyWith(
        languageCode: languageCode,
        clearActionFailure: true,
      ),
    );
    final result = await _setLanguage(
      SetLanguageParams(languageCode: languageCode),
    );
    if (isClosed) {
      return;
    }
    final failure = _failureOrNull(result);
    if (failure != null) {
      emit(
        state.copyWith(
          languageCode: previous,
          actionFailure: failure,
        ),
      );
    }
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    if (state.status != SettingsStatus.ready ||
        state.isLoggingOut ||
        mode == state.themeMode) {
      return;
    }
    final previous = state.themeMode;
    emit(state.copyWith(themeMode: mode, clearActionFailure: true));
    final result = await _setThemeMode(SetThemeModeParams(mode: mode));
    if (isClosed) {
      return;
    }
    final failure = _failureOrNull(result);
    if (failure != null) {
      emit(state.copyWith(themeMode: previous, actionFailure: failure));
    }
  }

  Future<void> openLink(AppLinkTarget target) async {
    if (state.isLoggingOut) {
      return;
    }
    emit(state.copyWith(clearActionFailure: true));
    final result = await _openAppLink(OpenAppLinkParams(target: target));
    if (isClosed) {
      return;
    }
    final failure = _failureOrNull(result);
    if (failure != null) {
      emit(state.copyWith(actionFailure: failure));
    }
  }

  Future<void> logout() async {
    if (state.isLoggingOut) {
      return;
    }
    emit(
      state.copyWith(
        isLoggingOut: true,
        logoutCompleted: false,
        clearActionFailure: true,
      ),
    );
    try {
      await _unregisterPushToken(const NoParams());
    } catch (_) {}
    try {
      await _clearUserLocalData(const NoParams());
    } catch (_) {}
    final result = await _signOut(const NoParams());
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(isLoggingOut: false, actionFailure: failure),
      ),
      (_) => emit(
        state.copyWith(isLoggingOut: false, logoutCompleted: true),
      ),
    );
  }

  void clearActionFailure() {
    if (state.actionFailure != null && !isClosed) {
      emit(state.copyWith(clearActionFailure: true));
    }
  }

  void _emitLoadFailure(Failure? failure) {
    emit(
      state.copyWith(
        status: SettingsStatus.failure,
        failure: failure ?? const UnknownFailure(),
      ),
    );
  }

  T? _valueOrNull<T>(Either<Failure, T> result) {
    return result.fold((_) => null, (value) => value);
  }

  Failure? _failureOrNull<T>(Either<Failure, T> result) {
    return result.fold((failure) => failure, (_) => null);
  }
}
