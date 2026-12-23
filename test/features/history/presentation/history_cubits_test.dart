import 'dart:async';

import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/events/request_refresh_signal.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/history/domain/entities/donation_page_result.dart';
import 'package:blood_donor_finder/features/history/domain/entities/donation_record.dart';
import 'package:blood_donor_finder/features/history/domain/entities/donation_summary.dart';
import 'package:blood_donor_finder/features/history/domain/usecases/get_donation_summary.dart';
import 'package:blood_donor_finder/features/history/domain/usecases/list_my_donations.dart';
import 'package:blood_donor_finder/features/history/domain/usecases/mark_donated.dart';
import 'package:blood_donor_finder/features/history/presentation/bloc/confirm_donation_cubit.dart';
import 'package:blood_donor_finder/features/history/presentation/bloc/history_donations_cubit.dart';
import 'package:blood_donor_finder/features/history/presentation/bloc/history_overview_cubit.dart';
import 'package:blood_donor_finder/features/history/presentation/bloc/pending_confirmations_cubit.dart';
import 'package:blood_donor_finder/features/home/domain/entities/eligibility.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/calculate_eligibility.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/get_donation_gap_days.dart';
import 'package:blood_donor_finder/features/incoming/domain/constants/incoming_constants.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_filter.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_page_result.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_request.dart';
import 'package:blood_donor_finder/features/incoming/domain/usecases/list_incoming_requests.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/get_my_donor_profile.dart';
import 'package:blood_donor_finder/features/request/domain/entities/match_summary.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetDonationSummary extends Mock implements GetDonationSummary {}

class MockGetMyDonorProfile extends Mock implements GetMyDonorProfile {}

class MockGetDonationGapDays extends Mock implements GetDonationGapDays {}

class MockCalculateEligibility extends Mock implements CalculateEligibility {}

class MockListMyDonations extends Mock implements ListMyDonations {}

class MockMarkDonated extends Mock implements MarkDonated {}

class MockListIncomingRequests extends Mock implements ListIncomingRequests {}

void main() {
  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const CalculateEligibilityParams(
        lastDonationDate: null,
        donationGapDays: 90,
      ),
    );
    registerFallbackValue(const ListMyDonationsParams());
    registerFallbackValue(
      const ListIncomingRequestsParams(filter: IncomingFilter.accepted),
    );
  });

  DonationRecord donation(String id, {DateTime? date}) {
    return DonationRecord(
      id: id,
      donatedOn: date ?? DateTime(2026, 12, 20),
      requestId: 'req-$id',
      hospitalName: 'Hospital $id',
      patientBloodGroup: BloodGroup.oPositive,
    );
  }

  DonorProfile profile({DateTime? lastDonationDate}) {
    return DonorProfile(
      bloodGroup: BloodGroup.oPositive,
      dateOfBirth: DateTime(2000, 1, 1),
      district: 'Kathmandu',
      latitude: 27.7,
      longitude: 85.3,
      lastDonationDate: lastDonationDate ?? DateTime(2026, 11, 1),
    );
  }

  IncomingRequest incoming(
    String matchId, {
    MatchStatus matchStatus = MatchStatus.accepted,
    RequestStatus requestStatus = RequestStatus.open,
  }) {
    return IncomingRequest(
      matchId: matchId,
      matchStatus: matchStatus,
      notifiedAt: DateTime(2026, 12, 22, 9),
      respondedAt: matchStatus == MatchStatus.notified
          ? null
          : DateTime(2026, 12, 22, 9, 5),
      requestId: 'req-$matchId',
      patientBloodGroup: BloodGroup.aPositive,
      units: 1,
      hospitalName: 'Bir Hospital',
      latitude: 27.7,
      longitude: 85.3,
      neededBy: DateTime(2026, 12, 23, 9),
      urgency: RequestUrgency.urgent,
      note: null,
      requestStatus: requestStatus,
      expiresAt: DateTime(2026, 12, 23, 12),
      distanceKm: 2.4,
    );
  }

  group('HistoryOverviewCubit', () {
    late MockGetDonationSummary getSummary;
    late MockGetMyDonorProfile getProfile;
    late MockGetDonationGapDays getGapDays;
    late MockCalculateEligibility calculateEligibility;
    late RequestRefreshSignal refreshSignal;

    setUp(() {
      getSummary = MockGetDonationSummary();
      getProfile = MockGetMyDonorProfile();
      getGapDays = MockGetDonationGapDays();
      calculateEligibility = MockCalculateEligibility();
      refreshSignal = RequestRefreshSignal();
      addTearDown(refreshSignal.dispose);

      when(() => getSummary(const NoParams())).thenAnswer(
        (_) async => const Right(DonationSummary(totalDonations: 3)),
      );
      when(
        () => getProfile(const NoParams()),
      ).thenAnswer((_) async => Right(profile()));
      when(
        () => getGapDays(const NoParams()),
      ).thenAnswer((_) async => const Right(90));
      when(() => calculateEligibility(any())).thenAnswer(
        (_) async => Right(
          Eligibility(
            canDonateNow: false,
            daysRemaining: 60,
            nextEligibleDate: DateTime(2027, 1, 30),
          ),
        ),
      );
    });

    HistoryOverviewCubit build() {
      final cubit = HistoryOverviewCubit(
        getSummary,
        getProfile,
        getGapDays,
        calculateEligibility,
        refreshSignal,
      );
      addTearDown(cubit.close);
      return cubit;
    }

    test('loads donor summary, profile date, gap, and eligibility', () async {
      final cubit = build();

      await cubit.load();

      expect(cubit.state.status, HistoryOverviewStatus.ready);
      expect(cubit.state.summary?.totalDonations, 3);
      expect(cubit.state.isDonor, isTrue);
      expect(cubit.state.lastDonationDate, DateTime(2026, 11, 1));
      expect(cubit.state.eligibility?.daysRemaining, 60);
      final params =
          verify(() => calculateEligibility(captureAny())).captured.single
              as CalculateEligibilityParams;
      expect(params.lastDonationDate, DateTime(2026, 11, 1));
      expect(params.donationGapDays, 90);
    });

    test('shows non-donor state when profile is null', () async {
      when(
        () => getProfile(const NoParams()),
      ).thenAnswer((_) async => const Right(null));

      final cubit = build();
      await cubit.load();

      expect(cubit.state.status, HistoryOverviewStatus.ready);
      expect(cubit.state.isDonor, isFalse);
      expect(cubit.state.lastDonationDate, isNull);
      expect(cubit.state.summary?.totalDonations, 3);
    });

    test('maps offline and server failures', () async {
      when(
        () => getSummary(const NoParams()),
      ).thenAnswer((_) async => const Left(NetworkFailure('offline')));

      final cubit = build();
      await cubit.load();
      expect(cubit.state.status, HistoryOverviewStatus.offline);
      expect(cubit.state.failureCode, BackendErrorCode.networkError);

      when(() => getSummary(const NoParams())).thenAnswer(
        (_) async => const Right(DonationSummary(totalDonations: 1)),
      );
      when(() => getProfile(const NoParams())).thenAnswer(
        (_) async => const Left(ServerFailure(code: 'profile_failed')),
      );

      await cubit.load();
      expect(cubit.state.status, HistoryOverviewStatus.failure);
      expect(cubit.state.failureCode, 'profile_failed');
    });

    test('keeps loaded summary on refresh failure and recovers', () async {
      final cubit = build();
      await cubit.load();

      when(
        () => getSummary(const NoParams()),
      ).thenAnswer((_) async => const Left(NetworkFailure('offline')));
      await cubit.refresh();

      expect(cubit.state.status, HistoryOverviewStatus.ready);
      expect(cubit.state.summary?.totalDonations, 3);
      expect(cubit.state.refreshFailureCode, BackendErrorCode.networkError);

      when(() => getSummary(const NoParams())).thenAnswer(
        (_) async => const Right(DonationSummary(totalDonations: 5)),
      );
      await cubit.refresh();

      expect(cubit.state.summary?.totalDonations, 5);
      expect(cubit.state.refreshFailureCode, isNull);
    });

    test('refreshes on RequestRefreshSignal after initial load', () async {
      final cubit = build();
      await cubit.load();
      when(() => getSummary(const NoParams())).thenAnswer(
        (_) async => const Right(DonationSummary(totalDonations: 7)),
      );

      refreshSignal.notify();
      await pumpEventQueue();

      expect(cubit.state.summary?.totalDonations, 7);
    });
  });

  group('HistoryDonationsCubit', () {
    late MockListMyDonations listDonations;
    late RequestRefreshSignal refreshSignal;

    setUp(() {
      listDonations = MockListMyDonations();
      refreshSignal = RequestRefreshSignal();
      addTearDown(refreshSignal.dispose);
    });

    HistoryDonationsCubit build() {
      final cubit = HistoryDonationsCubit(listDonations, refreshSignal);
      addTearDown(cubit.close);
      return cubit;
    }

    test('loads ready, empty, failure, and offline states', () async {
      when(() => listDonations(const ListMyDonationsParams())).thenAnswer(
        (_) async =>
            Right(DonationPageResult(items: [donation('d1')], hasMore: false)),
      );
      final cubit = build();
      await cubit.load();
      expect(cubit.state.status, HistoryDonationsStatus.ready);
      expect(cubit.state.items, hasLength(1));

      when(() => listDonations(const ListMyDonationsParams())).thenAnswer(
        (_) async => const Right(DonationPageResult(items: [], hasMore: false)),
      );
      await cubit.load();
      expect(cubit.state.status, HistoryDonationsStatus.empty);

      when(
        () => listDonations(const ListMyDonationsParams()),
      ).thenAnswer((_) async => const Left(ServerFailure(code: 'boom')));
      await cubit.load();
      expect(cubit.state.status, HistoryDonationsStatus.failure);
      expect(cubit.state.failureCode, 'boom');

      when(
        () => listDonations(const ListMyDonationsParams()),
      ).thenAnswer((_) async => const Left(NetworkFailure('offline')));
      await cubit.load();
      expect(cubit.state.status, HistoryDonationsStatus.offline);
      expect(cubit.state.failureCode, BackendErrorCode.networkError);
    });

    test('appends pages, dedupes, and stops at end', () async {
      when(() => listDonations(const ListMyDonationsParams())).thenAnswer(
        (_) async => Right(
          DonationPageResult(
            items: [donation('d1'), donation('d2')],
            hasMore: true,
          ),
        ),
      );
      when(
        () => listDonations(const ListMyDonationsParams(offset: 2)),
      ).thenAnswer(
        (_) async => Right(
          DonationPageResult(
            items: [donation('d2'), donation('d3')],
            hasMore: false,
          ),
        ),
      );

      final cubit = build();
      await cubit.load();
      expect(cubit.state.hasMore, isTrue);

      await cubit.loadMore();
      expect(cubit.state.items.map((item) => item.id), ['d1', 'd2', 'd3']);
      expect(cubit.state.hasMore, isFalse);
      expect(cubit.state.isLoadingMore, isFalse);

      await cubit.loadMore();
      verifyNever(() => listDonations(const ListMyDonationsParams(offset: 4)));
    });

    test('retains items on load-more failure and retries', () async {
      when(() => listDonations(const ListMyDonationsParams())).thenAnswer(
        (_) async =>
            Right(DonationPageResult(items: [donation('d1')], hasMore: true)),
      );
      when(
        () => listDonations(const ListMyDonationsParams(offset: 1)),
      ).thenAnswer((_) async => const Left(NetworkFailure('offline')));

      final cubit = build();
      await cubit.load();
      await cubit.loadMore();

      expect(cubit.state.items, hasLength(1));
      expect(cubit.state.loadMoreFailureCode, BackendErrorCode.networkError);

      when(
        () => listDonations(const ListMyDonationsParams(offset: 1)),
      ).thenAnswer(
        (_) async =>
            Right(DonationPageResult(items: [donation('d2')], hasMore: false)),
      );
      await cubit.retryLoadMore();

      expect(cubit.state.items.map((item) => item.id), ['d1', 'd2']);
      expect(cubit.state.loadMoreFailureCode, isNull);
    });

    test('retains items on refresh failure and replaces on success', () async {
      when(() => listDonations(const ListMyDonationsParams())).thenAnswer(
        (_) async =>
            Right(DonationPageResult(items: [donation('d1')], hasMore: false)),
      );
      final cubit = build();
      await cubit.load();

      when(
        () => listDonations(const ListMyDonationsParams()),
      ).thenAnswer((_) async => const Left(ServerFailure(code: 'refresh')));
      await cubit.refresh();

      expect(cubit.state.status, HistoryDonationsStatus.ready);
      expect(cubit.state.items.single.id, 'd1');
      expect(cubit.state.refreshFailureCode, 'refresh');

      when(() => listDonations(const ListMyDonationsParams())).thenAnswer(
        (_) async =>
            Right(DonationPageResult(items: [donation('d2')], hasMore: false)),
      );
      await cubit.refresh();

      expect(cubit.state.items.single.id, 'd2');
      expect(cubit.state.refreshFailureCode, isNull);
    });

    test('refresh signal reloads loaded donations', () async {
      when(() => listDonations(const ListMyDonationsParams())).thenAnswer(
        (_) async =>
            Right(DonationPageResult(items: [donation('d1')], hasMore: false)),
      );
      final cubit = build();
      await cubit.load();
      when(() => listDonations(const ListMyDonationsParams())).thenAnswer(
        (_) async => Right(
          DonationPageResult(
            items: [donation('d1'), donation('d2')],
            hasMore: false,
          ),
        ),
      );

      refreshSignal.notify();
      await pumpEventQueue();

      expect(cubit.state.items, hasLength(2));
    });
  });

  group('ConfirmDonationCubit', () {
    late MockGetDonationGapDays getGapDays;
    late MockMarkDonated markDonated;
    late RequestRefreshSignal refreshSignal;

    setUp(() {
      getGapDays = MockGetDonationGapDays();
      markDonated = MockMarkDonated();
      refreshSignal = RequestRefreshSignal();
      addTearDown(refreshSignal.dispose);
    });

    ConfirmDonationCubit build() {
      final cubit = ConfirmDonationCubit(
        getGapDays,
        markDonated,
        refreshSignal,
      );
      addTearDown(cubit.close);
      return cubit;
    }

    test('loads and caches gap days, and reports gap failure', () async {
      when(
        () => getGapDays(const NoParams()),
      ).thenAnswer((_) async => const Left(ServerFailure(code: 'gap')));

      final cubit = build();
      expect(await cubit.loadGapDays(), isFalse);
      expect(cubit.state.status, ConfirmDonationStatus.gapFailure);
      expect(cubit.state.failureCode, 'gap');

      when(
        () => getGapDays(const NoParams()),
      ).thenAnswer((_) async => const Right(90));
      expect(await cubit.loadGapDays(), isTrue);
      expect(cubit.state.status, ConfirmDonationStatus.idle);
      expect(cubit.state.gapDays, 90);

      expect(await cubit.loadGapDays(), isTrue);
      verify(() => getGapDays(const NoParams())).called(2);
    });

    test(
      'submits once, prevents double taps, emits success and signal',
      () async {
        final completer = Completer<Either<Failure, Unit>>();
        when(
          () => getGapDays(const NoParams()),
        ).thenAnswer((_) async => const Right(90));
        when(() => markDonated('match-1')).thenAnswer((_) => completer.future);

        final cubit = build();
        var signalCount = 0;
        final sub = refreshSignal.stream.listen((_) => signalCount++);
        addTearDown(sub.cancel);

        expect(await cubit.markDonated('match-1'), isFalse);
        await cubit.loadGapDays();

        final first = cubit.markDonated('  match-1  ');
        expect(cubit.state.status, ConfirmDonationStatus.submitting);
        expect(cubit.state.matchId, 'match-1');
        expect(await cubit.markDonated('match-2'), isFalse);

        completer.complete(const Right(unit));
        expect(await first, isTrue);
        await pumpEventQueue();

        expect(cubit.state.status, ConfirmDonationStatus.success);
        expect(signalCount, 1);
        verify(() => markDonated('match-1')).called(1);
        verifyNever(() => markDonated('match-2'));

        cubit.clearOutcome();
        expect(cubit.state.status, ConfirmDonationStatus.idle);
        expect(cubit.state.gapDays, 90);
      },
    );

    test(
      'stale failure notifies refresh signal; ordinary failure does not',
      () async {
        when(
          () => getGapDays(const NoParams()),
        ).thenAnswer((_) async => const Right(90));

        final cubit = build();
        await cubit.loadGapDays();
        var signalCount = 0;
        final sub = refreshSignal.stream.listen((_) => signalCount++);
        addTearDown(sub.cancel);

        when(() => markDonated('stale')).thenAnswer(
          (_) async =>
              const Left(ServerFailure(code: BackendErrorCode.notAllowed)),
        );
        expect(await cubit.markDonated('stale'), isFalse);
        await pumpEventQueue();
        expect(cubit.state.status, ConfirmDonationStatus.failure);
        expect(cubit.state.failureCode, BackendErrorCode.notAllowed);
        expect(signalCount, 1);

        when(() => markDonated('normal')).thenAnswer(
          (_) async => const Left(ServerFailure(code: 'server_error')),
        );
        expect(await cubit.markDonated('normal'), isFalse);
        await pumpEventQueue();
        expect(cubit.state.failureCode, 'server_error');
        expect(signalCount, 1);
        verify(() => markDonated('stale')).called(1);
      },
    );
  });

  group('PendingConfirmationsCubit', () {
    late MockListIncomingRequests listIncoming;
    late RequestRefreshSignal refreshSignal;

    setUp(() {
      listIncoming = MockListIncomingRequests();
      refreshSignal = RequestRefreshSignal();
      addTearDown(refreshSignal.dispose);
    });

    PendingConfirmationsCubit build() {
      final cubit = PendingConfirmationsCubit(listIncoming, refreshSignal);
      addTearDown(cubit.close);
      return cubit;
    }

    test('paginates accepted open matches and dedupes', () async {
      when(
        () => listIncoming(
          const ListIncomingRequestsParams(
            filter: IncomingFilter.accepted,
            limit: IncomingConstants.maxLimit,
            offset: 0,
          ),
        ),
      ).thenAnswer(
        (_) async => Right(
          IncomingPageResult(
            items: [
              incoming('m1'),
              incoming('m2', matchStatus: MatchStatus.notified),
              incoming('m3', requestStatus: RequestStatus.fulfilled),
              incoming('m1'),
            ],
            hasMore: true,
          ),
        ),
      );
      when(
        () => listIncoming(
          const ListIncomingRequestsParams(
            filter: IncomingFilter.accepted,
            limit: IncomingConstants.maxLimit,
            offset: 4,
          ),
        ),
      ).thenAnswer(
        (_) async =>
            Right(IncomingPageResult(items: [incoming('m4')], hasMore: false)),
      );

      final cubit = build();
      await cubit.load();

      expect(cubit.state.status, PendingConfirmationsStatus.ready);
      expect(cubit.state.items.map((item) => item.matchId), ['m1', 'm4']);
    });

    test('maps failure/offline and retry reloads empty state', () async {
      when(
        () => listIncoming(any()),
      ).thenAnswer((_) async => const Left(NetworkFailure('offline')));
      final cubit = build();

      await cubit.load();
      expect(cubit.state.status, PendingConfirmationsStatus.offline);
      expect(cubit.state.failureCode, BackendErrorCode.networkError);

      when(
        () => listIncoming(any()),
      ).thenAnswer((_) async => const Left(ServerFailure(code: 'pending')));
      await cubit.retry();
      expect(cubit.state.status, PendingConfirmationsStatus.failure);
      expect(cubit.state.failureCode, 'pending');

      when(() => listIncoming(any())).thenAnswer(
        (_) async => const Right(IncomingPageResult(items: [], hasMore: false)),
      );
      await cubit.retry();
      expect(cubit.state.status, PendingConfirmationsStatus.empty);
      expect(cubit.state.items, isEmpty);
    });

    test('refresh retains items on failure and signal refreshes', () async {
      when(() => listIncoming(any())).thenAnswer(
        (_) async =>
            Right(IncomingPageResult(items: [incoming('m1')], hasMore: false)),
      );
      final cubit = build();
      await cubit.load();

      when(
        () => listIncoming(any()),
      ).thenAnswer((_) async => const Left(ServerFailure(code: 'refresh')));
      await cubit.retry();
      expect(cubit.state.status, PendingConfirmationsStatus.ready);
      expect(cubit.state.items.single.matchId, 'm1');
      expect(cubit.state.refreshFailureCode, 'refresh');

      when(() => listIncoming(any())).thenAnswer(
        (_) async => Right(
          IncomingPageResult(
            items: [incoming('m1'), incoming('m2')],
            hasMore: false,
          ),
        ),
      );
      refreshSignal.notify();
      await pumpEventQueue();
      expect(cubit.state.items, hasLength(2));
    });
  });
}
