import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/settings/domain/entities/notification_preferences.dart';
import 'package:blood_donor_finder/features/settings/domain/repositories/settings_repositories.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetNotificationPreferences
    implements UseCase<NotificationPreferences, NoParams> {
  const GetNotificationPreferences(this._repository);

  final NotificationSettingsRepository _repository;

  @override
  Future<Either<Failure, NotificationPreferences>> call(NoParams params) {
    return _repository.getPreferences();
  }
}
