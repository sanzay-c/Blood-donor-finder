import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/settings/domain/entities/notification_preferences.dart';
import 'package:blood_donor_finder/features/settings/domain/repositories/settings_repositories.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

final class SetPushPreferencesParams extends Equatable {
  const SetPushPreferencesParams({required this.preferences});

  final NotificationPreferences preferences;

  @override
  List<Object?> get props => [preferences];
}

@injectable
class SetPushPreferences
    implements UseCase<NotificationPreferences, SetPushPreferencesParams> {
  const SetPushPreferences(this._repository);

  final NotificationSettingsRepository _repository;

  @override
  Future<Either<Failure, NotificationPreferences>> call(
    SetPushPreferencesParams params,
  ) {
    return _repository.updatePreferences(params.preferences);
  }
}
