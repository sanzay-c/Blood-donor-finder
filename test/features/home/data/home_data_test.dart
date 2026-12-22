import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/auth/data/dev/dev_dummy_auth.dart';
import 'package:blood_donor_finder/features/home/data/datasources/home_remote_data_source.dart';
import 'package:blood_donor_finder/features/home/data/dev/dev_dummy_home_repository.dart';
import 'package:blood_donor_finder/features/home/data/models/my_open_request_model.dart';
import 'package:blood_donor_finder/features/home/data/models/nearby_request_model.dart';
import 'package:blood_donor_finder/features/home/data/repositories/home_repository_impl.dart';
import 'package:blood_donor_finder/features/home/domain/entities/my_open_request.dart';
import 'package:blood_donor_finder/features/home/domain/entities/nearby_request.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/data/dev/dev_dummy_request_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthException;

class MockHomeRemoteDataSource extends Mock implements HomeRemoteDataSource {}

void main() {
  group('NearbyRequestModel', () {
    final neededByUtc = DateTime.utc(2026, 12, 22, 10, 30);

    test('parses a valid nearby row and trims text', () {
      final model = NearbyRequestModel.fromJson({
        'id': ' r1 ',
        'patient_blood_group': 'AB-',
        'hospital_name': ' Teaching Hospital ',
        'urgency': 'URGENT',
        'needed_by': neededByUtc.toIso8601String(),
        'distance_km': '4.2',
      });

      final entity = model.toEntity();
      expect(entity.id, 'r1');
      expect(entity.patientBloodGroup, BloodGroup.abNegative);
      expect(entity.hospitalName, 'Teaching Hospital');
      expect(entity.urgency, RequestUrgency.urgent);
      expect(entity.neededBy, neededByUtc.toLocal());
      expect(entity.distanceKm, 4.2);
    });

    test('accepts numeric distance and zero distance', () {
      final model = NearbyRequestModel.fromJson({
        'id': 'r2',
        'patient_blood_group': 'O+',
        'hospital_name': 'Bir Hospital',
        'urgency': 'normal',
        'needed_by': neededByUtc.toIso8601String(),
        'distance_km': 0,
      });

      expect(model.distanceKm, 0);
      expect(model.toEntity().isUrgentOrCritical, isFalse);
    });

    test('rejects missing or invalid fields', () {
      final valid = <String, dynamic>{
        'id': 'r1',
        'patient_blood_group': 'O+',
        'hospital_name': 'Bir Hospital',
        'urgency': 'normal',
        'needed_by': neededByUtc.toIso8601String(),
        'distance_km': 1.0,
      };
      final invalidRows = <Map<String, dynamic>>[
        {...valid, 'id': '  '},
        {...valid, 'patient_blood_group': 'Z+'},
        {...valid, 'hospital_name': null},
        {...valid, 'urgency': 'emergency'},
        {...valid, 'needed_by': 'not-a-date'},
        {...valid, 'distance_km': -0.1},
        {...valid, 'distance_km': 'far'},
      ];

      for (final row in invalidRows) {
        expect(
          () => NearbyRequestModel.fromJson(row),
          throwsFormatException,
        );
      }
    });
  });

  group('MyOpenRequestModel', () {
    final neededByUtc = DateTime.utc(2026, 12, 23, 8);

    test('parses a valid own request row', () {
      final model = MyOpenRequestModel.fromJson({
        'id': 'req-1',
        'patient_blood_group': 'B+',
        'units': '2',
        'hospital_name': 'Patan Hospital',
        'status': 'open',
        'needed_by': neededByUtc.toIso8601String(),
      });

      final entity = model.toEntity();
      expect(
        entity,
        MyOpenRequest(
          id: 'req-1',
          patientBloodGroup: BloodGroup.bPositive,
          units: 2,
          hospitalName: 'Patan Hospital',
          neededBy: neededByUtc.toLocal(),
        ),
      );
    });

    test('accepts numeric units', () {
      final model = MyOpenRequestModel.fromJson({
        'id': 'req-2',
        'patient_blood_group': 'A-',
        'units': 3,
        'hospital_name': 'Bir Hospital',
        'needed_by': neededByUtc.toIso8601String(),
      });

      expect(model.units, 3);
    });

    test('rejects missing or invalid fields', () {
      final valid = <String, dynamic>{
        'id': 'req-1',
        'patient_blood_group': 'B+',
        'units': 2,
        'hospital_name': 'Patan Hospital',
        'needed_by': neededByUtc.toIso8601String(),
      };
      final invalidRows = <Map<String, dynamic>>[
        {...valid, 'id': ''},
        {...valid, 'patient_blood_group': 'C+'},
        {...valid, 'units': 0},
        {...valid, 'units': 'two'},
        {...valid, 'hospital_name': ''},
        {...valid, 'needed_by': null},
      ];

      for (final row in invalidRows) {
        expect(
          () => MyOpenRequestModel.fromJson(row),
          throwsFormatException,
        );
      }
    });
  });

  group('mapHomePostgrestException', () {
    test('maps network-like failures to NetworkException', () {
      final mapped = mapHomePostgrestException(
        const PostgrestException(message: 'SocketException: failed host lookup'),
      );

      expect(mapped, isA<NetworkException>());
    });

    test('maps permission errors to not_allowed', () {
      final mapped = mapHomePostgrestException(
        const PostgrestException(message: 'permission denied', code: '42501'),
      );

      expect(mapped, isA<ServerException>());
      expect((mapped as ServerException).code, BackendErrorCode.notAllowed);
    });

    test('maps expired or missing auth to not_authenticated', () {
      for (final exception in [
        const PostgrestException(message: 'JWT expired', code: 'PGRST301'),
        const PostgrestException(message: 'not authenticated'),
      ]) {
        final mapped = mapHomePostgrestException(exception);
        expect(
          (mapped as ServerException).code,
          BackendErrorCode.notAuthenticated,
        );
      }
    });

    test('recognizes known backend codes from the message prefix', () {
      final mapped = mapHomePostgrestException(
        const PostgrestException(message: 'request_full: all units accepted'),
      );

      expect(
        (mapped as ServerException).code,
        BackendErrorCode.requestFull,
      );
    });

    test('keeps other Postgres codes and defaults to server_error', () {
      final coded = mapHomePostgrestException(
        const PostgrestException(message: 'failure', code: 'XX000'),
      );
      final uncoded = mapHomePostgrestException(
        const PostgrestException(message: 'failure'),
      );

      expect((coded as ServerException).code, 'XX000');
      expect((uncoded as ServerException).code, 'server_error');
    });
  });

  group('HomeRepositoryImpl', () {
    late MockHomeRemoteDataSource remote;
    late HomeRepositoryImpl repository;

    final requests = [
      NearbyRequest(
        id: 'r1',
        patientBloodGroup: BloodGroup.oPositive,
        hospitalName: 'Bir Hospital',
        urgency: RequestUrgency.critical,
        neededBy: DateTime(2026, 12, 22),
        distanceKm: 2.5,
      ),
    ];
    final ownRequests = [
      MyOpenRequest(
        id: 'own-1',
        patientBloodGroup: BloodGroup.aPositive,
        units: 1,
        hospitalName: 'Patan Hospital',
        neededBy: DateTime(2026, 12, 23),
      ),
    ];

    setUp(() {
      remote = MockHomeRemoteDataSource();
      repository = HomeRepositoryImpl(remote);
    });

    test('returns nearby requests on success', () async {
      when(
        () => remote.getNearbyRequests(
          latitude: 27.72,
          longitude: 85.32,
          radiusKm: 25,
        ),
      ).thenAnswer((_) async => requests);

      final result = await repository.getNearbyRequests(
        latitude: 27.72,
        longitude: 85.32,
        radiusKm: 25,
      );

      expect(result.isRight(), isTrue);
      expect(result.getOrElse((_) => []), requests);
    });

    test('maps NetworkException to NetworkFailure', () async {
      when(
        () => remote.getNearbyRequests(
          latitude: any(named: 'latitude'),
          longitude: any(named: 'longitude'),
          radiusKm: any(named: 'radiusKm'),
        ),
      ).thenThrow(const NetworkException('offline'));

      final result = await repository.getNearbyRequests(
        latitude: 27.72,
        longitude: 85.32,
        radiusKm: 25,
      );

      expect(result, const Left<Failure, List<NearbyRequest>>(
        NetworkFailure('offline'),
      ));
    });

    test('maps AuthException with code to AuthFailure', () async {
      when(() => remote.getMyDisplayName()).thenThrow(
        const AuthException('No active session', 'not_authenticated'),
      );

      final result = await repository.getMyDisplayName();

      expect(
        result,
        const Left<Failure, String>(
          AuthFailure('No active session', 'not_authenticated'),
        ),
      );
    });

    test('maps ValidationException to ValidationFailure', () async {
      when(() => remote.getDonationGapDays()).thenThrow(
        const ValidationException('Invalid radius'),
      );

      final result = await repository.getDonationGapDays();

      expect(
        result,
        const Left<Failure, int>(ValidationFailure('Invalid radius')),
      );
    });

    test('maps ServerException to ServerFailure keeping code', () async {
      when(() => remote.getDonationGapDays()).thenThrow(
        const ServerException(code: 'rate_limited', message: 'slow down'),
      );

      final result = await repository.getDonationGapDays();

      expect(
        result,
        const Left<Failure, int>(
          ServerFailure(code: 'rate_limited', message: 'slow down'),
        ),
      );
    });

    test('maps CacheException and unexpected errors', () async {
      when(() => remote.getDonationGapDays()).thenThrow(
        const CacheException('cache error'),
      );
      final cached = await repository.getDonationGapDays();
      expect(
        cached,
        const Left<Failure, int>(UnknownFailure('cache error')),
      );

      when(() => remote.getMyOpenRequests()).thenThrow(StateError('boom'));
      final unexpected = await repository.getMyOpenRequests();
      expect(unexpected, const Left<Failure, List<MyOpenRequest>>(
        UnknownFailure(),
      ));
    });

    test('delegates own requests, donation gap, and display name', () async {
      when(
        () => remote.getMyOpenRequests(),
      ).thenAnswer((_) async => ownRequests);
      when(
        () => remote.getDonationGapDays(),
      ).thenAnswer((_) async => 90);
      when(
        () => remote.getMyDisplayName(),
      ).thenAnswer((_) async => 'Asha Rai');

      final own = await repository.getMyOpenRequests();
      final gap = await repository.getDonationGapDays();
      final name = await repository.getMyDisplayName();

      expect(own.getOrElse((_) => []), ownRequests);
      expect(gap, const Right<Failure, int>(90));
      expect(name, const Right<Failure, String>('Asha Rai'));
    });
  });

  group('DevDummyHomeRepository', () {
    test('filters dummy nearby requests by radius', () async {
      final repository = DevDummyHomeRepository(
        DevDummyBackend(),
        DevDummyRequestStore(),
      );

      final wide = await repository.getNearbyRequests(
        latitude: 27.72,
        longitude: 85.32,
        radiusKm: 25,
      );
      final narrow = await repository.getNearbyRequests(
        latitude: 27.72,
        longitude: 85.32,
        radiusKm: 5,
      );

      expect(wide.getOrElse((_) => []).length, 3);
      expect(
        narrow.getOrElse((_) => []).map((request) => request.id),
        ['dev-nearby-1', 'dev-nearby-2'],
      );
    });

    test('returns fallback config, empty own requests, and profile name',
        () async {
      final backend = DevDummyBackend();
      final repository = DevDummyHomeRepository(
        backend,
        DevDummyRequestStore(),
      );

      expect(
        await repository.getDonationGapDays(),
        const Right<Failure, int>(90),
      );
      final own = await repository.getMyOpenRequests();
      expect(own.isRight(), isTrue);
      expect(own.getOrElse((_) => []), isEmpty);
      expect(await repository.getMyDisplayName(), const Right<Failure, String>(''));
    });
  });
}
