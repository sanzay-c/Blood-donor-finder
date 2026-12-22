import 'dart:async';

import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/search_progress.dart';
import 'package:blood_donor_finder/features/matching/domain/usecases/close_request.dart';
import 'package:blood_donor_finder/features/matching/domain/usecases/watch_search_progress.dart';
import 'package:blood_donor_finder/features/matching/presentation/bloc/search_progress_cubit.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockWatchSearchProgress extends Mock implements WatchSearchProgress {}

class MockCloseRequest extends Mock implements CloseRequest {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockWatchSearchProgress watchSearchProgress;
  late MockCloseRequest closeRequest;

  final lastBatch = DateTime(2026, 12, 22, 12);
  final neededBy = DateTime(2026, 12, 22, 18);
  final expiresAt = DateTime(2026, 12, 22, 14);

  SearchProgress buildProgress({
    RequestStatus status = RequestStatus.open,
    int notified = 3,
    int accepted = 0,
    int declined = 0,
    int donated = 0,
    int units = 2,
  }) {
    return SearchProgress(
      requestId: 'req-1',
      status: status,
      patientBloodGroup: BloodGroup.aPositive,
      units: units,
      hospitalName: 'Bir Hospital',
      urgency: RequestUrgency.urgent,
      neededBy: neededBy,
      radiusKm: 5,
      notifiedCount: notified,
      acceptedCount: accepted,
      declinedCount: declined,
      donatedCount: donated,
      lastBatchAt: lastBatch,
      nextBatchAt: lastBatch.add(const Duration(minutes: 10)),
      expiresAt: expiresAt,
    );
  }

  StreamController<Either<Failure, SearchProgress>> broadcastController() {
    final controller =
        StreamController<Either<Failure, SearchProgress>>.broadcast();
    addTearDown(controller.close);
    return controller;
  }

  SearchProgressCubit buildCubit() {
    final cubit = SearchProgressCubit(watchSearchProgress, closeRequest);
    addTearDown(cubit.close);
    return cubit;
  }

  setUp(() {
    watchSearchProgress = MockWatchSearchProgress();
    closeRequest = MockCloseRequest();
    when(
      () => watchSearchProgress.call(any()),
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => closeRequest.call(any()),
    ).thenAnswer((_) async => const Right<Failure, Unit>(unit));
  });

  group('SearchProgressCubit loading', () {
    test('starts in loading and subscribes once', () async {
      final controller = broadcastController();
      final progress = buildProgress();
      when(
        () => watchSearchProgress.call('req-1'),
      ).thenAnswer((_) => controller.stream);
      final cubit = buildCubit();

      expect(cubit.state.status, SearchProgressStatus.loading);
      cubit
        ..start(' req-1 ')
        ..start('req-1');
      controller.add(Right<Failure, SearchProgress>(progress));
      await pumpEventQueue();

      expect(cubit.state.status, SearchProgressStatus.ready);
      expect(cubit.state.progress, progress);
      expect(cubit.state.lastUpdatedAt, isNotNull);
      expect(cubit.state.now, isNotNull);
      expect(cubit.state.failureCode, isNull);
      expect(cubit.state.refreshFailureCode, isNull);
      verify(() => watchSearchProgress.call('req-1')).called(1);
    });

    test('shows not found for an empty request id without subscribing', () {
      final cubit = buildCubit()..start('   ');

      expect(cubit.state.status, SearchProgressStatus.notFound);
      expect(cubit.state.failureCode, isNull);
      verifyNever(() => watchSearchProgress.call(any()));
    });

    test('maps request_not_found to not found', () async {
      final controller = broadcastController();
      when(
        () => watchSearchProgress.call('req-1'),
      ).thenAnswer((_) => controller.stream);
      final cubit = buildCubit()..start('req-1');

      controller.add(
        const Left<Failure, SearchProgress>(
          ServerFailure(code: BackendErrorCode.requestNotFound),
        ),
      );
      await pumpEventQueue();

      expect(cubit.state.status, SearchProgressStatus.notFound);
      expect(cubit.state.hasData, isFalse);
      expect(cubit.state.failureCode, isNull);
    });

    test('maps initial network failure and retries into loading', () async {
      final controller = broadcastController();
      final progress = buildProgress();
      when(
        () => watchSearchProgress.call('req-1'),
      ).thenAnswer((_) => controller.stream);
      final cubit = buildCubit()..start('req-1');

      controller.add(
        const Left<Failure, SearchProgress>(NetworkFailure('offline')),
      );
      await pumpEventQueue();

      expect(cubit.state.status, SearchProgressStatus.failure);
      expect(cubit.state.isOffline, isTrue);
      expect(cubit.state.failureCode, BackendErrorCode.networkError);

      await cubit.retry();
      expect(cubit.state.status, SearchProgressStatus.loading);
      expect(cubit.state.isOffline, isFalse);
      expect(cubit.state.failureCode, isNull);

      controller.add(Right<Failure, SearchProgress>(progress));
      await pumpEventQueue();
      expect(cubit.state.status, SearchProgressStatus.ready);
      expect(cubit.state.progress, progress);
      verify(() => watchSearchProgress.call('req-1')).called(2);
    });

    test('maps unknown generic failure to failure code', () async {
      final controller = broadcastController();
      when(
        () => watchSearchProgress.call('req-1'),
      ).thenAnswer((_) => controller.stream);
      final cubit = buildCubit()..start('req-1');

      controller.add(
        const Left<Failure, SearchProgress>(
          ServerFailure(code: 'server_error'),
        ),
      );
      await pumpEventQueue();

      expect(cubit.state.status, SearchProgressStatus.failure);
      expect(cubit.state.failureCode, 'server_error');
      expect(cubit.state.isOffline, isFalse);
    });
  });

  group('SearchProgressCubit live updates', () {
    test('keeps data and flags offline on a refresh failure', () async {
      final controller = broadcastController();
      final progress = buildProgress();
      when(
        () => watchSearchProgress.call('req-1'),
      ).thenAnswer((_) => controller.stream);
      final cubit = buildCubit()..start('req-1');

      controller.add(Right<Failure, SearchProgress>(progress));
      await pumpEventQueue();
      final updatedAt = cubit.state.lastUpdatedAt;

      controller.add(
        const Left<Failure, SearchProgress>(NetworkFailure('offline')),
      );
      await pumpEventQueue();

      expect(cubit.state.status, SearchProgressStatus.ready);
      expect(cubit.state.progress, progress);
      expect(cubit.state.isOffline, isTrue);
      expect(cubit.state.refreshFailureCode, BackendErrorCode.networkError);
      expect(cubit.state.lastUpdatedAt, updatedAt);
    });

    test('clears offline flag and refresh failure after success', () async {
      final controller = broadcastController();
      final progress = buildProgress();
      final updated = buildProgress(accepted: 1);
      when(
        () => watchSearchProgress.call('req-1'),
      ).thenAnswer((_) => controller.stream);
      final cubit = buildCubit()..start('req-1');

      controller.add(Right<Failure, SearchProgress>(progress));
      controller.add(
        const Left<Failure, SearchProgress>(NetworkFailure('offline')),
      );
      await pumpEventQueue();
      expect(cubit.state.isOffline, isTrue);

      controller.add(Right<Failure, SearchProgress>(updated));
      await pumpEventQueue();

      expect(cubit.state.isOffline, isFalse);
      expect(cubit.state.refreshFailureCode, isNull);
      expect(cubit.state.progress, updated);
    });

    test('stops listening and ticking after a terminal state', () async {
      final controller = broadcastController();
      final terminal = buildProgress(status: RequestStatus.fulfilled);
      when(
        () => watchSearchProgress.call('req-1'),
      ).thenAnswer((_) => controller.stream);
      final cubit = buildCubit()..start('req-1');

      controller.add(Right<Failure, SearchProgress>(terminal));
      await pumpEventQueue();
      expect(cubit.state.status, SearchProgressStatus.ready);
      expect(cubit.state.isTerminal, isTrue);
      expect(controller.hasListener, isFalse);

      controller.add(Right<Failure, SearchProgress>(buildProgress()));
      await pumpEventQueue();
      expect(cubit.state.progress, terminal);
    });

    test('pauses on background and resubscribes on resume', () async {
      final controller = broadcastController();
      final progress = buildProgress();
      when(
        () => watchSearchProgress.call('req-1'),
      ).thenAnswer((_) => controller.stream);
      final cubit = buildCubit()..start('req-1');
      expect(controller.hasListener, isTrue);

      cubit.didChangeAppLifecycleState(AppLifecycleState.paused);
      await pumpEventQueue();
      expect(controller.hasListener, isFalse);

      controller.add(Right<Failure, SearchProgress>(progress));
      await pumpEventQueue();
      expect(cubit.state.status, SearchProgressStatus.loading);

      cubit.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(controller.hasListener, isTrue);
      controller.add(Right<Failure, SearchProgress>(progress));
      await pumpEventQueue();

      expect(cubit.state.status, SearchProgressStatus.ready);
      expect(cubit.state.progress, progress);
      verify(() => watchSearchProgress.call('req-1')).called(2);
    });
  });

  group('SearchProgressCubit cancellation', () {
    test('emits terminal cancelled progress after closing', () async {
      final controller = broadcastController();
      when(
        () => watchSearchProgress.call('req-1'),
      ).thenAnswer((_) => controller.stream);
      final cubit = buildCubit()..start('req-1');
      controller.add(Right<Failure, SearchProgress>(buildProgress()));
      await pumpEventQueue();

      final future = cubit.cancelRequest();
      expect(cubit.state.isCancelling, isTrue);
      expect(cubit.state.cancelFailureCode, isNull);
      await future;

      expect(cubit.state.isCancelling, isFalse);
      expect(cubit.state.isTerminal, isTrue);
      expect(cubit.state.progress?.status, RequestStatus.cancelled);
      verify(() => closeRequest.call('req-1')).called(1);
      await pumpEventQueue();
      expect(controller.hasListener, isFalse);
    });

    test('reports not_allowed and keeps the request open', () async {
      final controller = broadcastController();
      when(
        () => watchSearchProgress.call('req-1'),
      ).thenAnswer((_) => controller.stream);
      when(() => closeRequest.call('req-1')).thenAnswer(
        (_) async => const Left<Failure, Unit>(
          ServerFailure(code: BackendErrorCode.notAllowed),
        ),
      );
      final cubit = buildCubit()..start('req-1');
      controller.add(Right<Failure, SearchProgress>(buildProgress()));
      await pumpEventQueue();

      await cubit.cancelRequest();

      expect(cubit.state.isCancelling, isFalse);
      expect(cubit.state.cancelFailureCode, BackendErrorCode.notAllowed);
      expect(cubit.state.progress?.status, RequestStatus.open);
      expect(cubit.state.isTerminal, isFalse);

      cubit.clearCancelFailure();
      expect(cubit.state.cancelFailureCode, isNull);
    });

    test('ignores cancel before progress is loaded', () async {
      final cubit = buildCubit()..start('req-1');

      await cubit.cancelRequest();

      expect(cubit.state.isCancelling, isFalse);
      verifyNever(() => closeRequest.call(any()));
    });

    test('ignores cancel while another cancel is running', () async {
      final controller = broadcastController();
      final completer = Completer<Either<Failure, Unit>>();
      when(
        () => watchSearchProgress.call('req-1'),
      ).thenAnswer((_) => controller.stream);
      when(
        () => closeRequest.call('req-1'),
      ).thenAnswer((_) => completer.future);
      final cubit = buildCubit()..start('req-1');
      controller.add(Right<Failure, SearchProgress>(buildProgress()));
      await pumpEventQueue();

      final first = cubit.cancelRequest();
      await cubit.cancelRequest();
      verify(() => closeRequest.call('req-1')).called(1);
      completer.complete(const Right(unit));
      await first;

      expect(cubit.state.isTerminal, isTrue);
    });
  });
}
