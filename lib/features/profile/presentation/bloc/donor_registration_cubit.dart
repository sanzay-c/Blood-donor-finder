import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/district.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/geo_point.dart';
import 'package:blood_donor_finder/features/profile/domain/repositories/location_service.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/get_current_location.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/open_settings.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/save_donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/validators/donor_validators.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

const Object _unset = Object();

/// Ordered steps of the donor registration flow.
enum DonorRegistrationStep {
  bloodGroup,
  dateOfBirth,
  location,
  district,
  lastDonation,
  consent,
}

/// State of the guided donor registration flow.
class DonorRegistrationState extends Equatable {
  const DonorRegistrationState({
    this.step = DonorRegistrationStep.bloodGroup,
    this.bloodGroup,
    this.dateOfBirth,
    this.location,
    this.district,
    this.lastDonationDate,
    this.noLastDonation = false,
    this.consent = false,
    this.isLocating = false,
    this.locationFailure,
    this.isSaving = false,
    this.savedProfile,
    this.failure,
    this.dateOfBirthErrorCode,
    this.lastDonationErrorCode,
  });

  final DonorRegistrationStep step;
  final BloodGroup? bloodGroup;
  final DateTime? dateOfBirth;
  final GeoPoint? location;
  final District? district;
  final DateTime? lastDonationDate;
  final bool noLastDonation;
  final bool consent;
  final bool isLocating;
  final Failure? locationFailure;
  final bool isSaving;
  final DonorProfile? savedProfile;
  final Failure? failure;
  final String? dateOfBirthErrorCode;
  final String? lastDonationErrorCode;

  int get stepNumber => step.index + 1;

  int get totalSteps => DonorRegistrationStep.values.length;

  bool get isLastStep => step == DonorRegistrationStep.consent;

  bool get isSaved => savedProfile != null;

  LocationFailureReason? get locationErrorReason {
    final value = locationFailure;
    return value is LocationFailure ? value.reason : null;
  }

  bool get canContinue {
    return switch (step) {
      DonorRegistrationStep.bloodGroup => bloodGroup != null,
      DonorRegistrationStep.dateOfBirth =>
        dateOfBirth != null && dateOfBirthErrorCode == null,
      DonorRegistrationStep.location => location != null,
      DonorRegistrationStep.district => district != null,
      DonorRegistrationStep.lastDonation => lastDonationErrorCode == null,
      DonorRegistrationStep.consent => false,
    };
  }

  bool get canRegister {
    return !isSaving &&
        !isLocating &&
        consent &&
        bloodGroup != null &&
        dateOfBirth != null &&
        dateOfBirthErrorCode == null &&
        location != null &&
        district != null &&
        lastDonationErrorCode == null;
  }

  DonorRegistrationState copyWith({
    DonorRegistrationStep? step,
    Object? bloodGroup = _unset,
    Object? dateOfBirth = _unset,
    Object? location = _unset,
    Object? district = _unset,
    Object? lastDonationDate = _unset,
    bool? noLastDonation,
    bool? consent,
    bool? isLocating,
    Object? locationFailure = _unset,
    bool? isSaving,
    Object? savedProfile = _unset,
    Object? failure = _unset,
    Object? dateOfBirthErrorCode = _unset,
    Object? lastDonationErrorCode = _unset,
  }) {
    return DonorRegistrationState(
      step: step ?? this.step,
      bloodGroup: identical(bloodGroup, _unset)
          ? this.bloodGroup
          : bloodGroup as BloodGroup?,
      dateOfBirth: identical(dateOfBirth, _unset)
          ? this.dateOfBirth
          : dateOfBirth as DateTime?,
      location: identical(location, _unset)
          ? this.location
          : location as GeoPoint?,
      district: identical(district, _unset)
          ? this.district
          : district as District?,
      lastDonationDate: identical(lastDonationDate, _unset)
          ? this.lastDonationDate
          : lastDonationDate as DateTime?,
      noLastDonation: noLastDonation ?? this.noLastDonation,
      consent: consent ?? this.consent,
      isLocating: isLocating ?? this.isLocating,
      locationFailure: identical(locationFailure, _unset)
          ? this.locationFailure
          : locationFailure as Failure?,
      isSaving: isSaving ?? this.isSaving,
      savedProfile: identical(savedProfile, _unset)
          ? this.savedProfile
          : savedProfile as DonorProfile?,
      failure: identical(failure, _unset) ? this.failure : failure as Failure?,
      dateOfBirthErrorCode: identical(dateOfBirthErrorCode, _unset)
          ? this.dateOfBirthErrorCode
          : dateOfBirthErrorCode as String?,
      lastDonationErrorCode: identical(lastDonationErrorCode, _unset)
          ? this.lastDonationErrorCode
          : lastDonationErrorCode as String?,
    );
  }

  @override
  List<Object?> get props => [
    step,
    bloodGroup,
    dateOfBirth,
    location,
    district,
    lastDonationDate,
    noLastDonation,
    consent,
    isLocating,
    locationFailure,
    isSaving,
    savedProfile,
    failure,
    dateOfBirthErrorCode,
    lastDonationErrorCode,
  ];
}

/// Drives the guided donor registration flow.
@injectable
class DonorRegistrationCubit extends Cubit<DonorRegistrationState> {
  DonorRegistrationCubit(
    this._getCurrentLocation,
    this._saveDonorProfile,
    this._openSettings,
  ) : super(const DonorRegistrationState());

  final GetCurrentLocation _getCurrentLocation;
  final SaveDonorProfile _saveDonorProfile;
  final OpenSettings _openSettings;

  void selectBloodGroup(BloodGroup group) {
    if (state.isSaving || state.isLocating) {
      return;
    }
    emit(state.copyWith(bloodGroup: group, failure: null));
  }

  void selectDateOfBirth(DateTime date) {
    if (state.isSaving || state.isLocating) {
      return;
    }
    emit(
      state.copyWith(
        dateOfBirth: date,
        dateOfBirthErrorCode: DonorValidators.validateDateOfBirth(date),
        failure: null,
      ),
    );
  }

  void selectDistrict(District district) {
    if (state.isSaving || state.isLocating) {
      return;
    }
    emit(state.copyWith(district: district, failure: null));
  }

  void setLastDonationDate(DateTime date) {
    if (state.isSaving || state.isLocating) {
      return;
    }
    emit(
      state.copyWith(
        lastDonationDate: date,
        noLastDonation: false,
        lastDonationErrorCode: DonorValidators.validateLastDonationDate(date),
        failure: null,
      ),
    );
  }

  void setNeverDonated(bool value) {
    if (state.isSaving || state.isLocating) {
      return;
    }
    emit(
      state.copyWith(
        noLastDonation: value,
        lastDonationDate: value ? null : state.lastDonationDate,
        lastDonationErrorCode: null,
        failure: null,
      ),
    );
  }

  void setConsent(bool value) {
    if (state.isSaving || state.isLocating) {
      return;
    }
    emit(state.copyWith(consent: value, failure: null));
  }

  void nextStep() {
    if (!state.canContinue || state.isLastStep) {
      return;
    }
    const steps = DonorRegistrationStep.values;
    emit(state.copyWith(step: steps[state.step.index + 1], failure: null));
  }

  void previousStep() {
    if (state.step.index == 0 || state.isSaving || state.isLocating) {
      return;
    }
    const steps = DonorRegistrationStep.values;
    emit(state.copyWith(step: steps[state.step.index - 1], failure: null));
  }

  Future<void> locate() async {
    if (state.isLocating || state.isSaving) {
      return;
    }
    emit(
      state.copyWith(isLocating: true, locationFailure: null, failure: null),
    );
    final result = await _getCurrentLocation(const NoParams());
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) =>
          emit(state.copyWith(isLocating: false, locationFailure: failure)),
      (resolved) => emit(
        state.copyWith(
          isLocating: false,
          location: resolved.point,
          district: resolved.district ?? state.district,
          locationFailure: null,
        ),
      ),
    );
  }

  Future<void> openSettings(LocationSettingsTarget target) async {
    final result = await _openSettings(OpenSettingsParams(target));
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(state.copyWith(locationFailure: failure)),
      (_) {},
    );
  }

  Future<void> register() async {
    if (!state.canRegister) {
      return;
    }
    final bloodGroup = state.bloodGroup;
    final dateOfBirth = state.dateOfBirth;
    final district = state.district;
    final location = state.location;
    if (bloodGroup == null ||
        dateOfBirth == null ||
        district == null ||
        location == null) {
      return;
    }

    emit(state.copyWith(isSaving: true, failure: null));
    final result = await _saveDonorProfile(
      SaveDonorProfileParams(
        bloodGroup: bloodGroup,
        dateOfBirth: dateOfBirth,
        district: district,
        latitude: location.latitude,
        longitude: location.longitude,
        isAvailable: true,
        consent: state.consent,
        lastDonationDate: state.noLastDonation ? null : state.lastDonationDate,
      ),
    );
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(state.copyWith(isSaving: false, failure: failure)),
      (profile) => emit(
        state.copyWith(isSaving: false, savedProfile: profile, failure: null),
      ),
    );
  }

  void clearFailure() {
    if (state.failure != null) {
      emit(state.copyWith(failure: null));
    }
  }

  void clearLocationFailure() {
    if (state.locationFailure != null) {
      emit(state.copyWith(locationFailure: null));
    }
  }
}
