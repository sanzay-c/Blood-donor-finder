import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/app_user.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/get_current_user.dart';
import 'package:blood_donor_finder/features/matching/domain/usecases/build_share_text.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/domain/entities/match_summary.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_detail.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_filter.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_page_result.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:blood_donor_finder/features/request/domain/entities/timeline_step.dart';
import 'package:blood_donor_finder/features/request/domain/repositories/directions_launcher.dart';
import 'package:blood_donor_finder/features/request/domain/repositories/request_repository.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/build_timeline.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/get_my_requests.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/get_request_detail.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/open_directions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockRequestRepository extends Mock implements RequestRepository {}

class MockGetCurrentUser extends Mock implements GetCurrentUser {}

class MockDirectionsLauncher extends Mock implements DirectionsLauncher {}

void main() {
  final createdAt = DateTime(2026, 12, 22, 9, 0);
  final neededBy = DateTime(2026, 12, 22, 15, 0);
  final expiresAt = DateTime(2026, 12, 22, 18, 0);
  final closedAt = DateTime(2026, 12, 22, 12, 30);

  RequestDetail makeDetail({
    String requesterId = 'user-1',
    RequestStatus status = RequestStatus.open,
    DateTime? closed,
    List<MatchSummary> matches = const [],
  }) {
    return RequestDetail(
      id: 'req-1',
      requesterId: requesterId,
      patientBloodGroup: BloodGroup.oPositive,
      units: 2,
      hospitalName: 'Bir Hospital',
      latitude: 27.7051,
      longitude: 85.3137,
      urgency: RequestUrgency.urgent,
      neededBy: neededBy,
      note: 'Emergency ward',
      status: status,
      searchRadiusKm: 5,
      createdAt: createdAt,
      closedAt: closed,
      expiresAt: expiresAt,
      matches: matches,
    );
  }

  setUpAll(() {
    registerFallbackValue(const NoParams());
  });

  group('BuildTimeline', () {
    const buildTimeline = BuildTimeline();

    test('open with no matches marks created completed and notified next', () {
      final steps = buildTimeline(makeDetail());

      expect(steps, [
        TimelineStep(
          kind: TimelineStepKind.created,
          state: TimelineStepState.completed,
          timestamp: createdAt,
        ),
        const TimelineStep(
          kind: TimelineStepKind.donorsNotified,
          state: TimelineStepState.next,
          count: 0,
        ),
        const TimelineStep(
          kind: TimelineStepKind.firstAccepted,
          state: TimelineStepState.future,
          count: 0,
        ),
      ]);
    });

    test('open with notified-only matches uses earliest notifiedAt', () {
      final firstNotified = DateTime(2026, 12, 22, 9, 2);
      final laterNotified = DateTime(2026, 12, 22, 9, 5);

      final steps = buildTimeline(
        makeDetail(
          matches: [
            MatchSummary(
              id: 'm2',
              status: MatchStatus.notified,
              notifiedAt: laterNotified,
              respondedAt: null,
            ),
            MatchSummary(
              id: 'm1',
              status: MatchStatus.notified,
              notifiedAt: firstNotified,
              respondedAt: null,
            ),
          ],
        ),
      );

      expect(steps, [
        TimelineStep(
          kind: TimelineStepKind.created,
          state: TimelineStepState.completed,
          timestamp: createdAt,
        ),
        TimelineStep(
          kind: TimelineStepKind.donorsNotified,
          state: TimelineStepState.completed,
          timestamp: firstNotified,
          count: 2,
        ),
        const TimelineStep(
          kind: TimelineStepKind.firstAccepted,
          state: TimelineStepState.next,
          count: 0,
        ),
      ]);
    });

    test('open with accepted matches shows earliest accepted and next donation', () {
      final notified = DateTime(2026, 12, 22, 9, 2);
      final accepted1 = DateTime(2026, 12, 22, 9, 10);
      final accepted2 = DateTime(2026, 12, 22, 9, 15);

      final steps = buildTimeline(
        makeDetail(
          matches: [
            MatchSummary(
              id: 'm1',
              status: MatchStatus.notified,
              notifiedAt: notified,
              respondedAt: null,
            ),
            MatchSummary(
              id: 'm2',
              status: MatchStatus.accepted,
              notifiedAt: notified,
              respondedAt: accepted2,
            ),
            MatchSummary(
              id: 'm3',
              status: MatchStatus.accepted,
              notifiedAt: notified,
              respondedAt: accepted1,
            ),
          ],
        ),
      );

      expect(steps, [
        TimelineStep(
          kind: TimelineStepKind.created,
          state: TimelineStepState.completed,
          timestamp: createdAt,
        ),
        TimelineStep(
          kind: TimelineStepKind.donorsNotified,
          state: TimelineStepState.completed,
          timestamp: notified,
          count: 3,
        ),
        TimelineStep(
          kind: TimelineStepKind.firstAccepted,
          state: TimelineStepState.completed,
          timestamp: accepted1,
          count: 2,
        ),
        const TimelineStep(
          kind: TimelineStepKind.donationConfirmed,
          state: TimelineStepState.next,
          count: 0,
        ),
      ]);
    });

    test('open with donated match counts donated as accepted and completed next', () {
      final notified = DateTime(2026, 12, 22, 9, 2);
      final donatedTime = DateTime(2026, 12, 22, 10, 0);

      final steps = buildTimeline(
        makeDetail(
          matches: [
            MatchSummary(
              id: 'm1',
              status: MatchStatus.donated,
              notifiedAt: notified,
              respondedAt: donatedTime,
            ),
          ],
        ),
      );

      expect(steps, [
        TimelineStep(
          kind: TimelineStepKind.created,
          state: TimelineStepState.completed,
          timestamp: createdAt,
        ),
        TimelineStep(
          kind: TimelineStepKind.donorsNotified,
          state: TimelineStepState.completed,
          timestamp: notified,
          count: 1,
        ),
        TimelineStep(
          kind: TimelineStepKind.firstAccepted,
          state: TimelineStepState.completed,
          timestamp: donatedTime,
          count: 1,
        ),
        const TimelineStep(
          kind: TimelineStepKind.donationConfirmed,
          state: TimelineStepState.completed,
          count: 1,
        ),
        const TimelineStep(
          kind: TimelineStepKind.completed,
          state: TimelineStepState.next,
        ),
      ]);
    });

    test('fulfilled without donated matches omits donationConfirmed and includes closedAt', () {
      final notified = DateTime(2026, 12, 22, 9, 2);
      final steps = buildTimeline(
        makeDetail(
          status: RequestStatus.fulfilled,
          closed: closedAt,
          matches: [
            MatchSummary(
              id: 'm1',
              status: MatchStatus.notified,
              notifiedAt: notified,
              respondedAt: null,
            ),
          ],
        ),
      );

      expect(steps, [
        TimelineStep(
          kind: TimelineStepKind.created,
          state: TimelineStepState.completed,
          timestamp: createdAt,
        ),
        TimelineStep(
          kind: TimelineStepKind.donorsNotified,
          state: TimelineStepState.completed,
          timestamp: notified,
          count: 1,
        ),
        const TimelineStep(
          kind: TimelineStepKind.firstAccepted,
          state: TimelineStepState.future,
          count: 0,
        ),
        TimelineStep(
          kind: TimelineStepKind.completed,
          state: TimelineStepState.completed,
          timestamp: closedAt,
        ),
      ]);
    });

    test('cancelled and expired handle both non-null and null closedAt', () {
      for (final (status, kind) in [
        (RequestStatus.cancelled, TimelineStepKind.cancelled),
        (RequestStatus.expired, TimelineStepKind.expired),
      ]) {
        final withTime = buildTimeline(
          makeDetail(status: status, closed: closedAt),
        );
        expect(
          withTime.last,
          TimelineStep(
            kind: kind,
            state: TimelineStepState.completed,
            timestamp: closedAt,
          ),
        );

        final withoutTime = buildTimeline(
          makeDetail(status: status, closed: null),
        );
        expect(
          withoutTime.last,
          TimelineStep(
            kind: kind,
            state: TimelineStepState.completed,
            timestamp: null,
          ),
        );
        expect(withoutTime[1].state, TimelineStepState.future);
        expect(withoutTime[2].state, TimelineStepState.future);
      }
    });
  });

  group('GetRequestDetail ownership check', () {
    late MockRequestRepository repository;
    late MockGetCurrentUser getCurrentUser;
    late GetRequestDetail useCase;

    setUp(() {
      repository = MockRequestRepository();
      getCurrentUser = MockGetCurrentUser();
      useCase = GetRequestDetail(repository, getCurrentUser);
    });

    test('returns request_not_found when requestId is empty', () async {
      final result = await useCase('   ');

      expect(
        result,
        const Left<Failure, RequestDetail>(
          ServerFailure(
            code: BackendErrorCode.requestNotFound,
            message: 'Request not found',
          ),
        ),
      );
      verifyZeroInteractions(getCurrentUser);
      verifyZeroInteractions(repository);
    });

    test('returns not_authenticated when no user is signed in', () async {
      when(
        () => getCurrentUser(any()),
      ).thenAnswer((_) async => const Right<Failure, AppUser?>(null));

      final result = await useCase('req-1');

      expect(
        result,
        const Left<Failure, RequestDetail>(
          AuthFailure('Not authenticated', BackendErrorCode.notAuthenticated),
        ),
      );
      verifyZeroInteractions(repository);
    });

    test('returns request_not_found when requesterId belongs to another user', () async {
      when(() => getCurrentUser(any())).thenAnswer(
        (_) async => const Right<Failure, AppUser?>(
          AppUser(id: 'user-me', email: 'me@example.com'),
        ),
      );
      when(() => repository.getRequestDetail('req-1')).thenAnswer(
        (_) async => Right(makeDetail(requesterId: 'other-user')),
      );

      final result = await useCase('req-1');

      expect(
        result,
        const Left<Failure, RequestDetail>(
          ServerFailure(
            code: BackendErrorCode.requestNotFound,
            message: 'Request not found',
          ),
        ),
      );
    });

    test('returns detail when requesterId matches signed-in user', () async {
      final detail = makeDetail(requesterId: 'user-me');
      when(() => getCurrentUser(any())).thenAnswer(
        (_) async => const Right<Failure, AppUser?>(
          AppUser(id: 'user-me', email: 'me@example.com'),
        ),
      );
      when(
        () => repository.getRequestDetail('req-1'),
      ).thenAnswer((_) async => Right(detail));

      final result = await useCase(' req-1 ');

      expect(result, Right<Failure, RequestDetail>(detail));
      verify(() => repository.getRequestDetail('req-1')).called(1);
    });
  });

  group('GetMyRequests', () {
    late MockRequestRepository repository;
    late GetMyRequests useCase;

    setUp(() {
      repository = MockRequestRepository();
      useCase = GetMyRequests(repository);
    });

    test('rejects negative page numbers', () async {
      final result = await useCase(
        const GetMyRequestsParams(filter: RequestFilter.all, page: -1),
      );

      expect(
        result,
        const Left<Failure, RequestPageResult>(
          ValidationFailure('Invalid page number'),
        ),
      );
      verifyZeroInteractions(repository);
    });

    test('forwards filter and page to repository', () async {
      const page = RequestPageResult(items: [], hasMore: false);
      when(
        () => repository.getMyRequests(filter: RequestFilter.open, page: 2),
      ).thenAnswer((_) async => const Right(page));

      final result = await useCase(
        const GetMyRequestsParams(filter: RequestFilter.open, page: 2),
      );

      expect(result, const Right<Failure, RequestPageResult>(page));
    });
  });

  group('OpenDirections', () {
    late MockDirectionsLauncher launcher;
    late OpenDirections useCase;

    setUp(() {
      launcher = MockDirectionsLauncher();
      useCase = OpenDirections(launcher);
    });

    test('trims hospital label and returns unit when opened', () async {
      when(
        () => launcher.launch(
          latitude: 27.7,
          longitude: 85.3,
          label: 'Bir Hospital',
        ),
      ).thenAnswer((_) async => true);

      final result = await useCase(
        const OpenDirectionsParams(
          latitude: 27.7,
          longitude: 85.3,
          label: '  Bir Hospital  ',
        ),
      );

      expect(result, const Right<Failure, Unit>(unit));
    });

    test('returns UnknownFailure when launcher fails', () async {
      when(
        () => launcher.launch(
          latitude: 27.7,
          longitude: 85.3,
          label: 'Bir Hospital',
        ),
      ).thenAnswer((_) async => false);

      final result = await useCase(
        const OpenDirectionsParams(
          latitude: 27.7,
          longitude: 85.3,
          label: 'Bir Hospital',
        ),
      );

      expect(result.isLeft(), isTrue);
    });
  });

  group('BuildShareText.forDetails', () {
    test('builds privacy-safe text without phone numbers', () {
      final text = const BuildShareText().forDetails(
        patientBloodGroup: BloodGroup.bNegative,
        units: 3,
        hospitalName: ' Patan Hospital ',
        neededByText: 'Dec 22, 2026, 3:00 PM',
        labels: const ShareTextLabels(
          appName: 'Blood Donor Finder',
          bloodGroupLabel: 'Blood group',
          unitsLabel: 'Units',
          hospitalLabel: 'Hospital',
          neededByLabel: 'Needed by',
        ),
      );

      expect(
        text,
        'Blood Donor Finder\n'
        'Blood group: B-\n'
        'Units: 3\n'
        'Hospital: Patan Hospital\n'
        'Needed by: Dec 22, 2026, 3:00 PM',
      );
      expect(RegExp(r'\d{7,}').hasMatch(text), isFalse);
    });
  });
}
