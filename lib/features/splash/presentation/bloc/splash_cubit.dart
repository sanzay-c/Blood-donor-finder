import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/splash/domain/entities/app_start_state.dart';
import 'package:blood_donor_finder/features/splash/domain/usecases/get_app_start_state.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Next destination decided by the splash screen.
enum AppDestination { language, onboarding, login, completeProfile, home }

/// Base state for [SplashCubit].
sealed class SplashState extends Equatable {
  const SplashState();

  @override
  List<Object?> get props => const [];
}

/// Splash is loading startup flags and/or waiting for the minimum display time.
final class SplashLoading extends SplashState {
  const SplashLoading();
}

/// Startup flags loaded and the next destination has been decided once.
final class SplashReady extends SplashState {
  const SplashReady(this.destination);

  final AppDestination destination;

  @override
  List<Object?> get props => [destination];
}

/// Startup state could not be read; the UI can offer a retry.
final class SplashFailure extends SplashState {
  const SplashFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

/// Decides the first route after the splash minimum display time.
@injectable
class SplashCubit extends Cubit<SplashState> {
  @factoryMethod
  factory SplashCubit(GetAppStartState getAppStartState) {
    return SplashCubit.withMinimumDelay(
      getAppStartState,
      const Duration(seconds: 1),
    );
  }

  SplashCubit.withMinimumDelay(
    this._getAppStartState,
    this._minimumDisplay,
  ) : super(const SplashLoading());

  final GetAppStartState _getAppStartState;
  final Duration _minimumDisplay;

  /// Loads the start state while showing the splash for at least
  /// [_minimumDisplay]. Decisions are only made once.
  Future<void> start() async {
    if (state is SplashReady) {
      return;
    }
    if (state is! SplashLoading) {
      emit(const SplashLoading());
    }

    final minimumDelay = Future<void>.delayed(_minimumDisplay);
    final result = await _getAppStartState(const NoParams());
    await minimumDelay;

    if (isClosed) {
      return;
    }

    result.fold(
      (failure) => emit(SplashFailure(failure)),
      (startState) => emit(SplashReady(_destinationFor(startState))),
    );
  }

  AppDestination _destinationFor(AppStartState state) {
    if (!state.languageChosen) {
      return AppDestination.language;
    }
    if (!state.onboardingSeen) {
      return AppDestination.onboarding;
    }
    if (!state.hasSession) {
      return AppDestination.login;
    }
    if (!state.profileComplete) {
      return AppDestination.completeProfile;
    }
    return AppDestination.home;
  }
}
