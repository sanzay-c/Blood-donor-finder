import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/home/domain/entities/my_open_request.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/geo_point.dart';
import 'package:blood_donor_finder/features/request/data/datasources/recent_hospitals_local_data_source.dart';
import 'package:blood_donor_finder/features/request/data/datasources/request_remote_data_source.dart';
import 'package:blood_donor_finder/features/request/data/dev/dev_dummy_request_repository.dart';
import 'package:blood_donor_finder/features/request/data/dev/dev_dummy_request_store.dart';
import 'package:blood_donor_finder/features/request/data/models/create_request_rpc_params.dart';
import 'package:blood_donor_finder/features/request/data/providers/open_street_map_tile_provider.dart';
import 'package:blood_donor_finder/features/request/data/repositories/recent_hospitals_repository_impl.dart';
import 'package:blood_donor_finder/features/request/data/repositories/request_repository_impl.dart';
import 'package:blood_donor_finder/features/request/domain/constants/request_constants.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthException;

class MockRequestRemoteDataSource extends Mock
    implements RequestRemoteDataSource {}

class MockRecentHospitalsLocalDataSource extends Mock
    implements RecentHospitalsLocalDataSource {}

class MockSharedPreferences extends Mock implements SharedPreferences {}

void main() {
  final neededBy = DateTime(2026, 12, 22, 13, 30);

  NewRequestDraft validDraft() => NewRequestDraft(
    patientBloodGroup: BloodGroup.aPositive,
    units: 2,
    hospitalName: 'Bir Hospital',
    latitude: 27.7172,
    longitude: 85.324,
    neededBy: neededBy,
    urgency: RequestUrgency.urgent,
    note: 'Ward 3',
  );

  setUpAll(() {
    registerFallbackValue(CreateRequestRpcParams.fromDraft(validDraft()));
    registerFallbackValue(<String>[]);
  });

  group('mapRequestPostgrestException', () {
    test('maps known backend codes from the exact message and prefixes', () {
      for (final code in BackendErrorCode.all) {
        for (final message in [
          code,
          '$code: extra detail',
          '  ${code.toUpperCase()} detail',
        ]) {
          final mapped = mapRequestPostgrestException(
            PostgrestException(message: message),
          );

          expect(mapped, isA<ServerException>(), reason: message);
          expect((mapped as ServerException).code, code, reason: message);
        }
      }
    });

    test('maps validation codes from request creation', () {
      for (final code in [
        BackendErrorCode.invalidUnits,
        BackendErrorCode.hospitalRequired,
        BackendErrorCode.invalidHospitalName,
        BackendErrorCode.neededByRequired,
        BackendErrorCode.neededByTooSoon,
        BackendErrorCode.neededByTooFar,
        BackendErrorCode.hospitalLocationRequired,
        BackendErrorCode.noteTooLong,
      ]) {
        final mapped = mapRequestPostgrestException(
          PostgrestException(message: '$code: rejected'),
        );

        expect((mapped as ServerException).code, code);
      }
    });

    test('maps permission errors to not_allowed even with other text', () {
      final mapped = mapRequestPostgrestException(
        const PostgrestException(
          message: 'network permission denied',
          code: '42501',
        ),
      );

      expect((mapped as ServerException).code, BackendErrorCode.notAllowed);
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
          mapRequestPostgrestException(exception),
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
        final mapped = mapRequestPostgrestException(exception);

        expect(
          (mapped as ServerException).code,
          BackendErrorCode.notAuthenticated,
          reason: exception.message,
        );
      }
    });

    test('keeps unknown Postgres codes and defaults to server_error', () {
      final coded = mapRequestPostgrestException(
        const PostgrestException(message: 'failure', code: 'XX000'),
      );
      final uncoded = mapRequestPostgrestException(
        const PostgrestException(message: 'failure'),
      );

      expect((coded as ServerException).code, 'XX000');
      expect((coded).message, 'failure');
      expect((uncoded as ServerException).code, 'server_error');
    });
  });

  group('RequestRepositoryImpl', () {
    late MockRequestRemoteDataSource remote;
    late RequestRepositoryImpl repository;

    setUp(() {
      remote = MockRequestRemoteDataSource();
      repository = RequestRepositoryImpl(remote);
    });

    test('sends RPC params and returns the created request id', () async {
      when(
        () => remote.createBloodRequest(any()),
      ).thenAnswer((_) async => 'req-1');

      final result = await repository.createBloodRequest(validDraft());

      expect(result, const Right<Failure, String>('req-1'));
      final params =
          verify(() => remote.createBloodRequest(captureAny())).captured.single
              as CreateRequestRpcParams;
      expect(params.toMap()['p_hospital'], 'Bir Hospital');
      expect(params.toMap()['p_lat'], 27.7172);
      expect(params.toMap()['p_units'], 2);
    });

    test('maps every data exception to its failure', () async {
      final cases = <Object, Failure>{
        const NetworkException('offline'): const NetworkFailure('offline'),
        const AuthException('expired', 'not_authenticated'): const AuthFailure(
          'expired',
          'not_authenticated',
        ),
        const ValidationException('bad input'): const ValidationFailure(
          'bad input',
        ),
        const ServerException(code: 'rate_limited', message: 'slow down'):
            const ServerFailure(code: 'rate_limited', message: 'slow down'),
        const CacheException('cache broken'): const UnknownFailure(
          'cache broken',
        ),
      };

      for (final entry in cases.entries) {
        when(() => remote.createBloodRequest(any())).thenThrow(entry.key);
        final result = await repository.createBloodRequest(validDraft());

        expect(result, Left<Failure, String>(entry.value));
      }

      when(() => remote.createBloodRequest(any())).thenThrow(Exception('boom'));
      expect(
        await repository.createBloodRequest(validDraft()),
        const Left<Failure, String>(UnknownFailure()),
      );
    });

    test('does not call the remote for an incomplete draft', () async {
      final result = await repository.createBloodRequest(
        validDraft().copyWith(patientBloodGroup: null),
      );

      expect(
        result,
        const Left<Failure, String>(
          ValidationFailure('The request draft is incomplete'),
        ),
      );
      verifyNever(() => remote.createBloodRequest(any()));
    });

    test('maps non-finite coordinates to a validation failure', () async {
      final result = await repository.createBloodRequest(
        validDraft().copyWith(latitude: double.nan),
      );

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (_) => fail('Expected a validation failure'),
      );
      verifyNever(() => remote.createBloodRequest(any()));
    });
  });

  group('RecentHospitalsRepositoryImpl', () {
    late MockRecentHospitalsLocalDataSource local;
    late RecentHospitalsRepositoryImpl repository;

    setUp(() {
      local = MockRecentHospitalsLocalDataSource();
      repository = RecentHospitalsRepositoryImpl(local);
    });

    test('returns recent hospitals', () async {
      when(
        () => local.getRecentHospitals(),
      ).thenAnswer((_) async => ['Bir Hospital', 'Patan Hospital']);

      final result = await repository.getRecentHospitals();

      expect(result.isRight(), isTrue);
      expect(result.getOrElse((_) => []), ['Bir Hospital', 'Patan Hospital']);
    });

    test('returns unit after saving a recent hospital', () async {
      when(() => local.saveRecentHospital(any())).thenAnswer((_) async {});

      expect(
        await repository.saveRecentHospital(' Bir Hospital '),
        const Right<Failure, Unit>(unit),
      );
      verify(() => local.saveRecentHospital(' Bir Hospital ')).called(1);
    });

    test('maps local data failures on read and write', () async {
      when(
        () => local.getRecentHospitals(),
      ).thenThrow(const CacheException('disk full'));
      when(
        () => local.saveRecentHospital(any()),
      ).thenThrow(const CacheException('disk full'));

      expect(
        await repository.getRecentHospitals(),
        const Left<Failure, List<String>>(UnknownFailure('disk full')),
      );
      expect(
        await repository.saveRecentHospital('Bir Hospital'),
        const Left<Failure, Unit>(UnknownFailure('disk full')),
      );

      when(() => local.getRecentHospitals()).thenThrow(Exception('boom'));
      expect(
        await repository.getRecentHospitals(),
        const Left<Failure, List<String>>(UnknownFailure()),
      );
    });
  });

  group('SharedPreferencesRecentHospitalsLocalDataSource', () {
    late MockSharedPreferences prefs;
    late SharedPreferencesRecentHospitalsLocalDataSource dataSource;

    setUp(() {
      prefs = MockSharedPreferences();
      dataSource = SharedPreferencesRecentHospitalsLocalDataSource(prefs);
    });

    test('reads, trims, dedupes, and caps stored hospitals', () async {
      when(
        () => prefs.getStringList(RequestConstants.recentHospitalsStorageKey),
      ).thenReturn([
        '  Bir Hospital ',
        '',
        'Patan Hospital',
        'bir hospital',
        'Teaching Hospital',
        'Norvic',
        'Mediciti',
        'Grande',
      ]);

      expect(await dataSource.getRecentHospitals(), [
        'Bir Hospital',
        'Patan Hospital',
        'Teaching Hospital',
        'Norvic',
        'Mediciti',
      ]);
    });

    test('returns an empty list when nothing is stored', () async {
      when(
        () => prefs.getStringList(RequestConstants.recentHospitalsStorageKey),
      ).thenReturn(null);

      expect(await dataSource.getRecentHospitals(), isEmpty);
    });

    test('wraps read errors in CacheException', () async {
      when(
        () => prefs.getStringList(RequestConstants.recentHospitalsStorageKey),
      ).thenThrow(Exception('disk failure'));

      expect(dataSource.getRecentHospitals(), throwsA(isA<CacheException>()));
    });

    test(
      'saves a trimmed hospital first and dedupes case-insensitively',
      () async {
        when(
          () => prefs.getStringList(RequestConstants.recentHospitalsStorageKey),
        ).thenReturn(['  Bir Hospital ', 'Patan Hospital', 'bir hospital', '']);
        when(
          () => prefs.setStringList(any(), any()),
        ).thenAnswer((_) async => true);

        await dataSource.saveRecentHospital('  patan hospital  ');

        verify(
          () => prefs.setStringList(
            RequestConstants.recentHospitalsStorageKey,
            ['patan hospital', 'Bir Hospital'],
          ),
        ).called(1);
      },
    );

    test('caps the stored list at the maximum', () async {
      when(
        () => prefs.getStringList(RequestConstants.recentHospitalsStorageKey),
      ).thenReturn(['A', 'B', 'C', 'D', 'E', 'F']);
      when(
        () => prefs.setStringList(any(), any()),
      ).thenAnswer((_) async => true);

      await dataSource.saveRecentHospital('F');

      verify(
        () => prefs.setStringList(RequestConstants.recentHospitalsStorageKey, [
          'F',
          'A',
          'B',
          'C',
          'D',
        ]),
      ).called(1);
    });

    test('ignores an empty hospital name', () async {
      await dataSource.saveRecentHospital('   ');

      verifyNever(() => prefs.getStringList(any()));
      verifyNever(() => prefs.setStringList(any(), any()));
    });

    test('throws CacheException when the write fails or throws', () async {
      when(
        () => prefs.getStringList(RequestConstants.recentHospitalsStorageKey),
      ).thenReturn(const []);
      when(
        () => prefs.setStringList(any(), any()),
      ).thenAnswer((_) async => false);

      expect(
        dataSource.saveRecentHospital('Bir Hospital'),
        throwsA(isA<CacheException>()),
      );

      when(
        () => prefs.setStringList(any(), any()),
      ).thenThrow(Exception('disk failure'));

      expect(
        dataSource.saveRecentHospital('Bir Hospital'),
        throwsA(isA<CacheException>()),
      );
    });
  });

  group('OpenStreetMapTileProvider', () {
    test('exposes the OSM tile configuration and Kathmandu fallback', () {
      const provider = OpenStreetMapTileProvider();

      expect(provider.tileUrlTemplate, RequestConstants.osmTileUrlTemplate);
      expect(provider.attribution, RequestConstants.osmAttribution);
      expect(
        provider.userAgentPackageName,
        RequestConstants.osmUserAgentPackageName,
      );
      expect(
        provider.fallbackCenter,
        const GeoPoint(
          latitude: RequestConstants.fallbackMapLatitude,
          longitude: RequestConstants.fallbackMapLongitude,
        ),
      );
      expect(provider.minZoom, RequestConstants.mapMinZoom);
      expect(provider.initialZoom, RequestConstants.mapInitialZoom);
      expect(provider.maxZoom, RequestConstants.mapMaxZoom);
      expect(provider.minZoom, lessThan(provider.initialZoom));
      expect(provider.initialZoom, lessThan(provider.maxZoom));
    });
  });

  group('dev request dummy', () {
    test('stores created requests newest first for the home screen', () {
      final store = DevDummyRequestStore();
      final first = store.add(
        validDraft().copyWith(hospitalName: ' Bir Hospital '),
      );
      final second = store.add(
        validDraft().copyWith(
          patientBloodGroup: BloodGroup.oNegative,
          units: 3,
          hospitalName: 'Patan Hospital',
          neededBy: DateTime(2026, 12, 23),
        ),
      );

      expect(first, startsWith('dev-request-'));
      expect(second, startsWith('dev-request-'));
      expect(store.openRequests, [
        MyOpenRequest(
          id: second,
          patientBloodGroup: BloodGroup.oNegative,
          units: 3,
          hospitalName: 'Patan Hospital',
          neededBy: DateTime(2026, 12, 23),
        ),
        MyOpenRequest(
          id: first,
          patientBloodGroup: BloodGroup.aPositive,
          units: 2,
          hospitalName: 'Bir Hospital',
          neededBy: neededBy,
        ),
      ]);
      expect(
        () => store.openRequests.add(store.openRequests.first),
        throwsUnsupportedError,
      );
    });

    test('does not store a draft without a blood group', () {
      final store = DevDummyRequestStore();

      final id = store.add(validDraft().copyWith(patientBloodGroup: null));

      expect(id, startsWith('dev-request-'));
      expect(store.openRequests, isEmpty);
    });

    test('repository saves the draft and returns its id', () async {
      final store = DevDummyRequestStore();
      final repository = DevDummyRequestRepository(store);

      final result = await repository.createBloodRequest(validDraft());

      expect(result.isRight(), isTrue);
      final id = result.getOrElse((_) => '');
      expect(store.openRequests.single.id, id);
      expect(store.openRequests.single.hospitalName, 'Bir Hospital');
    });
  });
}
