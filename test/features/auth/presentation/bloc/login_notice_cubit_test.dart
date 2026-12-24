import 'package:bloc_test/bloc_test.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/login_notice_cubit.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/consume_account_deleted_notice.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockConsumeAccountDeletedNotice extends Mock
    implements ConsumeAccountDeletedNotice {}

void main() {
  late MockConsumeAccountDeletedNotice consumeNotice;

  setUp(() {
    consumeNotice = MockConsumeAccountDeletedNotice();
  });

  blocTest<LoginNoticeCubit, bool>(
    'shows the account deleted notice when one is consumed',
    setUp: () {
      when(
        () => consumeNotice(),
      ).thenAnswer((_) async => const Right(true));
    },
    build: () => LoginNoticeCubit(consumeNotice),
    act: (cubit) => cubit.load(),
    expect: () => [true],
  );

  blocTest<LoginNoticeCubit, bool>(
    'hides the notice when none is stored',
    setUp: () {
      when(
        () => consumeNotice(),
      ).thenAnswer((_) async => const Right(false));
    },
    build: () => LoginNoticeCubit(consumeNotice),
    act: (cubit) => cubit.load(),
    expect: () => [false],
  );

  blocTest<LoginNoticeCubit, bool>(
    'fails closed when the notice store errors',
    setUp: () {
      when(
        () => consumeNotice(),
      ).thenAnswer((_) async => const Left(UnknownFailure()));
    },
    build: () => LoginNoticeCubit(consumeNotice),
    act: (cubit) => cubit.load(),
    expect: () => [false],
  );
}
