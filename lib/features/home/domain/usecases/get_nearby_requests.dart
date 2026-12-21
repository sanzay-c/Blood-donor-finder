import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/home/domain/entities/nearby_request.dart';
import 'package:blood_donor_finder/features/home/domain/repositories/home_repository.dart';
import 'package:blood_donor_finder/features/profile/domain/validators/donor_validators.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Parameters for loading requests near a coordinate and radius.
class GetNearbyRequestsParams extends Equatable {
  const GetNearbyRequestsParams({
    required this.latitude,
    required this.longitude,
    required this.radiusKm,
  });

  final double latitude;
  final double longitude;
  final int radiusKm;

  @override
  List<Object?> get props => [latitude, longitude, radiusKm];
}

/// Loads up to 50 open requests near the provided point (never own requests).
@injectable
class GetNearbyRequests
    implements UseCase<List<NearbyRequest>, GetNearbyRequestsParams> {
  const GetNearbyRequests(this._repository);

  final HomeRepository _repository;

  @override
  Future<Either<Failure, List<NearbyRequest>>> call(
    GetNearbyRequestsParams params,
  ) async {
    if (!DonorValidators.isValidCoordinate(
      params.latitude,
      params.longitude,
    )) {
      return const Left<Failure, List<NearbyRequest>>(
        ValidationFailure(
          'Invalid coordinates',
          BackendErrorCode.invalidLocation,
        ),
      );
    }
    if (params.radiusKm < 1 || params.radiusKm > 50) {
      return const Left<Failure, List<NearbyRequest>>(
        ValidationFailure('Invalid radius', BackendErrorCode.invalidLocation),
      );
    }
    return _repository.getNearbyRequests(
      latitude: params.latitude,
      longitude: params.longitude,
      radiusKm: params.radiusKm,
    );
  }
}
