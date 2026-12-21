import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/profile/domain/repositories/location_service.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Parameters for opening app or device location settings.
class OpenSettingsParams extends Equatable {
  const OpenSettingsParams(this.target);

  final LocationSettingsTarget target;

  @override
  List<Object?> get props => [target];
}

/// Opens the platform settings screen for location permissions/services.
@injectable
class OpenSettings implements UseCase<Unit, OpenSettingsParams> {
  const OpenSettings(this._locationService);

  final LocationService _locationService;

  @override
  Future<Either<Failure, Unit>> call(OpenSettingsParams params) {
    return _locationService.openSettings(params.target);
  }
}
