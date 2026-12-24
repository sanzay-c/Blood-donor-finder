import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:blood_donor_finder/features/auth/domain/validators/auth_validators.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/get_my_account.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/update_my_name.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/update_my_phone.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

enum EditAccountStatus { loading, ready, savingName, savingPhone, loadFailure }

enum EditAccountField { name, phone }

const Object _unset = Object();

class EditAccountState extends Equatable {
  const EditAccountState({
    this.status = EditAccountStatus.loading,
    this.email = '',
    this.fullName = '',
    this.phoneLocal = '',
    this.fullNameErrorCode,
    this.phoneLocalErrorCode,
    this.failureCode,
    this.profile,
    this.savedField,
  });

  final EditAccountStatus status;
  final String email;
  final String fullName;
  final String phoneLocal;
  final String? fullNameErrorCode;
  final String? phoneLocalErrorCode;
  final String? failureCode;
  final Profile? profile;
  final EditAccountField? savedField;

  bool get isBusy =>
      status == EditAccountStatus.loading ||
      status == EditAccountStatus.savingName ||
      status == EditAccountStatus.savingPhone;

  bool get isSavingName => status == EditAccountStatus.savingName;
  bool get isSavingPhone => status == EditAccountStatus.savingPhone;

  EditAccountState copyWith({
    EditAccountStatus? status,
    String? email,
    String? fullName,
    String? phoneLocal,
    Object? fullNameErrorCode = _unset,
    Object? phoneLocalErrorCode = _unset,
    Object? failureCode = _unset,
    Profile? profile,
    Object? savedField = _unset,
  }) {
    return EditAccountState(
      status: status ?? this.status,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneLocal: phoneLocal ?? this.phoneLocal,
      fullNameErrorCode: identical(fullNameErrorCode, _unset)
          ? this.fullNameErrorCode
          : fullNameErrorCode as String?,
      phoneLocalErrorCode: identical(phoneLocalErrorCode, _unset)
          ? this.phoneLocalErrorCode
          : phoneLocalErrorCode as String?,
      failureCode: identical(failureCode, _unset)
          ? this.failureCode
          : failureCode as String?,
      profile: profile ?? this.profile,
      savedField: identical(savedField, _unset)
          ? this.savedField
          : savedField as EditAccountField?,
    );
  }

  @override
  List<Object?> get props => [
    status,
    email,
    fullName,
    phoneLocal,
    fullNameErrorCode,
    phoneLocalErrorCode,
    failureCode,
    profile,
    savedField,
  ];
}

@injectable
class EditAccountCubit extends Cubit<EditAccountState> {
  EditAccountCubit(
    this._getMyAccount,
    this._updateMyName,
    this._updateMyPhone,
  ) : super(const EditAccountState());

  final GetMyAccount _getMyAccount;
  final UpdateMyName _updateMyName;
  final UpdateMyPhone _updateMyPhone;

  Future<void> load() async {
    if (state.isSavingName || state.isSavingPhone) {
      return;
    }
    emit(const EditAccountState());
    final result = await _getMyAccount(const NoParams());
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        EditAccountState(
          status: EditAccountStatus.loadFailure,
          failureCode: errorCodeOf(failure),
        ),
      ),
      (profile) => emit(_readyFromProfile(profile)),
    );
  }

  Future<void> saveName(String input) async {
    if (state.status != EditAccountStatus.ready) {
      return;
    }
    final fullName = input.trim();
    final localError = AuthValidators.validateAccountName(fullName);
    if (localError != null) {
      emit(
        state.copyWith(
          fullName: fullName,
          fullNameErrorCode: localError,
          phoneLocalErrorCode: null,
          failureCode: null,
          savedField: null,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: EditAccountStatus.savingName,
        fullName: fullName,
        fullNameErrorCode: null,
        phoneLocalErrorCode: null,
        failureCode: null,
        savedField: null,
      ),
    );
    final result = await _updateMyName(UpdateMyNameParams(fullName: fullName));
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: EditAccountStatus.ready,
          fullName: state.profile?.fullName?.trim() ?? state.fullName,
          fullNameErrorCode: _isNameError(failure) ? errorCodeOf(failure) : null,
          failureCode: _isNameError(failure) ? null : errorCodeOf(failure),
        ),
      ),
      (profile) => emit(
        _readyFromProfile(
          profile,
          savedField: EditAccountField.name,
        ),
      ),
    );
  }

  Future<void> savePhone(String input) async {
    if (state.status != EditAccountStatus.ready) {
      return;
    }
    final phoneLocal = input.trim();
    final localError = AuthValidators.validateLocalPhone(phoneLocal);
    if (localError != null) {
      emit(
        state.copyWith(
          phoneLocal: phoneLocal,
          phoneLocalErrorCode: localError,
          fullNameErrorCode: null,
          failureCode: null,
          savedField: null,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: EditAccountStatus.savingPhone,
        phoneLocal: phoneLocal,
        fullNameErrorCode: null,
        phoneLocalErrorCode: null,
        failureCode: null,
        savedField: null,
      ),
    );
    final result = await _updateMyPhone(
      UpdateMyPhoneParams(phone: AuthValidators.toStoredPhone(phoneLocal)),
    );
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) {
        final code = errorCodeOf(failure);
        final isPhoneError =
            code == BackendErrorCode.phoneInvalid ||
            code == BackendErrorCode.phoneTaken;
        emit(
          state.copyWith(
            status: EditAccountStatus.ready,
            phoneLocal: _extractLocalPhone(state.profile?.phone) == ''
                ? ''
                : _extractLocalPhone(state.profile?.phone),
            phoneLocalErrorCode: isPhoneError ? code : null,
            failureCode: isPhoneError ? null : code,
          ),
        );
      },
      (profile) => emit(
        _readyFromProfile(
          profile,
          savedField: EditAccountField.phone,
        ),
      ),
    );
  }

  void clearErrors() {
    if (state.status != EditAccountStatus.ready) {
      return;
    }
    if (state.fullNameErrorCode == null &&
        state.phoneLocalErrorCode == null &&
        state.failureCode == null) {
      return;
    }
    emit(
      state.copyWith(
        fullNameErrorCode: null,
        phoneLocalErrorCode: null,
        failureCode: null,
      ),
    );
  }

  void acknowledgeSaved() {
    if (state.savedField != null) {
      emit(state.copyWith(savedField: null));
    }
  }

  EditAccountState _readyFromProfile(
    Profile profile, {
    EditAccountField? savedField,
  }) {
    return EditAccountState(
      status: EditAccountStatus.ready,
      email: profile.email?.trim() ?? '',
      fullName: profile.fullName?.trim() ?? '',
      phoneLocal: _extractLocalPhone(profile.phone),
      profile: profile,
      savedField: savedField,
    );
  }

  bool _isNameError(Failure failure) {
    final code = errorCodeOf(failure);
    return code == BackendErrorCode.nameRequired ||
        code == BackendErrorCode.nameInvalid;
  }

  String _extractLocalPhone(String? stored) {
    if (stored == null || !stored.startsWith(AuthValidators.phonePrefix)) {
      return '';
    }
    final local = stored.substring(AuthValidators.phonePrefix.length);
    return AuthValidators.validateLocalPhone(local) == null ? local : '';
  }
}
