import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/search_progress.dart';
import 'package:blood_donor_finder/features/matching/domain/repositories/matching_repository.dart';
import 'package:blood_donor_finder/features/matching/domain/usecases/build_share_text.dart';
import 'package:blood_donor_finder/features/matching/domain/usecases/close_request.dart';
import 'package:blood_donor_finder/features/matching/domain/usecases/watch_search_progress.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockMatchingRepository extends Mock implements MatchingRepository {}

void main() {
  final lastBatch = DateTime(2026, 12, 22, 12);
  final neededBy = DateTime(2026, 12, 22, 18);
  final expiresAt = DateTime(2026, 12, 22, 14);

  SearchProgress buildProgress({
    RequestStatus status = RequestStatus.open,
    int accepted = 1,
    int declined = 1,
    int donated = 1,
    int notified = 5,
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

  group('RequestStatus', () {
    test('parses statuses case-insensitively', () {
      expect(RequestStatus.tryParse('open'), RequestStatus.open);
      expect(RequestStatus.tryParse(' FULFILLED '), RequestStatus.fulfilled);
      expect(RequestStatus.tryParse('cancelled'), RequestStatus.cancelled);
      expect(RequestStatus.tryParse('expired'), RequestStatus.expired);
      expect(RequestStatus.tryParse('unknown'), isNull);
      expect(RequestStatus.tryParse(null), isNull);
    });

    test('marks every non-open status as terminal', () {
      expect(RequestStatus.open.isTerminal, isFalse);
      expect(RequestStatus.fulfilled.isTerminal, isTrue);
      expect(RequestStatus.cancelled.isTerminal, isTrue);
      expect(RequestStatus.expired.isTerminal, isTrue);
    });
  });

  group('SearchProgress', () {
    test('combines accepted and donated donors for unit progress', () {
      final progress = buildProgress();

      expect(progress.acceptedForUnits, 2);
      expect(progress.hasEnoughAccepted, isTrue);
      expect(progress.hasAcceptedDonors, isTrue);
      expect(progress.noDonorsNotified, isFalse);
    });

    test('detects no donors and shortfall', () {
      final progress = buildProgress(
        notified: 0,
        accepted: 0,
        declined: 0,
        donated: 0,
        units: 3,
      );

      expect(progress.noDonorsNotified, isTrue);
      expect(progress.hasAcceptedDonors, isFalse);
      expect(progress.hasEnoughAccepted, isFalse);
      expect(progress.acceptedForUnits, 0);
    });

    test('detects next batch and clamps expiry at zero', () {
      final progress = buildProgress();

      expect(progress.isNextBatchSoon(lastBatch), isFalse);
      expect(
        progress.isNextBatchSoon(lastBatch.add(const Duration(minutes: 10))),
        isTrue,
      );
      expect(
        progress.remainingUntilExpiry(lastBatch),
        const Duration(hours: 2),
      );
      expect(
        progress.remainingUntilExpiry(
          expiresAt.add(const Duration(minutes: 1)),
        ),
        Duration.zero,
      );
    });

    test('builds a similar draft without time, pin, or note', () {
      final progress = buildProgress();

      expect(
        progress.toSimilarDraft(),
        const NewRequestDraft(
          patientBloodGroup: BloodGroup.aPositive,
          units: 2,
          hospitalName: 'Bir Hospital',
          urgency: RequestUrgency.urgent,
        ),
      );
      final draft = progress.toSimilarDraft();
      expect(draft.neededBy, isNull);
      expect(draft.hasLocation, isFalse);
      expect(draft.note, isEmpty);
    });

    test('copies only status while preserving all other fields', () {
      final progress = buildProgress();

      final cancelled = progress.copyWith(status: RequestStatus.cancelled);

      expect(cancelled.status, RequestStatus.cancelled);
      expect(cancelled.isTerminal, isTrue);
      expect(cancelled.requestId, progress.requestId);
      expect(cancelled.notifiedCount, progress.notifiedCount);
      expect(cancelled.expiresAt, progress.expiresAt);
    });
  });

  group('BuildShareText', () {
    test('builds a privacy-safe message with localized labels', () {
      final text = const BuildShareText()(
        progress: buildProgress(),
        neededByText: 'Dec 22, 2026, 6:00 PM',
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
        'Blood group: A+\n'
        'Units: 2\n'
        'Hospital: Bir Hospital\n'
        'Needed by: Dec 22, 2026, 6:00 PM',
      );
      expect(RegExp(r'\d{7,}').hasMatch(text), isFalse);
    });
  });

  group('matching use cases', () {
    late MockMatchingRepository repository;

    setUp(() {
      repository = MockMatchingRepository();
    });

    test('WatchSearchProgress trims the request id', () async {
      final progress = buildProgress();
      when(
        () => repository.watchSearchProgress('req-1'),
      ).thenAnswer((_) => Stream.value(Right(progress)));

      final result = await WatchSearchProgress(repository)('  req-1  ').first;

      expect(result, Right<Failure, SearchProgress>(progress));
    });

    test('CloseRequest cancels the trimmed request id', () async {
      when(
        () => repository.closeRequest('req-1', status: 'cancelled'),
      ).thenAnswer((_) async => const Right(unit));

      final result = await CloseRequest(repository)(' req-1 ');

      expect(result, const Right<Failure, Unit>(unit));
      verify(
        () => repository.closeRequest('req-1', status: 'cancelled'),
      ).called(1);
    });
  });
}
