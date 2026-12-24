import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/blocked_user.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/report_reason.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/safety_role.dart';
import 'package:blood_donor_finder/features/safety/domain/repositories/safety_repository.dart';
import 'package:blood_donor_finder/features/safety/domain/usecases/block_user_for_match.dart';
import 'package:blood_donor_finder/features/safety/domain/usecases/get_reasons_for_role.dart';
import 'package:blood_donor_finder/features/safety/domain/usecases/list_my_blocks.dart';
import 'package:blood_donor_finder/features/safety/domain/usecases/report_match.dart';
import 'package:blood_donor_finder/features/safety/domain/usecases/unblock_user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockSafetyRepository extends Mock implements SafetyRepository {}

void main() {
  late MockSafetyRepository repository;

  setUpAll(() {
    registerFallbackValue(ReportReason.fakeRequest);
  });

  setUp(() {
    repository = MockSafetyRepository();
  });

  group('ReportReason', () {
    test('exposes the backend report reason codes', () {
      expect(ReportReason.values.map((reason) => reason.code).toList(), [
        'fake_request',
        'asking_for_money',
        'harassment',
        'wrong_information',
        'no_show',
        'spam',
        'other',
      ]);
    });

    test('defaults to blocking only for safety-critical reasons', () {
      expect(
        ReportReason.values.where((reason) => reason.defaultsToBlock).toList(),
        [
          ReportReason.fakeRequest,
          ReportReason.askingForMoney,
          ReportReason.harassment,
        ],
      );
      expect(ReportReason.wrongInformation.defaultsToBlock, isFalse);
      expect(ReportReason.noShow.defaultsToBlock, isFalse);
      expect(ReportReason.spam.defaultsToBlock, isFalse);
      expect(ReportReason.other.defaultsToBlock, isFalse);
    });
  });

  group('GetReasonsForRole', () {
    const useCase = GetReasonsForRole();

    test('hides no-show from donors when reporting a requester', () {
      expect(useCase(SafetyRole.donor), [
        ReportReason.fakeRequest,
        ReportReason.askingForMoney,
        ReportReason.harassment,
        ReportReason.wrongInformation,
        ReportReason.spam,
        ReportReason.other,
      ]);
    });

    test('offers every reason to requesters reporting a donor', () {
      expect(useCase(SafetyRole.requester), ReportReason.values);
    });
  });

  group('ReportMatch', () {
    late ReportMatch useCase;

    setUp(() {
      useCase = ReportMatch(repository);
    });

    test('trims match and details before reporting and blocking', () async {
      when(
        () => repository.reportMatch(
          matchId: 'match-1',
          reason: ReportReason.harassment,
          details: 'asked for money',
          block: true,
        ),
      ).thenAnswer((_) async => const Right(unit));

      final result = await useCase(
        const ReportMatchParams(
          matchId: ' match-1 ',
          reason: ReportReason.harassment,
          details: '  asked for money  ',
          block: true,
        ),
      );

      expect(result, const Right<Failure, Unit>(unit));
      verify(
        () => repository.reportMatch(
          matchId: 'match-1',
          reason: ReportReason.harassment,
          details: 'asked for money',
          block: true,
        ),
      ).called(1);
    });

    test('sends null details when only whitespace is provided', () async {
      when(
        () => repository.reportMatch(
          matchId: 'match-1',
          reason: ReportReason.spam,
          details: null,
          block: false,
        ),
      ).thenAnswer((_) async => const Right(unit));

      final result = await useCase(
        const ReportMatchParams(
          matchId: 'match-1',
          reason: ReportReason.spam,
          details: '   ',
        ),
      );

      expect(result, const Right<Failure, Unit>(unit));
      verify(
        () => repository.reportMatch(
          matchId: 'match-1',
          reason: ReportReason.spam,
          details: null,
          block: false,
        ),
      ).called(1);
    });

    test('allows exactly 500 details characters and rejects 501', () async {
      final allowed = List.filled(ReportMatch.maxDetailsLength, 'क').join();
      final tooLong = List.filled(ReportMatch.maxDetailsLength + 1, 'क').join();
      when(
        () => repository.reportMatch(
          matchId: 'match-1',
          reason: ReportReason.other,
          details: allowed,
          block: false,
        ),
      ).thenAnswer((_) async => const Right(unit));

      expect(
        await useCase(
          ReportMatchParams(
            matchId: 'match-1',
            reason: ReportReason.other,
            details: allowed,
          ),
        ),
        const Right<Failure, Unit>(unit),
      );
      expect(
        await useCase(
          ReportMatchParams(
            matchId: 'match-1',
            reason: ReportReason.other,
            details: tooLong,
          ),
        ),
        const Left<Failure, Unit>(
          ValidationFailure('Report details are too long', 'details_too_long'),
        ),
      );
      verify(
        () => repository.reportMatch(
          matchId: 'match-1',
          reason: ReportReason.other,
          details: allowed,
          block: false,
        ),
      ).called(1);
      verifyNever(
        () => repository.reportMatch(
          matchId: 'match-1',
          reason: ReportReason.other,
          details: tooLong,
          block: false,
        ),
      );
    });

    test('rejects an empty match id without calling the backend', () async {
      final result = await useCase(
        const ReportMatchParams(matchId: '   ', reason: ReportReason.spam),
      );

      expect(
        result,
        const Left<Failure, Unit>(
          ValidationFailure('Match is unavailable', 'not_allowed'),
        ),
      );
      verifyZeroInteractions(repository);
    });

    test('returns backend failures unchanged', () async {
      const failure = ServerFailure(
        code: 'rate_limited',
        message: 'rate_limited',
      );
      when(
        () => repository.reportMatch(
          matchId: 'match-1',
          reason: ReportReason.fakeRequest,
          details: null,
          block: true,
        ),
      ).thenAnswer((_) async => const Left(failure));

      expect(
        await useCase(
          const ReportMatchParams(
            matchId: 'match-1',
            reason: ReportReason.fakeRequest,
            block: true,
          ),
        ),
        const Left<Failure, Unit>(failure),
      );
    });
  });

  group('BlockUserForMatch', () {
    late BlockUserForMatch useCase;

    setUp(() {
      useCase = BlockUserForMatch(repository);
    });

    test('trims the match id and forwards the block request', () async {
      when(
        () => repository.blockUserForMatch('match-1'),
      ).thenAnswer((_) async => const Right(unit));

      expect(await useCase(' match-1 '), const Right<Failure, Unit>(unit));
      verify(() => repository.blockUserForMatch('match-1')).called(1);
    });

    test('rejects an empty match id', () async {
      expect(
        await useCase('  '),
        const Left<Failure, Unit>(
          ValidationFailure('Match is unavailable', 'not_allowed'),
        ),
      );
      verifyZeroInteractions(repository);
    });
  });

  group('UnblockUser', () {
    late UnblockUser useCase;

    setUp(() {
      useCase = UnblockUser(repository);
    });

    test('trims the blocked user id before unblocking', () async {
      when(
        () => repository.unblockUser('user-2'),
      ).thenAnswer((_) async => const Right(unit));

      expect(await useCase(' user-2 '), const Right<Failure, Unit>(unit));
      verify(() => repository.unblockUser('user-2')).called(1);
    });

    test('rejects an empty blocked user id', () async {
      expect(
        await useCase(' '),
        const Left<Failure, Unit>(
          ValidationFailure('Blocked user is unavailable', 'not_allowed'),
        ),
      );
      verifyZeroInteractions(repository);
    });
  });

  group('ListMyBlocks', () {
    test('returns the repository block list', () async {
      final users = [
        BlockedUser(
          blockedId: 'user-2',
          fullName: 'Asha Rai',
          blockedAt: DateTime.utc(2026, 12, 24, 10),
        ),
      ];
      when(
        () => repository.listMyBlocks(),
      ).thenAnswer((_) async => Right(users));

      expect(
        await ListMyBlocks(repository)(const NoParams()),
        Right<Failure, List<BlockedUser>>(users),
      );
      verify(() => repository.listMyBlocks()).called(1);
    });
  });
}
