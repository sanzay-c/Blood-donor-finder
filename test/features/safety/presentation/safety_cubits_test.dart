import 'dart:async';

import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/blocked_user.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/report_reason.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/safety_role.dart';
import 'package:blood_donor_finder/features/safety/domain/usecases/block_user_for_match.dart';
import 'package:blood_donor_finder/features/safety/domain/usecases/get_reasons_for_role.dart';
import 'package:blood_donor_finder/features/safety/domain/usecases/list_my_blocks.dart';
import 'package:blood_donor_finder/features/safety/domain/usecases/report_match.dart';
import 'package:blood_donor_finder/features/safety/domain/usecases/unblock_user.dart';
import 'package:blood_donor_finder/features/safety/presentation/bloc/block_cubit.dart';
import 'package:blood_donor_finder/features/safety/presentation/bloc/blocked_users_cubit.dart';
import 'package:blood_donor_finder/features/safety/presentation/bloc/report_cubit.dart';
import 'package:blood_donor_finder/features/safety/presentation/utils/safety_failure_message.dart';
import 'package:blood_donor_finder/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockReportMatch extends Mock implements ReportMatch {}

class MockBlockUserForMatch extends Mock implements BlockUserForMatch {}

class MockListMyBlocks extends Mock implements ListMyBlocks {}

class MockUnblockUser extends Mock implements UnblockUser {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      const ReportMatchParams(matchId: 'match-1', reason: ReportReason.spam),
    );
    registerFallbackValue(const NoParams());
    registerFallbackValue('match-1');
  });

  group('ReportCubit', () {
    late MockReportMatch reportMatch;
    late ReportCubit cubit;

    setUp(() {
      reportMatch = MockReportMatch();
      cubit = ReportCubit(const GetReasonsForRole(), reportMatch);
    });

    tearDown(() => cubit.close());

    test('returns role-specific reasons', () {
      expect(
        cubit.reasonsFor(SafetyRole.donor),
        isNot(contains(ReportReason.noShow)),
      );
      expect(cubit.reasonsFor(SafetyRole.requester), ReportReason.values);
    });

    test('defaults block on until the user manually changes it', () {
      cubit.selectReason(ReportReason.fakeRequest);
      expect(cubit.state.alsoBlock, isTrue);
      expect(cubit.state.alsoBlockTouched, isFalse);

      cubit.selectReason(ReportReason.spam);
      expect(cubit.state.alsoBlock, isFalse);
      expect(cubit.state.alsoBlockTouched, isFalse);

      cubit.selectReason(ReportReason.harassment);
      expect(cubit.state.alsoBlock, isTrue);
    });

    test('keeps an explicit block choice when changing reasons', () {
      cubit.selectReason(ReportReason.harassment);
      cubit.setAlsoBlock(false);
      expect(cubit.state.alsoBlockTouched, isTrue);

      cubit.selectReason(ReportReason.askingForMoney);
      expect(cubit.state.alsoBlock, isFalse);

      cubit.setAlsoBlock(true);
      cubit.selectReason(ReportReason.spam);
      expect(cubit.state.alsoBlock, isTrue);
      expect(cubit.state.alsoBlockTouched, isTrue);
    });

    test('requires a reason before calling the backend', () async {
      cubit.setDetails('details without a reason');

      expect(await cubit.submit('match-1'), isFalse);
      expect(cubit.state.reasonRequired, isTrue);
      expect(cubit.state.isSubmitting, isFalse);
      expect(cubit.state.hasDraft, isTrue);
      verifyZeroInteractions(reportMatch);
    });

    test('submits selected reason, details and block choice', () async {
      when(() => reportMatch(any())).thenAnswer((_) async => const Right(unit));
      cubit.selectReason(ReportReason.fakeRequest);
      cubit.setDetails(' asked for money ');

      expect(await cubit.submit('match-1'), isTrue);

      final params =
          verify(() => reportMatch(captureAny())).captured.single
              as ReportMatchParams;
      expect(
        params,
        const ReportMatchParams(
          matchId: 'match-1',
          reason: ReportReason.fakeRequest,
          details: ' asked for money ',
          block: true,
        ),
      );
      expect(cubit.state.status, ReportStatus.success);
      expect(cubit.state.blockedOnSuccess, isTrue);
      expect(cubit.state.reasonRequired, isFalse);
    });

    test('reports success without block when only reporting', () async {
      when(() => reportMatch(any())).thenAnswer((_) async => const Right(unit));
      cubit.selectReason(ReportReason.spam);
      cubit.setAlsoBlock(false);

      expect(await cubit.submit('match-1'), isTrue);

      final params =
          verify(() => reportMatch(captureAny())).captured.single
              as ReportMatchParams;
      expect(
        params,
        const ReportMatchParams(
          matchId: 'match-1',
          reason: ReportReason.spam,
          details: '',
          block: false,
        ),
      );
      expect(cubit.state.blockedOnSuccess, isFalse);
    });

    test('keeps the form editable after a failure and retries', () async {
      const failure = ServerFailure(
        code: BackendErrorCode.rateLimited,
        message: 'rate_limited',
      );
      when(
        () => reportMatch(any()),
      ).thenAnswer((_) async => const Left(failure));
      cubit.selectReason(ReportReason.spam);

      expect(await cubit.submit('match-1'), isFalse);
      expect(cubit.state.status, ReportStatus.failure);
      expect(cubit.state.failure, failure);
      expect(cubit.state.reason, ReportReason.spam);

      cubit.setDetails('more context');
      expect(cubit.state.status, ReportStatus.editing);
      expect(cubit.state.failure, isNull);

      when(() => reportMatch(any())).thenAnswer((_) async => const Right(unit));
      expect(await cubit.submit('match-1'), isTrue);
      expect(cubit.state.status, ReportStatus.success);
      expect(cubit.state.failure, isNull);
    });

    test('ignores edits and duplicate submits while submitting', () async {
      final pending = Completer<Either<Failure, Unit>>();
      when(() => reportMatch(any())).thenAnswer((_) => pending.future);
      cubit.selectReason(ReportReason.wrongInformation);
      cubit.setDetails('wrong hospital');

      final first = cubit.submit('match-1');
      expect(cubit.state.isSubmitting, isTrue);
      expect(await cubit.submit('match-1'), isFalse);

      cubit.selectReason(ReportReason.spam);
      cubit.setDetails('changed');
      cubit.setAlsoBlock(true);
      expect(cubit.state.reason, ReportReason.wrongInformation);
      expect(cubit.state.details, 'wrong hospital');
      expect(cubit.state.alsoBlock, isFalse);

      pending.complete(const Right(unit));
      expect(await first, isTrue);
      expect(cubit.state.isSuccess, isTrue);
      verify(() => reportMatch(any())).called(1);
    });

    test('prevents a second report after success', () async {
      when(() => reportMatch(any())).thenAnswer((_) async => const Right(unit));
      cubit.selectReason(ReportReason.other);

      expect(await cubit.submit('match-1'), isTrue);
      expect(await cubit.submit('match-1'), isFalse);
      verify(() => reportMatch(any())).called(1);
    });

    test('tracks the draft state for empty and filled forms', () {
      expect(cubit.state.hasDraft, isFalse);
      cubit.setDetails('   ');
      expect(cubit.state.hasDraft, isFalse);
      cubit.setDetails('note');
      expect(cubit.state.hasDraft, isTrue);
      cubit.setDetails('');
      expect(cubit.state.hasDraft, isFalse);
      expect(cubit.state.detailsTooLong, isFalse);
      cubit.setDetails('a' * (ReportMatch.maxDetailsLength + 1));
      expect(cubit.state.detailsTooLong, isTrue);
    });
  });

  group('BlockCubit', () {
    late MockBlockUserForMatch blockUserForMatch;
    late BlockCubit cubit;

    setUp(() {
      blockUserForMatch = MockBlockUserForMatch();
      cubit = BlockCubit(blockUserForMatch);
    });

    tearDown(() => cubit.close());

    test('emits blocking then success', () async {
      when(
        () => blockUserForMatch('match-1'),
      ).thenAnswer((_) async => const Right(unit));
      final states = <BlockState>[];
      final subscription = cubit.stream.listen(states.add);

      expect(await cubit.block('match-1'), isTrue);
      await Future<void>.delayed(Duration.zero);

      expect(states, const [
        BlockState(status: BlockStatus.blocking),
        BlockState(status: BlockStatus.success),
      ]);
      expect(cubit.state.isBlocked, isTrue);
      expect(cubit.state.failure, isNull);
      await subscription.cancel();
    });

    test('exposes failure and allows clearing it', () async {
      const failure = ServerFailure(
        code: BackendErrorCode.notAllowed,
        message: 'not_allowed',
      );
      when(
        () => blockUserForMatch('match-1'),
      ).thenAnswer((_) async => const Left(failure));

      expect(await cubit.block('match-1'), isFalse);
      expect(cubit.state.status, BlockStatus.failure);
      expect(cubit.state.failure, failure);

      cubit.clearFailure();
      expect(cubit.state, const BlockState());
    });

    test('ignores a duplicate block while one is in flight', () async {
      final pending = Completer<Either<Failure, Unit>>();
      when(
        () => blockUserForMatch('match-1'),
      ).thenAnswer((_) => pending.future);

      final first = cubit.block('match-1');
      expect(cubit.state.isBlocking, isTrue);
      expect(await cubit.block('match-1'), isFalse);

      pending.complete(const Right(unit));
      expect(await first, isTrue);
      expect(await cubit.block('match-1'), isFalse);
      verify(() => blockUserForMatch('match-1')).called(1);
    });
  });

  group('BlockedUsersCubit', () {
    final firstUser = BlockedUser(
      blockedId: 'user-1',
      fullName: 'Asha Rai',
      blockedAt: DateTime.utc(2026, 12, 24, 10),
    );
    final secondUser = BlockedUser(
      blockedId: 'user-2',
      fullName: null,
      blockedAt: DateTime.utc(2026, 12, 24, 11),
    );
    late MockListMyBlocks listMyBlocks;
    late MockUnblockUser unblockUser;
    late BlockedUsersCubit cubit;

    setUp(() {
      listMyBlocks = MockListMyBlocks();
      unblockUser = MockUnblockUser();
      cubit = BlockedUsersCubit(listMyBlocks, unblockUser);
    });

    tearDown(() => cubit.close());

    test('loads loading then ready with an immutable list', () async {
      when(
        () => listMyBlocks(any()),
      ).thenAnswer((_) async => Right([firstUser, secondUser]));

      final future = cubit.load();
      expect(cubit.state.status, BlockedUsersStatus.loading);
      await future;

      expect(cubit.state.status, BlockedUsersStatus.ready);
      expect(cubit.state.items, [firstUser, secondUser]);
      expect(() => cubit.state.items.add(firstUser), throwsUnsupportedError);
    });

    test('maps an empty block list to empty', () async {
      when(() => listMyBlocks(any())).thenAnswer((_) async => const Right([]));

      await cubit.load();

      expect(cubit.state.status, BlockedUsersStatus.empty);
      expect(cubit.state.items, isEmpty);
      expect(cubit.state.failure, isNull);
    });

    test('distinguishes offline and server failures on load', () async {
      when(
        () => listMyBlocks(any()),
      ).thenAnswer((_) async => const Left(NetworkFailure('offline')));

      await cubit.load();
      expect(cubit.state.status, BlockedUsersStatus.offline);
      expect(cubit.state.failure, const NetworkFailure('offline'));

      const serverFailure = ServerFailure(
        code: 'server_error',
        message: 'failed',
      );
      when(
        () => listMyBlocks(any()),
      ).thenAnswer((_) async => const Left(serverFailure));

      await cubit.load();
      expect(cubit.state.status, BlockedUsersStatus.failure);
      expect(cubit.state.failure, serverFailure);
      expect(cubit.state.items, isEmpty);
    });

    test('refresh replaces items and clears the refreshing flag', () async {
      when(
        () => listMyBlocks(any()),
      ).thenAnswer((_) async => Right([firstUser]));
      await cubit.load();
      when(
        () => listMyBlocks(any()),
      ).thenAnswer((_) async => Right([secondUser]));

      final future = cubit.refresh();
      expect(cubit.state.isRefreshing, isTrue);
      await future;

      expect(cubit.state.status, BlockedUsersStatus.ready);
      expect(cubit.state.items, [secondUser]);
      expect(cubit.state.isRefreshing, isFalse);
      expect(cubit.state.failure, isNull);
    });

    test(
      'refresh failure keeps existing items and reports action failure',
      () async {
        when(
          () => listMyBlocks(any()),
        ).thenAnswer((_) async => Right([firstUser]));
        await cubit.load();
        const failure = NetworkFailure('offline');
        when(
          () => listMyBlocks(any()),
        ).thenAnswer((_) async => const Left(failure));

        await cubit.refresh();

        expect(cubit.state.status, BlockedUsersStatus.ready);
        expect(cubit.state.items, [firstUser]);
        expect(cubit.state.isRefreshing, isFalse);
        expect(cubit.state.actionFailure, failure);

        cubit.clearActionFailure();
        expect(cubit.state.actionFailure, isNull);
      },
    );

    test('refresh failure on an empty list becomes offline', () async {
      when(() => listMyBlocks(any())).thenAnswer((_) async => const Right([]));
      await cubit.load();
      when(
        () => listMyBlocks(any()),
      ).thenAnswer((_) async => const Left(NetworkFailure('offline')));

      await cubit.refresh();

      expect(cubit.state.status, BlockedUsersStatus.offline);
      expect(cubit.state.items, isEmpty);
      expect(cubit.state.isRefreshing, isFalse);
      expect(cubit.state.failure, const NetworkFailure('offline'));
    });

    test('unblocks trimmed id, removes it and empties the list', () async {
      when(
        () => listMyBlocks(any()),
      ).thenAnswer((_) async => Right([firstUser, secondUser]));
      when(
        () => unblockUser('user-1'),
      ).thenAnswer((_) async => const Right(unit));
      when(
        () => unblockUser('user-2'),
      ).thenAnswer((_) async => const Right(unit));
      await cubit.load();

      final first = cubit.unblock(' user-1 ');
      expect(cubit.state.unblockingId, 'user-1');
      expect(await first, isTrue);
      expect(cubit.state.status, BlockedUsersStatus.ready);
      expect(cubit.state.items, [secondUser]);
      expect(cubit.state.unblockingId, isNull);

      expect(await cubit.unblock('user-2'), isTrue);
      expect(cubit.state.status, BlockedUsersStatus.empty);
      expect(cubit.state.items, isEmpty);
      verify(() => unblockUser('user-1')).called(1);
      verify(() => unblockUser('user-2')).called(1);
    });

    test('unblock failure keeps items and exposes action failure', () async {
      when(
        () => listMyBlocks(any()),
      ).thenAnswer((_) async => Right([firstUser]));
      const failure = ServerFailure(
        code: BackendErrorCode.rateLimited,
        message: 'rate_limited',
      );
      when(
        () => unblockUser('user-1'),
      ).thenAnswer((_) async => const Left(failure));
      await cubit.load();

      expect(await cubit.unblock('user-1'), isFalse);

      expect(cubit.state.status, BlockedUsersStatus.ready);
      expect(cubit.state.items, [firstUser]);
      expect(cubit.state.unblockingId, isNull);
      expect(cubit.state.actionFailure, failure);
    });

    test('rejects empty ids and duplicate unblock attempts', () async {
      when(
        () => listMyBlocks(any()),
      ).thenAnswer((_) async => Right([firstUser, secondUser]));
      final pending = Completer<Either<Failure, Unit>>();
      when(() => unblockUser('user-1')).thenAnswer((_) => pending.future);
      await cubit.load();
      verifyNever(() => unblockUser(''));

      expect(await cubit.unblock('  '), isFalse);
      final first = cubit.unblock('user-1');
      expect(cubit.state.unblockingId, 'user-1');
      expect(await cubit.unblock('user-2'), isFalse);
      await cubit.refresh();
      expect(cubit.state.unblockingId, 'user-1');

      pending.complete(const Right(unit));
      expect(await first, isTrue);
      verify(() => unblockUser('user-1')).called(1);
      verifyNever(() => unblockUser('user-2'));
    });
  });

  group('safety failures', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final ne = lookupAppLocalizations(const Locale('ne'));

    test('maps new backend codes to localized report messages', () {
      expect(
        ErrorCodeMapper.map(BackendErrorCode.invalidReason, en),
        en.safetyErrorInvalidReason,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.detailsTooLong, en),
        en.safetyErrorDetailsTooLong,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.alreadyReported, en),
        en.safetyErrorAlreadyReported,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.detailsTooLong, ne),
        ne.safetyErrorDetailsTooLong,
      );
      expect(
        ErrorCodeMapper.map('details_too_long', en),
        en.safetyErrorDetailsTooLong,
      );
    });

    test('uses safety-specific messages for rate limit and not allowed', () {
      expect(
        safetyFailureMessage(
          const ServerFailure(
            code: BackendErrorCode.rateLimited,
            message: 'rate_limited',
          ),
          en,
        ),
        en.safetyErrorRateLimited,
      );
      expect(
        safetyFailureMessage(
          const ServerFailure(
            code: BackendErrorCode.notAllowed,
            message: 'not_allowed',
          ),
          ne,
        ),
        ne.safetyErrorNotAllowed,
      );
    });

    test('falls back to generic failure messages for other failures', () {
      const failure = NetworkFailure('offline');
      expect(safetyFailureMessage(failure, en), failureMessage(failure, en));
    });
  });
}
