import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/get_my_profile.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/save_my_profile.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/update_password.dart';
import 'package:blood_donor_finder/features/auth/domain/validators/auth_validators.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Lifecycle status of the complete-profile form.
enum ProfileCompletionStatus { loading, ready, saving, saved, loadFailure }

/// State for loading, validating, and saving the core profile fields.
class ProfileCompletionState extends Equatable {
  const ProfileCompletionState({
    this.status = ProfileCompletionStatus.loading,
    this.fullName = '',
    this.phoneLocal = '',
    this.fullNameErrorCode,
    this.phoneLocalErrorCode,
    this.passwordErrorCode,
    this.confirmPasswordErrorCode,
    this.failureCode,
    this.profile,
  });

  final ProfileCompletionStatus status;
  final String fullName;
  final String phoneLocal;
  final String? fullNameErrorCode;
  final String? phoneLocalErrorCode;
  final String? passwordErrorCode;
  final String? confirmPasswordErrorCode;
  final String? failureCode;
  final Profile? profile;

  bool get isLoading => status == ProfileCompletionStatus.loading;
  bool get isSaving => status == ProfileCompletionStatus.saving;
  bool get isLoadFailure => status == ProfileCompletionStatus.loadFailure;
  bool get isSaved => status == ProfileCompletionStatus.saved;

  @override
  List<Object?> get props => [
    status,
    fullName,
    phoneLocal,
    fullNameErrorCode,
    phoneLocalErrorCode,
    passwordErrorCode,
    confirmPasswordErrorCode,
    failureCode,
    profile,
  ];
}

/// Loads the existing profile and saves the completed name/phone fields.
@injectable
class ProfileCompletionCubit extends Cubit<ProfileCompletionState> {
  ProfileCompletionCubit(
    this._getMyProfile,
    this._saveMyProfile,
    this._updatePassword,
  ) : super(const ProfileCompletionState());

  final GetMyProfile _getMyProfile;
  final SaveMyProfile _saveMyProfile;
  final UpdatePassword _updatePassword;

  /// Loads the current profile to prefill fields and show loading/error states.
  Future<void> load() async {
    if (state.isSaving) {
      return;
    }
    final current = state;
    emit(
      ProfileCompletionState(
        status: ProfileCompletionStatus.loading,
        fullName: current.fullName,
        phoneLocal: current.phoneLocal,
      ),
    );

    final result = await _getMyProfile(const NoParams());
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        ProfileCompletionState(
          status: ProfileCompletionStatus.loadFailure,
          failureCode: errorCodeOf(failure),
        ),
      ),
      (profile) => emit(
        ProfileCompletionState(
          status: ProfileCompletionStatus.ready,
          fullName: profile.fullName?.trim() ?? '',
          phoneLocal: _extractLocalPhone(profile.phone),
          profile: profile,
        ),
      ),
    );
  }

  /// Validates and saves the profile. The phone is stored as `+9779XXXXXXXXX`.
  Future<void> save({
    required String fullNameInput,
    required String phoneInput,
    String passwordInput = '',
    String confirmationInput = '',
    bool setPassword = false,
  }) async {
    if (state.isSaving) {
      return;
    }
    final fullName = fullNameInput.trim();
    final phoneLocal = phoneInput.trim();
    final nameError = AuthValidators.validateFullName(fullName);
    final phoneError = AuthValidators.validateLocalPhone(phoneLocal);
    final passwordError = setPassword
        ? AuthValidators.validatePassword(passwordInput)
        : null;
    final confirmationError = setPassword
        ? AuthValidators.validatePasswordConfirmation(
            passwordInput,
            confirmationInput,
          )
        : null;

    if (nameError != null ||
        phoneError != null ||
        passwordError != null ||
        confirmationError != null) {
      emit(
        ProfileCompletionState(
          status: ProfileCompletionStatus.ready,
          fullName: fullName,
          phoneLocal: phoneLocal,
          fullNameErrorCode: nameError,
          phoneLocalErrorCode: phoneError,
          passwordErrorCode: passwordError,
          confirmPasswordErrorCode: confirmationError,
          profile: state.profile,
        ),
      );
      return;
    }

    emit(
      ProfileCompletionState(
        status: ProfileCompletionStatus.saving,
        fullName: fullName,
        phoneLocal: phoneLocal,
        profile: state.profile,
      ),
    );

    if (setPassword) {
      final passwordResult = await _updatePassword(
        UpdatePasswordParams(password: passwordInput),
      );
      if (isClosed) {
        return;
      }
      final passwordFailure = passwordResult.fold(
        (failure) => errorCodeOf(failure),
        (_) => null,
      );
      if (passwordFailure != null) {
        emit(
          ProfileCompletionState(
            status: ProfileCompletionStatus.ready,
            fullName: fullName,
            phoneLocal: phoneLocal,
            failureCode: passwordFailure,
            profile: state.profile,
          ),
        );
        return;
      }
    }

    final result = await _saveMyProfile(
      SaveMyProfileParams(
        fullName: fullName,
        phone: AuthValidators.toStoredPhone(phoneLocal),
      ),
    );
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        ProfileCompletionState(
          status: ProfileCompletionStatus.ready,
          fullName: fullName,
          phoneLocal: phoneLocal,
          failureCode: errorCodeOf(failure),
          profile: state.profile,
        ),
      ),
      (profile) => emit(
        ProfileCompletionState(
          status: ProfileCompletionStatus.saved,
          fullName: profile.fullName?.trim() ?? fullName,
          phoneLocal: _extractLocalPhone(profile.phone),
          profile: profile,
        ),
      ),
    );
  }

  /// Clears inline errors as the user edits either field.
  void clearErrors() {
    if (state.status != ProfileCompletionStatus.ready) {
      return;
    }
    if (state.fullNameErrorCode == null &&
        state.phoneLocalErrorCode == null &&
        state.passwordErrorCode == null &&
        state.confirmPasswordErrorCode == null &&
        state.failureCode == null) {
      return;
    }
    emit(
      ProfileCompletionState(
        status: ProfileCompletionStatus.ready,
        fullName: state.fullName,
        phoneLocal: state.phoneLocal,
        profile: state.profile,
      ),
    );
  }

  String _extractLocalPhone(String? stored) {
    if (stored == null || !stored.startsWith(AuthValidators.phonePrefix)) {
      return '';
    }
    final local = stored.substring(AuthValidators.phonePrefix.length);
    return AuthValidators.validateLocalPhone(local) == null ? local : '';
  }
}
