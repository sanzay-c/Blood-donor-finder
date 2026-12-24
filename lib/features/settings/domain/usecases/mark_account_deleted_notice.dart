import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/settings/domain/repositories/settings_repositories.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@injectable
class MarkAccountDeletedNotice {
  const MarkAccountDeletedNotice(this._repository);

  final AccountDeletedNoticeRepository _repository;

  Future<Either<Failure, Unit>> call() {
    return _repository.markAccountDeleted();
  }
}
