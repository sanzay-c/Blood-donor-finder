import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/request/domain/repositories/request_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetRecentHospitals implements UseCase<List<String>, NoParams> {
  const GetRecentHospitals(this._repository);

  final RecentHospitalsRepository _repository;

  @override
  Future<Either<Failure, List<String>>> call(NoParams params) {
    return _repository.getRecentHospitals();
  }
}
