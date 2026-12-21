import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:blood_donor_finder/features/auth/domain/repositories/profile_repository.dart';
import 'package:blood_donor_finder/features/splash/domain/entities/app_start_state.dart';
import 'package:blood_donor_finder/features/splash/domain/repositories/app_start_repository.dart';
import 'package:blood_donor_finder/features/splash/domain/usecases/get_app_start_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockAppStartRepository extends Mock implements AppStartRepository {}

class MockProfileRepository extends Mock implements ProfileRepository {}

void main() {
  late MockAppStartRepository repository;
  late MockProfileRepository profileRepository;
  late GetAppStartState useCase;

  const startState = AppStartState(
    languageChosen: true,
    onboardingSeen: true,
    hasSession: true,
  );
  const completeProfile = Profile(
    id: 'user-1',
    email: 'donor@example.com',
    fullName: 'Asha Rai',
    phone: '+9779812345678',
  );
  const incompleteProfile = Profile(id: 'user-1', email: 'donor@example.com');

  setUp(() {
    repository = MockAppStartRepository();
    profileRepository = MockProfileRepository();
    useCase = GetAppStartState(repository, profileRepository);
  });

  test('skips the profile lookup when there is no session', () async {
    when(() => repository.getAppStartState()).thenAnswer(
      (_) async => const Right(
        AppStartState(
          languageChosen: true,
          onboardingSeen: true,
          hasSession: false,
        ),
      ),
    );

    final result = await useCase(const NoParams());

    final value = result.fold<AppStartState?>((_) => null, (state) => state);
    expect(
      value,
      const AppStartState(
        languageChosen: true,
        onboardingSeen: true,
        hasSession: false,
      ),
    );
    verifyNever(() => profileRepository.getMyProfile());
  });

  test('marks the profile complete when name and phone are present', () async {
    when(
      () => repository.getAppStartState(),
    ).thenAnswer((_) async => const Right(startState));
    when(
      () => profileRepository.getMyProfile(),
    ).thenAnswer((_) async => const Right(completeProfile));

    final result = await useCase(const NoParams());

    final value = result.fold<AppStartState?>((_) => null, (state) => state);
    expect(
      value,
      const AppStartState(
        languageChosen: true,
        onboardingSeen: true,
        hasSession: true,
        profileComplete: true,
      ),
    );
    verify(() => profileRepository.getMyProfile()).called(1);
  });

  test('leaves the profile incomplete when name or phone is missing', () async {
    when(
      () => repository.getAppStartState(),
    ).thenAnswer((_) async => const Right(startState));
    when(
      () => profileRepository.getMyProfile(),
    ).thenAnswer((_) async => const Right(incompleteProfile));

    final result = await useCase(const NoParams());

    final value = result.fold<AppStartState?>((_) => null, (state) => state);
    expect(value?.profileComplete, isFalse);
  });

  test('propagates a profile lookup failure', () async {
    const failure = NetworkFailure();
    when(
      () => repository.getAppStartState(),
    ).thenAnswer((_) async => const Right(startState));
    when(
      () => profileRepository.getMyProfile(),
    ).thenAnswer((_) async => const Left(failure));

    final result = await useCase(const NoParams());

    final error = result.fold<Failure?>((failure) => failure, (_) => null);
    expect(error, failure);
  });

  test('propagates an app start failure without loading the profile', () async {
    const failure = UnknownFailure();
    when(
      () => repository.getAppStartState(),
    ).thenAnswer((_) async => const Left(failure));

    final result = await useCase(const NoParams());

    final error = result.fold<Failure?>((failure) => failure, (_) => null);
    expect(error, failure);
    verifyNever(() => profileRepository.getMyProfile());
  });
}
