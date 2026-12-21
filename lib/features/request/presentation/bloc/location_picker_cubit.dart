import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/geo_point.dart';
import 'package:blood_donor_finder/features/profile/domain/repositories/location_service.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/open_settings.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/get_current_map_location.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

enum LocationPickerStatus {
  idle,
  locating,
  permissionDenied,
  permissionDeniedForever,
  servicesDisabled,
  unavailable,
}

class LocationPickerState extends Equatable {
  const LocationPickerState({
    this.status = LocationPickerStatus.idle,
    this.selected,
  });

  final LocationPickerStatus status;
  final GeoPoint? selected;

  bool get isLocating => status == LocationPickerStatus.locating;
  bool get hasIssue =>
      status != LocationPickerStatus.idle &&
      status != LocationPickerStatus.locating;

  LocationPickerState copyWith({
    LocationPickerStatus? status,
    Object? selected = _unset,
  }) {
    return LocationPickerState(
      status: status ?? this.status,
      selected: identical(selected, _unset)
          ? this.selected
          : selected as GeoPoint?,
    );
  }

  @override
  List<Object?> get props => [status, selected];
}

const Object _unset = Object();

@injectable
class LocationPickerCubit extends Cubit<LocationPickerState> {
  LocationPickerCubit(this._getCurrentMapLocation, this._openSettings)
    : super(const LocationPickerState());

  final GetCurrentMapLocation _getCurrentMapLocation;
  final OpenSettings _openSettings;

  void setSelected(GeoPoint point) {
    emit(state.copyWith(selected: point));
  }

  void setInitial(GeoPoint? point) {
    emit(state.copyWith(selected: point));
  }

  Future<void> locate() async {
    if (state.isLocating) {
      return;
    }
    emit(state.copyWith(status: LocationPickerStatus.locating));
    final result = await _getCurrentMapLocation(const NoParams());
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: switch (failure) {
            LocationFailure(reason: LocationFailureReason.servicesDisabled) =>
              LocationPickerStatus.servicesDisabled,
            LocationFailure(
              reason: LocationFailureReason.permissionDeniedForever,
            ) =>
              LocationPickerStatus.permissionDeniedForever,
            LocationFailure(reason: LocationFailureReason.permissionDenied) =>
              LocationPickerStatus.permissionDenied,
            _ => LocationPickerStatus.unavailable,
          },
        ),
      ),
      (point) => emit(
        state.copyWith(status: LocationPickerStatus.idle, selected: point),
      ),
    );
  }

  Future<void> openSettings(LocationSettingsTarget target) async {
    await _openSettings(OpenSettingsParams(target));
  }
}
