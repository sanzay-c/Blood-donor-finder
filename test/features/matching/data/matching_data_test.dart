import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/matching/data/datasources/matching_remote_data_source.dart';
import 'package:blood_donor_finder/features/matching/data/dev/dev_dummy_matching_repository.dart';
import 'package:blood_donor_finder/features/matching/data/models/search_progress_model.dart';
import 'package:blood_donor_finder/features/matching/data/repositories/matching_repository_impl.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/search_progress.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/data/dev/dev_dummy_request_store.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

class MockMatchingRemoteDataSource extends Mock
    implements MatchingRemoteDataSource {}

void main() {
  final lastBatch = DateTime.utc(2026, 12, 22, 12);
  final neededBy = DateTime.utc(2026, 12, 22, 18);
  final expiresAt = DateTime.utc(2026, 12, 22, 14);

  Map<String, dynamic> requestRow() => {
    'id': 'req-1',
    'status': 'open',
    'units': 2,
    'search_radius_km': 5,
    'last_batch_at': lastBatch.toIso8601String(),
    'expires_at': expiresAt.toIso8601String(),
    'patient_blood_group': 'A+',
    'hospital_name': 'Bir Hospital',
    'urgency': 'urgent',
    'needed_by': neededBy.toIso8601String(),
  };

  SearchProgress buildProgress({
    RequestStatus status = RequestStatus.open,
    int notified = 1,
    int accepted = 0,
    int declined = 0,
    int donated = 0,
  }) {
    return SearchProgress(
      requestId: 'req-1',
      status: status,
      patientBloodGroup: BloodGroup.aPositive,
      units: 2,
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

  group('mapMatchingPostgrestException', () {
    test('maps known backend codes from exact message and prefixes', () {
      for (final code in BackendErrorCode.all) {
        for (final message in [
          code,
          '$code: detail',
          ' ${code.toUpperCase()} ',
        ]) {
          final mapped = mapMatchingPostgrestException(
            PostgrestException(message: message),
          );
          expect(mapped, isA<ServerException>(), reason: message);
          expect((mapped as ServerException).code, code, reason: message);
        }
      }
    });

    test('maps permission denied code even with network words', () {
      final mapped = mapMatchingPostgrestException(
        const PostgrestException(
          message: 'network connection permission denied',
          code: '42501',
        ),
      );
      expect((mapped as ServerException).code, BackendErrorCode.notAllowed);
    });

    test('maps missing request to request_not_found', () {
      final mapped = mapMatchingPostgrestException(
        const PostgrestException(message: 'No rows', code: 'PGRST116'),
      );
      expect(
        (mapped as ServerException).code,
        BackendErrorCode.requestNotFound,
      );
    });

    test('maps network-like failures to NetworkException', () {
      for (final exception in const [
        PostgrestException(message: 'SocketException: failed host lookup'),
        PostgrestException(message: 'network is unreachable'),
        PostgrestException(message: 'connection closed'),
        PostgrestException(message: 'request timeout'),
        PostgrestException(message: 'ClientException: offline'),
        PostgrestException(message: 'could not load', details: 'failed host'),
        PostgrestException(message: 'could not load', hint: 'socket error'),
      ]) {
        expect(
          mapMatchingPostgrestException(exception),
          isA<NetworkException>(),
          reason: '${exception.message} ${exception.details} ${exception.hint}',
        );
      }
    });

    test('maps expired or missing auth to not_authenticated', () {
      for (final exception in const [
        PostgrestException(message: 'JWT expired', code: 'PGRST301'),
        PostgrestException(message: 'invalid jwt', code: 'PGRST302'),
        PostgrestException(message: 'jwt expired'),
        PostgrestException(message: 'not authenticated'),
      ]) {
        expect(
          (mapMatchingPostgrestException(exception) as ServerException).code,
          BackendErrorCode.notAuthenticated,
          reason: exception.message,
        );
      }
    });

    test('keeps unknown codes and defaults to server_error', () {
      final coded = mapMatchingPostgrestException(
        const PostgrestException(message: 'failure', code: 'XX000'),
      );
      final uncoded = mapMatchingPostgrestException(
        const PostgrestException(message: 'failure'),
      );
      expect((coded as ServerException).code, 'XX000');
      expect(coded.message, 'failure');
      expect((uncoded as ServerException).code, 'server_error');
    });
  });

  group('SearchProgressModel', () {
    test('aggregates anonymous match statuses without donor ids', () {
      final progress = SearchProgressModel.fromRows(
        request: requestRow(),
        matches: const [
          {'status': 'notified'},
          {'status': 'accepted'},
          {'status': 'declined'},
          {'status': 'donated'},
          {'status': 'accepted'},
          {'status': 'notified'},
        ],
      );

      expect(progress.requestId, 'req-1');
      expect(progress.status, RequestStatus.open);
      expect(progress.patientBloodGroup, BloodGroup.aPositive);
      expect(progress.units, 2);
      expect(progress.hospitalName, 'Bir Hospital');
      expect(progress.urgency, RequestUrgency.urgent);
      expect(progress.radiusKm, 5);
      expect(progress.notifiedCount, 6);
      expect(progress.acceptedCount, 2);
      expect(progress.declinedCount, 1);
      expect(progress.donatedCount, 1);
      expect(progress.acceptedForUnits, 3);
      expect(progress.hasEnoughAccepted, isTrue);
      expect(progress.nextBatchAt, lastBatch.add(const Duration(minutes: 10)));
      expect(progress.lastBatchAt, lastBatch);
      expect(progress.expiresAt, expiresAt);
      expect(progress.neededBy, neededBy);
    });

    test('handles empty matches and numeric values', () {
      final row = requestRow()
        ..['units'] = 2.0
        ..['search_radius_km'] = '5';
      final progress = SearchProgressModel.fromRows(
        request: row,
        matches: const [],
      );

      expect(progress.notifiedCount, 0);
      expect(progress.noDonorsNotified, isTrue);
      expect(progress.acceptedForUnits, 0);
    });

    test('supports terminal status values', () {
      for (final status in RequestStatus.values) {
        final row = requestRow()..['status'] = status.value;
        final progress = SearchProgressModel.fromRows(
          request: row,
          matches: const [],
        );
        expect(progress.status, status);
      }
    });

    test('rejects malformed rows', () {
      expect(
        () => SearchProgressModel.fromRows(
          request: requestRow()..['status'] = 'paused',
          matches: const [],
        ),
        throwsFormatException,
      );
      expect(
        () => SearchProgressModel.fromRows(
          request: requestRow()..['patient_blood_group'] = 'C+',
          matches: const [],
        ),
        throwsFormatException,
      );
      expect(
        () => SearchProgressModel.fromRows(
          request: requestRow()..remove('hospital_name'),
          matches: const [],
        ),
        throwsFormatException,
      );
      expect(
        () => SearchProgressModel.fromRows(
          request: requestRow()..['units'] = 0,
          matches: const [],
        ),
        throwsFormatException,
      );
      expect(
        () => SearchProgressModel.fromRows(
          request: requestRow(),
          matches: const [
            {'status': 'cancelled'},
          ],
        ),
        throwsFormatException,
      );
    });
  });

  group('MatchingRepositoryImpl', () {
    late MockMatchingRemoteDataSource remote;
    late MatchingRepositoryImpl repository;

    setUp(() {
      remote = MockMatchingRemoteDataSource();
      repository = MatchingRepositoryImpl(remote);
    });

    test('maps stream progress to Right', () async {
      final progress = buildProgress();
      when(
        () => remote.watchSearchProgress('req-1'),
      ).thenAnswer((_) => Stream.value(progress));

      final result = await repository.watchSearchProgress('req-1').first;

      expect(result, Right<Failure, SearchProgress>(progress));
      verify(() => remote.watchSearchProgress('req-1')).called(1);
    });

    test('maps stream exceptions to typed failures', () async {
      final cases = <Object, Failure>{
        const NetworkException('offline'): const NetworkFailure('offline'),
        const AuthException('expired', 'not_authenticated'): const AuthFailure(
          'expired',
          'not_authenticated',
        ),
        const ValidationException('bad input'): const ValidationFailure(
          'bad input',
        ),
        const ServerException(
          code: BackendErrorCode.notAllowed,
          message: 'no',
        ): const ServerFailure(
          code: BackendErrorCode.notAllowed,
          message: 'no',
        ),
        const CacheException('cache'): const UnknownFailure('cache'),
        StateError('boom'): const UnknownFailure('Bad state: boom'),
      };
      for (final entry in cases.entries) {
        when(
          () => remote.watchSearchProgress('req-1'),
        ).thenAnswer((_) => Stream.error(entry.key));

        final result = await repository.watchSearchProgress('req-1').first;

        expect(result, Left<Failure, SearchProgress>(entry.value));
      }
      verify(() => remote.watchSearchProgress('req-1')).called(cases.length);
    });

    test('closes the request with the given status', () async {
      when(
        () => remote.closeRequest('req-1', status: 'cancelled'),
      ).thenAnswer((_) async {});

      final result = await repository.closeRequest(
        'req-1',
        status: 'cancelled',
      );

      expect(result, const Right<Failure, Unit>(unit));
      verify(() => remote.closeRequest('req-1', status: 'cancelled')).called(1);
    });

    test('maps close exceptions to typed failures', () async {
      when(() => remote.closeRequest('req-1', status: 'cancelled')).thenThrow(
        const ServerException(code: BackendErrorCode.notAllowed, message: 'no'),
      );

      final result = await repository.closeRequest(
        'req-1',
        status: 'cancelled',
      );

      expect(
        result,
        const Left<Failure, Unit>(
          ServerFailure(code: BackendErrorCode.notAllowed, message: 'no'),
        ),
      );
    });

    test('maps unexpected close errors to UnknownFailure', () async {
      when(
        () => remote.closeRequest('req-1', status: 'cancelled'),
      ).thenThrow(Exception('boom'));

      final result = await repository.closeRequest(
        'req-1',
        status: 'cancelled',
      );

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) => expect(failure, isA<UnknownFailure>()),
        (_) => fail('Expected failure'),
      );
    });
  });

  group('DevDummyMatchingRepository', () {
    late DevDummyRequestStore store;
    late DevDummyMatchingRepository repository;

    setUp(() {
      store = DevDummyRequestStore();
      repository = DevDummyMatchingRepository(store);
    });

    test('exposes progress for a newly created request', () async {
      final before = DateTime.now();
      final id = store.add(
        NewRequestDraft(
          patientBloodGroup: BloodGroup.oNegative,
          units: 2,
          hospitalName: 'Patan Hospital',
          latitude: 27.67,
          longitude: 85.32,
          neededBy: before.add(const Duration(hours: 2)),
          urgency: RequestUrgency.critical,
        ),
      );

      final progress = await repository.watchSearchProgress(id).first;

      expect(progress.isRight(), isTrue);
      final value = progress.getOrElse((_) => throw StateError('no'));
      expect(value.requestId, id);
      expect(value.status, RequestStatus.open);
      expect(value.patientBloodGroup, BloodGroup.oNegative);
      expect(value.notifiedCount, 1);
      expect(value.radiusKm, 5);
      expect(value.hospitalName, 'Patan Hospital');
    });

    test('cancels once and emits the cancelled progress', () async {
      final id = store.add(
        const NewRequestDraft(
          patientBloodGroup: BloodGroup.bPositive,
          units: 1,
          hospitalName: 'Bir Hospital',
        ),
      );
      final events = <SearchProgress>[];
      final subscription = store.watchProgress(id).listen(events.add);
      addTearDown(subscription.cancel);
      await pumpEventQueue();
      expect(events.single.status, RequestStatus.open);

      final result = await repository.closeRequest(
        id,
        status: RequestStatus.cancelled.value,
      );
      await pumpEventQueue();

      expect(result, const Right<Failure, Unit>(unit));
      expect(events.last.status, RequestStatus.cancelled);
      expect(store.openRequests, isEmpty);
      expect(
        await repository.closeRequest(id, status: 'cancelled'),
        const Left<Failure, Unit>(
          ServerFailure(code: BackendErrorCode.notAllowed),
        ),
      );
    });

    test('rejects unknown ids and unsupported statuses', () async {
      final unknown = await repository.closeRequest(
        'missing',
        status: 'cancelled',
      );
      final invalid = await repository.closeRequest(
        'missing',
        status: 'expired',
      );

      expect(
        unknown,
        const Left<Failure, Unit>(
          ServerFailure(code: BackendErrorCode.notAllowed),
        ),
      );
      expect(
        invalid,
        const Left<Failure, Unit>(
          ServerFailure(code: BackendErrorCode.requestClosed),
        ),
      );
    });
  });
}
