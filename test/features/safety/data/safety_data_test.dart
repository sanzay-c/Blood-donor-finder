import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/safety/data/datasources/safety_remote_data_source.dart';
import 'package:blood_donor_finder/features/safety/data/models/blocked_user_model.dart';
import 'package:blood_donor_finder/features/safety/data/repositories/safety_repository_impl.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/blocked_user.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/report_reason.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockSafetyRemoteDataSource extends Mock
    implements SafetyRemoteDataSource {}

void main() {
  group('BlockedUserModel', () {
    test('parses a row and trims the display name', () {
      final model = BlockedUserModel.fromRow({
        'blocked_id': ' user-2 ',
        'full_name': '  Asha Rai ',
        'blocked_at': '2026-12-24T10:30:00Z',
      });

      expect(model.blockedId, 'user-2');
      expect(model.fullName, 'Asha Rai');
      expect(model.blockedAt, DateTime.utc(2026, 12, 24, 10, 30));
      expect(
        model.toEntity(),
        BlockedUser(
          blockedId: 'user-2',
          fullName: 'Asha Rai',
          blockedAt: DateTime.utc(2026, 12, 24, 10, 30),
        ),
      );
    });

    test('accepts missing, blank or non-string names', () {
      for (final name in [null, '', '   ', 42]) {
        final model = BlockedUserModel.fromRow({
          'blocked_id': 'user-2',
          'full_name': name,
          'blocked_at': '2026-12-24T10:30:00Z',
        });
        expect(model.fullName, isNull);
        expect(model.toEntity().fullName, isNull);
      }
    });

    test('rejects invalid ids and timestamps', () {
      final invalidRows = [
        {'blocked_id': '', 'blocked_at': '2026-12-24T10:30:00Z'},
        {'blocked_id': 'user-2', 'blocked_at': 'not-a-date'},
        {'blocked_id': 'user-2', 'blocked_at': null},
      ];
      for (final row in invalidRows) {
        expect(() => BlockedUserModel.fromRow(row), throwsFormatException);
      }
    });
  });

  group('SafetyRepositoryImpl', () {
    late MockSafetyRemoteDataSource remote;
    late SafetyRepositoryImpl repository;

    setUp(() {
      remote = MockSafetyRemoteDataSource();
      repository = SafetyRepositoryImpl(remote);
    });

    test('forwards report reason code and returns unit', () async {
      when(
        () => remote.reportMatch(
          matchId: 'match-1',
          reason: 'asking_for_money',
          details: 'asked for cash',
          block: true,
        ),
      ).thenAnswer((_) async {});

      final result = await repository.reportMatch(
        matchId: 'match-1',
        reason: ReportReason.askingForMoney,
        details: 'asked for cash',
        block: true,
      );

      expect(result, const Right<Failure, Unit>(unit));
      verify(
        () => remote.reportMatch(
          matchId: 'match-1',
          reason: 'asking_for_money',
          details: 'asked for cash',
          block: true,
        ),
      ).called(1);
    });

    test('forwards block and unblock requests', () async {
      when(() => remote.blockUserForMatch('match-1')).thenAnswer((_) async {});
      when(() => remote.unblockUser('user-2')).thenAnswer((_) async {});

      expect(
        await repository.blockUserForMatch('match-1'),
        const Right<Failure, Unit>(unit),
      );
      expect(
        await repository.unblockUser('user-2'),
        const Right<Failure, Unit>(unit),
      );
      verify(() => remote.blockUserForMatch('match-1')).called(1);
      verify(() => remote.unblockUser('user-2')).called(1);
    });

    test('returns an unmodifiable list of blocked users', () async {
      final users = [
        BlockedUser(
          blockedId: 'user-2',
          fullName: 'Asha Rai',
          blockedAt: DateTime.utc(2026, 12, 24, 10, 30),
        ),
      ];
      when(() => remote.listMyBlocks()).thenAnswer((_) async => users);

      final result = await repository.listMyBlocks();

      expect(result.isRight(), isTrue);
      final returned = result.getOrElse((_) => const <BlockedUser>[]);
      expect(returned, users);
      expect(
        () => returned.add(
          BlockedUser(
            blockedId: 'user-3',
            blockedAt: DateTime.utc(2026, 12, 24, 11),
          ),
        ),
        throwsUnsupportedError,
      );
    });

    test('preserves backend error codes returned by report_match', () async {
      for (final code in [
        BackendErrorCode.invalidReason,
        BackendErrorCode.detailsTooLong,
        BackendErrorCode.alreadyReported,
        BackendErrorCode.rateLimited,
        BackendErrorCode.notAllowed,
      ]) {
        when(
          () => remote.reportMatch(
            matchId: 'match-1',
            reason: 'spam',
            details: null,
            block: false,
          ),
        ).thenThrow(ServerException(code: code, message: code));

        expect(
          await repository.reportMatch(
            matchId: 'match-1',
            reason: ReportReason.spam,
            block: false,
          ),
          Left<Failure, Unit>(ServerFailure(code: code, message: code)),
        );
      }
    });

    test('maps network, auth, validation and unexpected errors', () async {
      when(
        () => remote.blockUserForMatch('match-1'),
      ).thenThrow(const NetworkException('offline'));
      when(
        () => remote.listMyBlocks(),
      ).thenThrow(const AuthException('signed out', 'not_authenticated'));
      when(
        () => remote.unblockUser('user-2'),
      ).thenThrow(const ValidationException('bad id'));
      when(
        () => remote.reportMatch(
          matchId: 'match-1',
          reason: 'spam',
          details: null,
          block: false,
        ),
      ).thenThrow(StateError('unexpected'));

      expect(
        await repository.blockUserForMatch('match-1'),
        const Left<Failure, Unit>(NetworkFailure('offline')),
      );
      expect(
        await repository.listMyBlocks(),
        const Left<Failure, List<BlockedUser>>(
          AuthFailure('signed out', 'not_authenticated'),
        ),
      );
      expect(
        await repository.unblockUser('user-2'),
        const Left<Failure, Unit>(ValidationFailure('bad id')),
      );
      expect(
        await repository.reportMatch(
          matchId: 'match-1',
          reason: ReportReason.spam,
          block: false,
        ),
        const Left<Failure, Unit>(UnknownFailure()),
      );
    });

    test('maps cache failures to unknown failures', () async {
      when(
        () => remote.blockUserForMatch('match-1'),
      ).thenThrow(const CacheException('cache broken'));

      expect(
        await repository.blockUserForMatch('match-1'),
        const Left<Failure, Unit>(UnknownFailure('cache broken')),
      );
    });
  });
}
