import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/repositories/profile_repository.dart';
import 'package:blood_donor_finder/features/splash/domain/entities/app_start_state.dart';
import 'package:blood_donor_finder/features/splash/domain/repositories/app_start_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Loads the persisted startup flags, session state, and profile completeness.
@injectable
class GetAppStartState implements UseCase<AppStartState, NoParams> {
  const GetAppStartState(this._repository, this._profileRepository);

  final AppStartRepository _repository;
  final ProfileRepository _profileRepository;

  @override
  Future<Either<Failure, AppStartState>> call(NoParams params) async {
    final result = await _repository.getAppStartState();
    return result.fold(
      (failure) async => Left(failure),
      (state) async {
        if (!state.hasSession) {
          return Right(state);
        }
        final profileResult = await _profileRepository.getMyProfile();
        return profileResult.fold(
          (failure) => Left(failure),
          (profile) => Right(
            AppStartState(
              languageChosen: state.languageChosen,
              onboardingSeen: state.onboardingSeen,
              hasSession: state.hasSession,
              profileComplete: profile.isComplete,
            ),
          ),
        );
      },
    );
  }
}
