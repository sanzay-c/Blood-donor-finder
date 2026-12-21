import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/request/domain/repositories/request_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

class SaveRecentHospitalParams extends Equatable {
  const SaveRecentHospitalParams(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

@injectable
class SaveRecentHospital implements UseCase<Unit, SaveRecentHospitalParams> {
  const SaveRecentHospital(this._repository);

  final RecentHospitalsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(SaveRecentHospitalParams params) {
    return _repository.saveRecentHospital(params.name);
  }
}
