import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/get_my_donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/set_availability.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

const Object _unset = Object();

/// Load status for [DonorProfileCubit].
enum DonorProfileStatus { initial, loading, loaded, failure }

/// State of the donor profile screen.
class DonorProfileState extends Equatable {
  const DonorProfileState({
    this.status = DonorProfileStatus.initial,
    this.profile,
    this.failure,
    this.isSavingAvailability = false,
    this.availabilityFailure,
  });

  final DonorProfileStatus status;
  final DonorProfile? profile;
  final Failure? failure;
  final bool isSavingAvailability;
  final Failure? availabilityFailure;

  bool get hasProfile => profile != null;

  DonorProfileState copyWith({
    DonorProfileStatus? status,
    Object? profile = _unset,
    Object? failure = _unset,
    bool? isSavingAvailability,
    Object? availabilityFailure = _unset,
  }) {
    return DonorProfileState(
      status: status ?? this.status,
      profile: identical(profile, _unset)
          ? this.profile
          : profile as DonorProfile?,
      failure: identical(failure, _unset) ? this.failure : failure as Failure?,
      isSavingAvailability: isSavingAvailability ?? this.isSavingAvailability,
      availabilityFailure: identical(availabilityFailure, _unset)
          ? this.availabilityFailure
          : availabilityFailure as Failure?,
    );
  }

  @override
  List<Object?> get props => [
    status,
    profile,
    failure,
    isSavingAvailability,
    availabilityFailure,
  ];
}

/// Loads the donor profile and saves availability changes immediately.
@injectable
class DonorProfileCubit extends Cubit<DonorProfileState> {
  DonorProfileCubit(this._getMyDonorProfile, this._setAvailability)
    : super(const DonorProfileState());

  final GetMyDonorProfile _getMyDonorProfile;
  final SetAvailability _setAvailability;

  Future<void> load() async {
    emit(const DonorProfileState(status: DonorProfileStatus.loading));
    final result = await _getMyDonorProfile(const NoParams());
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        DonorProfileState(status: DonorProfileStatus.failure, failure: failure),
      ),
      (profile) => emit(
        DonorProfileState(status: DonorProfileStatus.loaded, profile: profile),
      ),
    );
  }

  Future<void> setAvailability(bool isAvailable) async {
    final profile = state.profile;
    if (profile == null ||
        state.status != DonorProfileStatus.loaded ||
        state.isSavingAvailability) {
      return;
    }
    emit(
      state.copyWith(
        isSavingAvailability: true,
        profile: profile.copyWith(isAvailable: isAvailable),
        availabilityFailure: null,
      ),
    );
    final result = await _setAvailability(
      SetAvailabilityParams(profile: profile, isAvailable: isAvailable),
    );
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          isSavingAvailability: false,
          profile: profile,
          availabilityFailure: failure,
        ),
      ),
      (saved) => emit(
        state.copyWith(
          isSavingAvailability: false,
          profile: saved,
          availabilityFailure: null,
        ),
      ),
    );
  }

  void clearAvailabilityFailure() {
    if (state.availabilityFailure != null) {
      emit(state.copyWith(availabilityFailure: null));
    }
  }
}
