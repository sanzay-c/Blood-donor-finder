import 'dart:async';

import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/events/request_refresh_signal.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_filter.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_page_result.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_summary.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/get_my_requests.dart';
import 'package:blood_donor_finder/features/request/presentation/bloc/my_requests_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetMyRequests extends Mock implements GetMyRequests {}

void main() {
  late MockGetMyRequests getMyRequests;
  late RequestRefreshSignal refreshSignal;

  final baseTime = DateTime(2026, 12, 22, 10);

  RequestSummary makeSummary(
    String id, {
    RequestStatus status = RequestStatus.open,
    int accepted = 1,
    int donated = 0,
  }) {
    return RequestSummary(
      id: id,
      patientBloodGroup: BloodGroup.aPositive,
      units: 2,
      hospitalName: 'Hospital $id',
      urgency: RequestUrgency.normal,
      neededBy: baseTime.add(const Duration(hours: 3)),
      status: status,
      createdAt: baseTime,
      closedAt: status.isTerminal ? baseTime.add(const Duration(hours: 1)) : null,
      expiresAt: baseTime.add(const Duration(hours: 6)),
      acceptedCount: accepted,
      donatedCount: donated,
    );
  }

  setUpAll(() {
    registerFallbackValue(
      const GetMyRequestsParams(filter: RequestFilter.all, page: 0),
    );
  });

  setUp(() {
    getMyRequests = MockGetMyRequests();
    refreshSignal = RequestRefreshSignal();
    addTearDown(refreshSignal.dispose);
  });

  MyRequestsCubit buildCubit() {
    final cubit = MyRequestsCubit(getMyRequests, refreshSignal);
    addTearDown(cubit.close);
    return cubit;
  }

  test('loads ready state, empty state, failure and offline states', () async {
    final first = makeSummary('1');
    when(
      () => getMyRequests(
        const GetMyRequestsParams(filter: RequestFilter.all, page: 0),
      ),
    ).thenAnswer(
      (_) async => Right(RequestPageResult(items: [first], hasMore: false)),
    );

    final cubit = buildCubit();
    await cubit.load();
    expect(cubit.state.status, MyRequestsStatus.ready);
    expect(cubit.state.items, [first]);
    expect(cubit.state.hasMore, isFalse);

    when(
      () => getMyRequests(
        const GetMyRequestsParams(filter: RequestFilter.all, page: 0),
      ),
    ).thenAnswer(
      (_) async => const Right(RequestPageResult(items: [], hasMore: false)),
    );
    await cubit.load();
    expect(cubit.state.status, MyRequestsStatus.empty);

    when(
      () => getMyRequests(
        const GetMyRequestsParams(filter: RequestFilter.all, page: 0),
      ),
    ).thenAnswer(
      (_) async => const Left(ServerFailure(code: 'server_error')),
    );
    await cubit.load();
    expect(cubit.state.status, MyRequestsStatus.failure);
    expect(cubit.state.failureCode, 'server_error');

    when(
      () => getMyRequests(
        const GetMyRequestsParams(filter: RequestFilter.all, page: 0),
      ),
    ).thenAnswer((_) async => const Left(NetworkFailure('offline')));
    await cubit.load();
    expect(cubit.state.status, MyRequestsStatus.offline);
    expect(cubit.state.failureCode, BackendErrorCode.networkError);
  });

  test('paginates next page, dedupes, and stops at end of list', () async {
    final item1 = makeSummary('1');
    final item2 = makeSummary('2');
    final item3 = makeSummary('3');

    when(
      () => getMyRequests(
        const GetMyRequestsParams(filter: RequestFilter.all, page: 0),
      ),
    ).thenAnswer(
      (_) async =>
          Right(RequestPageResult(items: [item1, item2], hasMore: true)),
    );
    when(
      () => getMyRequests(
        const GetMyRequestsParams(filter: RequestFilter.all, page: 1),
      ),
    ).thenAnswer(
      (_) async =>
          Right(RequestPageResult(items: [item2, item3], hasMore: false)),
    );

    final cubit = buildCubit();
    await cubit.load();
    expect(cubit.state.hasMore, isTrue);

    await cubit.loadMore();
    expect(cubit.state.items, [item1, item2, item3]);
    expect(cubit.state.hasMore, isFalse);

    // End of list: should not call page 2.
    await cubit.loadMore();
    verifyNever(
      () => getMyRequests(
        const GetMyRequestsParams(filter: RequestFilter.all, page: 2),
      ),
    );
  });

  test('filter change resets page and ignores stale in-flight page load', () async {
    final staleCompleter = Completer<Either<Failure, RequestPageResult>>();
    final openItem = makeSummary('open-1');

    when(
      () => getMyRequests(
        const GetMyRequestsParams(filter: RequestFilter.all, page: 0),
      ),
    ).thenAnswer((_) => staleCompleter.future);

    when(
      () => getMyRequests(
        const GetMyRequestsParams(filter: RequestFilter.open, page: 0),
      ),
    ).thenAnswer(
      (_) async => Right(RequestPageResult(items: [openItem], hasMore: false)),
    );

    final cubit = buildCubit();
    final oldLoad = cubit.load();
    await cubit.setFilter(RequestFilter.open);

    staleCompleter.complete(
      Right(RequestPageResult(items: [makeSummary('stale')], hasMore: true)),
    );
    await oldLoad;

    expect(cubit.state.filter, RequestFilter.open);
    expect(cubit.state.items, [openItem]);
    expect(cubit.state.hasMore, isFalse);
  });

  test('keeps loaded items on offline refresh and recovers on retry', () async {
    final item = makeSummary('1');
    when(
      () => getMyRequests(
        const GetMyRequestsParams(filter: RequestFilter.all, page: 0),
      ),
    ).thenAnswer(
      (_) async => Right(RequestPageResult(items: [item], hasMore: false)),
    );

    final cubit = buildCubit();
    await cubit.load();

    when(
      () => getMyRequests(
        const GetMyRequestsParams(filter: RequestFilter.all, page: 0),
      ),
    ).thenAnswer((_) async => const Left(NetworkFailure('offline')));

    await cubit.refresh();
    expect(cubit.state.status, MyRequestsStatus.ready);
    expect(cubit.state.items, [item]);
    expect(cubit.state.isOfflineWithItems, isTrue);

    final refreshed = makeSummary('1', accepted: 2);
    when(
      () => getMyRequests(
        const GetMyRequestsParams(filter: RequestFilter.all, page: 0),
      ),
    ).thenAnswer(
      (_) async => Right(RequestPageResult(items: [refreshed], hasMore: false)),
    );

    await cubit.retry();
    expect(cubit.state.isOfflineWithItems, isFalse);
    expect(cubit.state.items, [refreshed]);
  });

  test('handles loadMore failure, retryLoadMore, and RequestRefreshSignal', () async {
    final item1 = makeSummary('1');
    final item2 = makeSummary('2');

    when(
      () => getMyRequests(
        const GetMyRequestsParams(filter: RequestFilter.all, page: 0),
      ),
    ).thenAnswer(
      (_) async => Right(RequestPageResult(items: [item1], hasMore: true)),
    );
    when(
      () => getMyRequests(
        const GetMyRequestsParams(filter: RequestFilter.all, page: 1),
      ),
    ).thenAnswer((_) async => const Left(NetworkFailure('offline')));

    final cubit = buildCubit();
    await cubit.load();
    await cubit.loadMore();

    expect(cubit.state.isLoadingMore, isFalse);
    expect(cubit.state.loadMoreFailureCode, BackendErrorCode.networkError);
    expect(cubit.state.items, [item1]);

    when(
      () => getMyRequests(
        const GetMyRequestsParams(filter: RequestFilter.all, page: 1),
      ),
    ).thenAnswer(
      (_) async => Right(RequestPageResult(items: [item2], hasMore: false)),
    );
    await cubit.retryLoadMore();
    expect(cubit.state.loadMoreFailureCode, isNull);
    expect(cubit.state.items, [item1, item2]);

    refreshSignal.notify();
    await Future<void>.delayed(Duration.zero);
    verify(
      () => getMyRequests(
        const GetMyRequestsParams(filter: RequestFilter.all, page: 0),
      ),
    ).called(2);
  });
}
