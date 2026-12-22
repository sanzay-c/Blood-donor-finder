import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/request/domain/repositories/directions_launcher.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

class OpenDirectionsParams extends Equatable {
  const OpenDirectionsParams({
    required this.latitude,
    required this.longitude,
    required this.label,
  });

  final double latitude;
  final double longitude;
  final String label;

  @override
  List<Object?> get props => [latitude, longitude, label];
}

/// Opens directions for the hospital pin in the device maps app.
@injectable
class OpenDirections implements UseCase<Unit, OpenDirectionsParams> {
  const OpenDirections(this._launcher);

  final DirectionsLauncher _launcher;

  @override
  Future<Either<Failure, Unit>> call(OpenDirectionsParams params) async {
    final label = params.label.trim();
    final opened = await _launcher.launch(
      latitude: params.latitude,
      longitude: params.longitude,
      label: label,
    );
    if (!opened) {
      return const Left<Failure, Unit>(UnknownFailure('Could not open maps'));
    }
    return const Right<Failure, Unit>(unit);
  }
}
