import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/profile/domain/constants/nepal_districts.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/district.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/geo_point.dart';
import 'package:blood_donor_finder/features/profile/domain/repositories/location_service.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/get_current_location.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/get_my_donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/open_settings.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/save_donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/validators/donor_validators.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

const Object _unset = Object();

/// Load/save status for [EditDonorProfileCubit].
enum EditDonorProfileStatus { loading, ready, saving, saved, loadFailure }

/// State of the donor profile edit form.
class EditDonorProfileState extends Equatable {
  const EditDonorProfileState({
    this.status = EditDonorProfileStatus.loading,
    this.profile,
    this.bloodGroup,
    this.dateOfBirth,
    this.district,
    this.location,
    this.lastDonationDate,
    this.noLastDonation = false,
    this.isAvailable = true,
    this.isLocating = false,
    this.locationFailure,
    this.dateOfBirthErrorCode,
    this.lastDonationErrorCode,
    this.failure,
    this.notFound = false,
  });

  final EditDonorProfileStatus status;
  final DonorProfile? profile;
  final BloodGroup? bloodGroup;
  final DateTime? dateOfBirth;
  final District? district;
  final GeoPoint? location;
  final DateTime? lastDonationDate;
  final bool noLastDonation;
  final bool isAvailable;
  final bool isLocating;
  final Failure? locationFailure;
  final String? dateOfBirthErrorCode;
  final String? lastDonationErrorCode;
  final Failure? failure;
  final bool notFound;

  LocationFailureReason? get locationErrorReason {
    final value = locationFailure;
    return value is LocationFailure ? value.reason : null;
  }

  bool get isBusy => status == EditDonorProfileStatus.saving || isLocating;

  bool get canSave {
    return status == EditDonorProfileStatus.ready &&
        !isLocating &&
        bloodGroup != null &&
        dateOfBirth != null &&
        dateOfBirthErrorCode == null &&
        district != null &&
        location != null &&
        lastDonationErrorCode == null;
  }

  EditDonorProfileState copyWith({
    EditDonorProfileStatus? status,
    Object? profile = _unset,
    Object? bloodGroup = _unset,
    Object? dateOfBirth = _unset,
    Object? district = _unset,
    Object? location = _unset,
    Object? lastDonationDate = _unset,
    bool? noLastDonation,
    bool? isAvailable,
    bool? isLocating,
    Object? locationFailure = _unset,
    Object? dateOfBirthErrorCode = _unset,
    Object? lastDonationErrorCode = _unset,
    Object? failure = _unset,
    bool? notFound,
  }) {
    return EditDonorProfileState(
      status: status ?? this.status,
      profile: identical(profile, _unset)
          ? this.profile
          : profile as DonorProfile?,
      bloodGroup: identical(bloodGroup, _unset)
          ? this.bloodGroup
          : bloodGroup as BloodGroup?,
      dateOfBirth: identical(dateOfBirth, _unset)
          ? this.dateOfBirth
          : dateOfBirth as DateTime?,
      district: identical(district, _unset)
          ? this.district
          : district as District?,
      location: identical(location, _unset)
          ? this.location
          : location as GeoPoint?,
      lastDonationDate: identical(lastDonationDate, _unset)
          ? this.lastDonationDate
          : lastDonationDate as DateTime?,
      noLastDonation: noLastDonation ?? this.noLastDonation,
      isAvailable: isAvailable ?? this.isAvailable,
      isLocating: isLocating ?? this.isLocating,
      locationFailure: identical(locationFailure, _unset)
          ? this.locationFailure
          : locationFailure as Failure?,
      dateOfBirthErrorCode: identical(dateOfBirthErrorCode, _unset)
          ? this.dateOfBirthErrorCode
          : dateOfBirthErrorCode as String?,
      lastDonationErrorCode: identical(lastDonationErrorCode, _unset)
          ? this.lastDonationErrorCode
          : lastDonationErrorCode as String?,
      failure: identical(failure, _unset) ? this.failure : failure as Failure?,
      notFound: notFound ?? this.notFound,
    );
  }

  @override
  List<Object?> get props => [
    status,
    profile,
    bloodGroup,
    dateOfBirth,
    district,
    location,
    lastDonationDate,
    noLastDonation,
    isAvailable,
    isLocating,
    locationFailure,
    dateOfBirthErrorCode,
    lastDonationErrorCode,
    failure,
    notFound,
  ];
}

/// Loads a donor profile for editing and saves the updated form.
@injectable
class EditDonorProfileCubit extends Cubit<EditDonorProfileState> {
  EditDonorProfileCubit(
    this._getMyDonorProfile,
    this._saveDonorProfile,
    this._getCurrentLocation,
    this._openSettings,
  ) : super(const EditDonorProfileState());

  final GetMyDonorProfile _getMyDonorProfile;
  final SaveDonorProfile _saveDonorProfile;
  final GetCurrentLocation _getCurrentLocation;
  final OpenSettings _openSettings;

  Future<void> load() async {
    emit(const EditDonorProfileState(status: EditDonorProfileStatus.loading));
    final result = await _getMyDonorProfile(const NoParams());
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        EditDonorProfileState(
          status: EditDonorProfileStatus.loadFailure,
          failure: failure,
        ),
      ),
      (profile) {
        if (profile == null) {
          emit(
            const EditDonorProfileState(
              status: EditDonorProfileStatus.loadFailure,
              failure: UnknownFailure('Donor profile not found'),
              notFound: true,
            ),
          );
          return;
        }
        emit(
          EditDonorProfileState(
            status: EditDonorProfileStatus.ready,
            profile: profile,
            bloodGroup: profile.bloodGroup,
            dateOfBirth: profile.dateOfBirth,
            district:
                findDistrictByName(profile.district) ??
                District(en: profile.district, ne: profile.district),
            location: profile.hasLocation
                ? GeoPoint(
                    latitude: profile.latitude!,
                    longitude: profile.longitude!,
                  )
                : null,
            lastDonationDate: profile.lastDonationDate,
            noLastDonation: profile.lastDonationDate == null,
            isAvailable: profile.isAvailable,
          ),
        );
      },
    );
  }

  void selectBloodGroup(BloodGroup group) {
    if (state.isBusy) {
      return;
    }
    emit(state.copyWith(bloodGroup: group, failure: null));
  }

  void selectDateOfBirth(DateTime date) {
    if (state.isBusy) {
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
    if (state.isBusy) {
      return;
    }
    emit(state.copyWith(district: district, failure: null));
  }

  void setLastDonationDate(DateTime date) {
    if (state.isBusy) {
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
    if (state.isBusy) {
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

  void setAvailable(bool value) {
    if (state.isBusy) {
      return;
    }
    emit(state.copyWith(isAvailable: value, failure: null));
  }

  Future<void> updateLocation() async {
    if (state.isBusy || state.status != EditDonorProfileStatus.ready) {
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

  Future<void> save() async {
    if (state.status != EditDonorProfileStatus.ready || state.isLocating) {
      return;
    }
    if (!state.canSave) {
      final code = _missingFieldCode();
      if (code == null) {
        return;
      }
      emit(
        state.copyWith(
          failure: ValidationFailure('Invalid donor profile', code),
        ),
      );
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

    emit(state.copyWith(status: EditDonorProfileStatus.saving, failure: null));
    final result = await _saveDonorProfile(
      SaveDonorProfileParams(
        bloodGroup: bloodGroup,
        dateOfBirth: dateOfBirth,
        district: district,
        latitude: location.latitude,
        longitude: location.longitude,
        isAvailable: state.isAvailable,
        consent: false,
        lastDonationDate: state.noLastDonation ? null : state.lastDonationDate,
      ),
    );
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(status: EditDonorProfileStatus.ready, failure: failure),
      ),
      (profile) => emit(
        state.copyWith(
          status: EditDonorProfileStatus.saved,
          profile: profile,
          failure: null,
        ),
      ),
    );
  }

  String? _missingFieldCode() {
    if (state.bloodGroup == null) {
      return BackendErrorCode.bloodGroupRequired;
    }
    if (state.dateOfBirth == null) {
      return BackendErrorCode.dateOfBirthRequired;
    }
    if (state.dateOfBirthErrorCode != null) {
      return state.dateOfBirthErrorCode;
    }
    if (state.district == null) {
      return BackendErrorCode.districtRequired;
    }
    if (state.location == null) {
      return BackendErrorCode.locationRequired;
    }
    if (state.lastDonationErrorCode != null) {
      return state.lastDonationErrorCode;
    }
    return null;
  }

  void clearFailure() {
    if (state.failure != null) {
      emit(state.copyWith(failure: null));
    }
  }
}
