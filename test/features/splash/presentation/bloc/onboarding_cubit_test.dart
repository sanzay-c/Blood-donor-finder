import 'package:bloc_test/bloc_test.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/splash/domain/usecases/save_onboarding_seen.dart';
import 'package:blood_donor_finder/features/splash/presentation/bloc/onboarding_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockSaveOnboardingSeen extends Mock implements SaveOnboardingSeen {}

void main() {
  late MockSaveOnboardingSeen saveOnboardingSeen;

  setUpAll(() {
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    saveOnboardingSeen = MockSaveOnboardingSeen();
  });

  test('starts on the first slide', () {
    final cubit = OnboardingCubit(saveOnboardingSeen);
    expect(cubit.state.pageIndex, 0);
    expect(cubit.state.isLastPage, isFalse);
    cubit.close();
  });

  blocTest<OnboardingCubit, OnboardingState>(
    'next advances and stops at the last slide',
    build: () => OnboardingCubit(saveOnboardingSeen),
    act: (cubit) {
      cubit.next();
      cubit.next();
      cubit.next();
    },
    expect: () => const [
      OnboardingState(pageIndex: 1),
      OnboardingState(pageIndex: 2),
    ],
  );

  blocTest<OnboardingCubit, OnboardingState>(
    'previous goes back and stops at the first slide',
    build: () => OnboardingCubit(saveOnboardingSeen),
    act: (cubit) {
      cubit.next();
      cubit.next();
      cubit.previous();
      cubit.previous();
      cubit.previous();
    },
    expect: () => const [
      OnboardingState(pageIndex: 1),
      OnboardingState(pageIndex: 2),
      OnboardingState(pageIndex: 1),
      OnboardingState(pageIndex: 0),
    ],
  );

  blocTest<OnboardingCubit, OnboardingState>(
    'pageChanged clamps out-of-range indexes',
    build: () => OnboardingCubit(saveOnboardingSeen),
    act: (cubit) {
      cubit.pageChanged(99);
      cubit.pageChanged(-5);
    },
    expect: () => const [
      OnboardingState(pageIndex: 2),
      OnboardingState(pageIndex: 0),
    ],
  );

  blocTest<OnboardingCubit, OnboardingState>(
    'skip saves onboarding seen and completes',
    setUp: () {
      when(() => saveOnboardingSeen(any()))
          .thenAnswer((_) async => const Right(unit));
    },
    build: () => OnboardingCubit(saveOnboardingSeen),
    act: (cubit) => cubit.skip(),
    expect: () => const [
      OnboardingState(isSaving: true),
      OnboardingState(completed: true),
    ],
    verify: (_) {
      verify(() => saveOnboardingSeen(any())).called(1);
    },
  );

  blocTest<OnboardingCubit, OnboardingState>(
    'getStarted saves onboarding seen and completes on the last slide',
    setUp: () {
      when(() => saveOnboardingSeen(any()))
          .thenAnswer((_) async => const Right(unit));
    },
    build: () => OnboardingCubit(saveOnboardingSeen),
    act: (cubit) async {
      cubit.next();
      cubit.next();
      await cubit.getStarted();
    },
    expect: () => const [
      OnboardingState(pageIndex: 1),
      OnboardingState(pageIndex: 2),
      OnboardingState(pageIndex: 2, isSaving: true),
      OnboardingState(pageIndex: 2, completed: true),
    ],
    verify: (_) {
      verify(() => saveOnboardingSeen(any())).called(1);
    },
  );

  blocTest<OnboardingCubit, OnboardingState>(
    'emits hasError when saving onboarding seen fails',
    setUp: () {
      when(() => saveOnboardingSeen(any())).thenAnswer(
        (_) async => const Left(UnknownFailure()),
      );
    },
    build: () => OnboardingCubit(saveOnboardingSeen),
    act: (cubit) => cubit.skip(),
    expect: () => const [
      OnboardingState(isSaving: true),
      OnboardingState(hasError: true),
    ],
  );
}
