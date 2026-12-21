import 'package:bloc_test/bloc_test.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/splash/domain/usecases/save_language_chosen.dart';
import 'package:blood_donor_finder/features/splash/presentation/bloc/language_choice_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockSaveLanguageChosen extends Mock implements SaveLanguageChosen {}

void main() {
  late MockSaveLanguageChosen saveLanguageChosen;

  setUpAll(() {
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    saveLanguageChosen = MockSaveLanguageChosen();
  });

  blocTest<LanguageChoiceCubit, LanguageChoiceState>(
    'save emits Saving then Saved on success',
    setUp: () {
      when(() => saveLanguageChosen(any()))
          .thenAnswer((_) async => const Right(unit));
    },
    build: () => LanguageChoiceCubit(saveLanguageChosen),
    act: (cubit) => cubit.save(),
    expect: () => const [
      LanguageChoiceSaving(),
      LanguageChoiceSaved(),
    ],
    verify: (_) {
      verify(() => saveLanguageChosen(any())).called(1);
    },
  );

  blocTest<LanguageChoiceCubit, LanguageChoiceState>(
    'save emits Saving then Failure when saving fails',
    setUp: () {
      when(() => saveLanguageChosen(any())).thenAnswer(
        (_) async => const Left(UnknownFailure()),
      );
    },
    build: () => LanguageChoiceCubit(saveLanguageChosen),
    act: (cubit) => cubit.save(),
    expect: () => const [
      LanguageChoiceSaving(),
      LanguageChoiceFailure(UnknownFailure()),
    ],
  );

  blocTest<LanguageChoiceCubit, LanguageChoiceState>(
    'save is ignored after it already succeeded',
    setUp: () {
      when(() => saveLanguageChosen(any()))
          .thenAnswer((_) async => const Right(unit));
    },
    build: () => LanguageChoiceCubit(saveLanguageChosen),
    act: (cubit) async {
      await cubit.save();
      await cubit.save();
    },
    expect: () => const [
      LanguageChoiceSaving(),
      LanguageChoiceSaved(),
    ],
    verify: (_) {
      verify(() => saveLanguageChosen(any())).called(1);
    },
  );
}
