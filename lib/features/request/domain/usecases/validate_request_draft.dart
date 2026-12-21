import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_draft_validation.dart';
import 'package:blood_donor_finder/features/request/domain/validators/request_validators.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

class ValidateRequestDraftParams extends Equatable {
  const ValidateRequestDraftParams({required this.draft, required this.now});

  final NewRequestDraft draft;
  final DateTime now;

  @override
  List<Object?> get props => [draft, now];
}

@injectable
class ValidateRequestDraft
    implements UseCase<RequestDraftValidation, ValidateRequestDraftParams> {
  const ValidateRequestDraft();

  @override
  Future<Either<Failure, RequestDraftValidation>> call(
    ValidateRequestDraftParams params,
  ) async {
    return Right(RequestValidators.validate(params.draft, now: params.now));
  }
}
