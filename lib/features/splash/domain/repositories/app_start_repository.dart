import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/splash/domain/entities/app_start_state.dart';
import 'package:fpdart/fpdart.dart';

/// Contract for reading and persisting the startup flow flags.
abstract interface class AppStartRepository {
  Future<Either<Failure, AppStartState>> getAppStartState();

  Future<Either<Failure, Unit>> saveLanguageChosen();

  Future<Either<Failure, Unit>> saveOnboardingSeen();
}
