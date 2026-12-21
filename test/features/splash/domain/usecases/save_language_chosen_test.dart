import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/splash/domain/repositories/app_start_repository.dart';
import 'package:blood_donor_finder/features/splash/domain/usecases/save_language_chosen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockAppStartRepository extends Mock implements AppStartRepository {}

void main() {
  late MockAppStartRepository repository;
  late SaveLanguageChosen useCase;

  setUp(() {
    repository = MockAppStartRepository();
    useCase = SaveLanguageChosen(repository);
  });

  test('returns unit when the language choice is saved', () async {
    when(() => repository.saveLanguageChosen())
        .thenAnswer((_) async => const Right(unit));

    final result = await useCase(const NoParams());

    expect(result.isRight(), isTrue);
    verify(() => repository.saveLanguageChosen()).called(1);
  });

  test('propagates failure from the repository', () async {
    const failure = UnknownFailure();
    when(() => repository.saveLanguageChosen())
        .thenAnswer((_) async => const Left(failure));

    final result = await useCase(const NoParams());

    final error = result.fold<Failure?>((failure) => failure, (_) => null);
    expect(error, failure);
  });
}
