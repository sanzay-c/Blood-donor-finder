import 'package:bloc_test/bloc_test.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/splash/domain/entities/app_start_state.dart';
import 'package:blood_donor_finder/features/splash/domain/usecases/get_app_start_state.dart';
import 'package:blood_donor_finder/features/splash/presentation/bloc/splash_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetAppStartState extends Mock implements GetAppStartState {}

void main() {
  late MockGetAppStartState getAppStartState;

  setUpAll(() {
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    getAppStartState = MockGetAppStartState();
  });

  void stub(AppStartState state) {
    when(() => getAppStartState(any())).thenAnswer((_) async => Right(state));
  }

  SplashCubit buildCubit() =>
      SplashCubit.withMinimumDelay(getAppStartState, Duration.zero);

  group('SplashCubit routing', () {
    blocTest<SplashCubit, SplashState>(
      'routes to language when language is not chosen',
      setUp: () => stub(
        const AppStartState(
          languageChosen: false,
          onboardingSeen: false,
          hasSession: false,
        ),
      ),
      build: buildCubit,
      act: (cubit) => cubit.start(),
      expect: () => const [SplashReady(AppDestination.language)],
    );

    blocTest<SplashCubit, SplashState>(
      'routes to onboarding when language chosen but onboarding not seen',
      setUp: () => stub(
        const AppStartState(
          languageChosen: true,
          onboardingSeen: false,
          hasSession: false,
        ),
      ),
      build: buildCubit,
      act: (cubit) => cubit.start(),
      expect: () => const [SplashReady(AppDestination.onboarding)],
    );

    blocTest<SplashCubit, SplashState>(
      'routes to login when language and onboarding done but no session',
      setUp: () => stub(
        const AppStartState(
          languageChosen: true,
          onboardingSeen: true,
          hasSession: false,
        ),
      ),
      build: buildCubit,
      act: (cubit) => cubit.start(),
      expect: () => const [SplashReady(AppDestination.login)],
    );

    blocTest<SplashCubit, SplashState>(
      'routes to complete profile when the signed-in profile is incomplete',
      setUp: () => stub(
        const AppStartState(
          languageChosen: true,
          onboardingSeen: true,
          hasSession: true,
        ),
      ),
      build: buildCubit,
      act: (cubit) => cubit.start(),
      expect: () => const [SplashReady(AppDestination.completeProfile)],
    );

    blocTest<SplashCubit, SplashState>(
      'routes to home when language, onboarding, session and profile are ready',
      setUp: () => stub(
        const AppStartState(
          languageChosen: true,
          onboardingSeen: true,
          hasSession: true,
          profileComplete: true,
        ),
      ),
      build: buildCubit,
      act: (cubit) => cubit.start(),
      expect: () => const [SplashReady(AppDestination.home)],
    );
  });

  group('SplashCubit edge cases', () {
    blocTest<SplashCubit, SplashState>(
      'emits SplashFailure when startup state can not be loaded',
      setUp: () {
        when(
          () => getAppStartState(any()),
        ).thenAnswer((_) async => const Left(UnknownFailure()));
      },
      build: buildCubit,
      act: (cubit) => cubit.start(),
      expect: () => const [SplashFailure(UnknownFailure())],
    );

    blocTest<SplashCubit, SplashState>(
      'decides the destination only once',
      setUp: () => stub(
        const AppStartState(
          languageChosen: true,
          onboardingSeen: true,
          hasSession: true,
          profileComplete: true,
        ),
      ),
      build: buildCubit,
      act: (cubit) async {
        await cubit.start();
        await cubit.start();
      },
      expect: () => const [SplashReady(AppDestination.home)],
      verify: (_) {
        verify(() => getAppStartState(any())).called(1);
      },
    );

    blocTest<SplashCubit, SplashState>(
      'waits for the minimum display duration',
      setUp: () => stub(
        const AppStartState(
          languageChosen: false,
          onboardingSeen: false,
          hasSession: false,
        ),
      ),
      build: () => SplashCubit.withMinimumDelay(
        getAppStartState,
        const Duration(milliseconds: 50),
      ),
      act: (cubit) => cubit.start(),
      wait: const Duration(milliseconds: 80),
      expect: () => const [SplashReady(AppDestination.language)],
    );
  });
}
