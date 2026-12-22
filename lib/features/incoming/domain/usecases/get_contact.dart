import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/contact_info.dart';
import 'package:blood_donor_finder/features/incoming/domain/repositories/incoming_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Loads the other participant's contact only when the backend allows it.
@injectable
class GetContact implements UseCase<ContactInfo, String> {
  const GetContact(this._repository);

  final IncomingRepository _repository;

  @override
  Future<Either<Failure, ContactInfo>> call(String matchId) {
    final id = matchId.trim();
    if (id.isEmpty) {
      return Future.value(
        const Left<Failure, ContactInfo>(
          ServerFailure(
            code: BackendErrorCode.matchNotFound,
            message: 'Match not found',
          ),
        ),
      );
    }
    return _repository.getContact(id);
  }
}
