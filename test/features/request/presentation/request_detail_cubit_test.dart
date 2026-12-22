import 'dart:async';

import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/events/request_refresh_signal.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/search_progress.dart';
import 'package:blood_donor_finder/features/matching/domain/usecases/close_request.dart';
import 'package:blood_donor_finder/features/matching/domain/usecases/watch_search_progress.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/domain/entities/match_summary.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_detail.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/build_timeline.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/get_request_detail.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/open_directions.dart';
import 'package:blood_donor_finder/features/request/presentation/bloc/request_detail_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetRequestDetail extends Mock implements GetRequestDetail {}

class MockWatchSearchProgress extends Mock implements WatchSearchProgress {}

class MockCloseRequest extends Mock implements CloseRequest {}

class MockOpenDirections extends Mock implements OpenDirections {}

void main() {
  late MockGetRequestDetail getRequestDetail;
  late MockWatchSearchProgress watchSearchProgress;
  late MockCloseRequest closeRequest;
  late MockOpenDirections openDirections;
  late RequestRefreshSignal refreshSignal;

  final createdAt = DateTime(2026, 12, 22, 9);
  final neededBy = DateTime(2026, 12, 22, 15);
  final expiresAt = DateTime(2026, 12, 22, 18);

  RequestDetail makeDetail({
    RequestStatus status = RequestStatus.open,
    List<MatchSummary> matches = const [],
  }) {
    return RequestDetail(
      id: 'req-1',
      requesterId: 'user-1',
      patientBloodGroup: BloodGroup.oPositive,
      units: 2,
      hospitalName: 'Bir Hospital',
      latitude: 27.7051,
      longitude: 85.3137,
      urgency: RequestUrgency.urgent,
      neededBy: neededBy,
      note: 'Ward 2',
      status: status,
      searchRadiusKm: 5,
      createdAt: createdAt,
      closedAt: status.isTerminal ? DateTime(2026, 12, 22, 12) : null,
      expiresAt: expiresAt,
      matches: matches,
    );
  }

  SearchProgress makeProgress({
    RequestStatus status = RequestStatus.open,
    int notified = 1,
    int accepted = 0,
    int donated = 0,
  }) {
    return SearchProgress(
      requestId: 'req-1',
      status: status,
      patientBloodGroup: BloodGroup.oPositive,
      units: 2,
      hospitalName: 'Bir Hospital',
      urgency: RequestUrgency.urgent,
      neededBy: neededBy,
      radiusKm: 5,
      notifiedCount: notified,
      acceptedCount: accepted,
      declinedCount: 0,
      donatedCount: donated,
      lastBatchAt: createdAt,
      nextBatchAt: createdAt.add(const Duration(minutes: 10)),
      expiresAt: expiresAt,
    );
  }

  setUpAll(() {
    registerFallbackValue(RequestStatus.open);
    registerFallbackValue(
      const OpenDirectionsParams(latitude: 0, longitude: 0, label: ''),
    );
  });

  setUp(() {
    getRequestDetail = MockGetRequestDetail();
    watchSearchProgress = MockWatchSearchProgress();
    closeRequest = MockCloseRequest();
    openDirections = MockOpenDirections();
    refreshSignal = RequestRefreshSignal();
    addTearDown(refreshSignal.dispose);

    when(
      () => watchSearchProgress(any()),
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => closeRequest(any(), status: any(named: 'status')),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => openDirections(any()),
    ).thenAnswer((_) async => const Right(unit));
  });

  RequestDetailCubit buildCubit() {
    final cubit = RequestDetailCubit(
      getRequestDetail,
      watchSearchProgress,
      closeRequest,
      const BuildTimeline(),
      openDirections,
      refreshSignal,
    );
    addTearDown(cubit.close);
    return cubit;
  }

  test('loads detail, builds timeline, and watches live progress when open', () async {
    final controller =
        StreamController<Either<Failure, SearchProgress>>.broadcast();
    addTearDown(controller.close);

    final initialDetail = makeDetail();
    final updatedDetail = makeDetail(
      matches: [
        MatchSummary(
          id: 'm1',
          status: MatchStatus.accepted,
          notifiedAt: createdAt,
          respondedAt: createdAt.add(const Duration(minutes: 5)),
        ),
      ],
    );

    var detailCalls = 0;
    when(() => getRequestDetail('req-1')).thenAnswer((_) async {
      detailCalls++;
      return Right(detailCalls == 1 ? initialDetail : updatedDetail);
    });
    when(
      () => watchSearchProgress('req-1'),
    ).thenAnswer((_) => controller.stream);

    final cubit = buildCubit();
    await cubit.load('req-1');

    expect(cubit.state.status, RequestDetailStatus.ready);
    expect(cubit.state.detail, initialDetail);
    expect(cubit.state.timeline.length, 3);

    controller.add(Right(makeProgress(notified: 1, accepted: 1)));
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.detail, updatedDetail);
    expect(cubit.state.timeline.length, 4);
  });

  test('maps empty id and request_not_found to notFound', () async {
    final cubit = buildCubit();
    await cubit.load('  ');
    expect(cubit.state.status, RequestDetailStatus.notFound);

    when(() => getRequestDetail('missing')).thenAnswer(
      (_) async => const Left(
        ServerFailure(code: BackendErrorCode.requestNotFound),
      ),
    );
    await cubit.load('missing');
    expect(cubit.state.status, RequestDetailStatus.notFound);
  });

  test('handles offline and failure states and recovers on retry', () async {
    when(
      () => getRequestDetail('req-1'),
    ).thenAnswer((_) async => const Left(NetworkFailure('offline')));

    final cubit = buildCubit();
    await cubit.load('req-1');
    expect(cubit.state.status, RequestDetailStatus.offline);
    expect(cubit.state.isOffline, isTrue);

    when(
      () => getRequestDetail('req-1'),
    ).thenAnswer((_) async => const Left(ServerFailure(code: 'server_error')));
    await cubit.retry();
    expect(cubit.state.status, RequestDetailStatus.failure);
    expect(cubit.state.failureCode, 'server_error');

    when(
      () => getRequestDetail('req-1'),
    ).thenAnswer((_) async => Right(makeDetail(status: RequestStatus.expired)));
    await cubit.retry();
    expect(cubit.state.status, RequestDetailStatus.ready);
    verifyNever(() => watchSearchProgress('req-1'));
  });

  test('markCompleted closes request, notifies refresh signal, and prevents double taps', () async {
    final closeCompleter = Completer<Either<Failure, Unit>>();
    when(
      () => getRequestDetail('req-1'),
    ).thenAnswer((_) async => Right(makeDetail()));
    when(
      () => closeRequest('req-1', status: RequestStatus.fulfilled),
    ).thenAnswer((_) => closeCompleter.future);

    var refreshCount = 0;
    final sub = refreshSignal.stream.listen((_) => refreshCount++);
    addTearDown(sub.cancel);

    final cubit = buildCubit();
    await cubit.load('req-1');

    final firstTap = cubit.markCompleted();
    final secondTap = cubit.markCompleted();
    expect(cubit.state.isClosing, isTrue);
    expect(await secondTap, isFalse);

    when(
      () => getRequestDetail('req-1'),
    ).thenAnswer((_) async => Right(makeDetail(status: RequestStatus.fulfilled)));
    closeCompleter.complete(const Right(unit));

    expect(await firstTap, isTrue);
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.detail?.status, RequestStatus.fulfilled);
    expect(cubit.state.isClosing, isFalse);
    expect(refreshCount, 1);
    verify(
      () => closeRequest('req-1', status: RequestStatus.fulfilled),
    ).called(1);
  });

  test('cancelRequest handles not_allowed and invalid_status failures', () async {
    when(
      () => getRequestDetail('req-1'),
    ).thenAnswer((_) async => Right(makeDetail()));

    for (final code in [
      BackendErrorCode.notAllowed,
      BackendErrorCode.invalidStatus,
    ]) {
      when(
        () => closeRequest('req-1', status: RequestStatus.cancelled),
      ).thenAnswer((_) async => Left(ServerFailure(code: code)));

      final cubit = buildCubit();
      await cubit.load('req-1');
      final ok = await cubit.cancelRequest();
      await Future<void>.delayed(Duration.zero);

      expect(ok, isFalse);
      expect(cubit.state.closeFailureCode, code);
      cubit.clearCloseFailure();
      expect(cubit.state.closeFailureCode, isNull);
    }
  });

  test('openDirections delegates coordinates and hospital label', () async {
    when(
      () => getRequestDetail('req-1'),
    ).thenAnswer((_) async => Right(makeDetail()));

    final cubit = buildCubit();
    await cubit.load('req-1');

    expect(await cubit.openDirections(), isTrue);
    verify(
      () => openDirections(
        const OpenDirectionsParams(
          latitude: 27.7051,
          longitude: 85.3137,
          label: 'Bir Hospital',
        ),
      ),
    ).called(1);
  });
}
