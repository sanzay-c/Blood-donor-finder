import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/notifications/domain/repositories/notification_repositories.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@injectable
class UnregisterPushToken implements UseCase<Unit, NoParams> {
  const UnregisterPushToken(this._repository);

  final PushTokenRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) {
    return _repository.unregisterCurrentDevice();
  }
}

@injectable
class DeleteLocalPushToken implements UseCase<Unit, NoParams> {
  const DeleteLocalPushToken(this._repository);

  final PushTokenRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) {
    return _repository.deleteLocalToken();
  }
}
