import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:blood_donor_finder/features/auth/domain/repositories/profile_repository.dart';
import 'package:blood_donor_finder/features/settings/domain/entities/notification_preferences.dart';
import 'package:blood_donor_finder/features/settings/domain/repositories/settings_repositories.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: NotificationSettingsRepository)
class NotificationSettingsRepositoryImpl
    implements NotificationSettingsRepository {
  const NotificationSettingsRepositoryImpl(this._profiles);

  final ProfileRepository _profiles;

  @override
  Future<Either<Failure, NotificationPreferences>> getPreferences() async {
    return _fromProfile(await _profiles.getMyProfile());
  }

  @override
  Future<Either<Failure, NotificationPreferences>> updatePreferences(
    NotificationPreferences preferences,
  ) async {
    return _fromProfile(
      await _profiles.updatePushPreferences(
        pushRequests: preferences.pushRequests,
        pushUpdates: preferences.pushUpdates,
      ),
    );
  }

  Either<Failure, NotificationPreferences> _fromProfile(
    Either<Failure, Profile> result,
  ) {
    return result.fold(
      Left.new,
      (profile) => Right(
        NotificationPreferences(
          pushRequests: profile.pushRequests,
          pushUpdates: profile.pushUpdates,
        ),
      ),
    );
  }
}
