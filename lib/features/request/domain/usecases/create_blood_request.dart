import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';
import 'package:blood_donor_finder/features/request/domain/repositories/request_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

class CreateBloodRequestParams extends Equatable {
  const CreateBloodRequestParams(this.draft);

  final NewRequestDraft draft;

  @override
  List<Object?> get props => [draft];
}

@injectable
class CreateBloodRequest implements UseCase<String, CreateBloodRequestParams> {
  const CreateBloodRequest(this._repository);

  final RequestRepository _repository;

  @override
  Future<Either<Failure, String>> call(CreateBloodRequestParams params) {
    return _repository.createBloodRequest(params.draft);
  }
}
