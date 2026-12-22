import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/data/datasources/request_remote_data_source.dart';
import 'package:blood_donor_finder/features/request/data/datasources/url_launcher_directions_launcher.dart';
import 'package:blood_donor_finder/features/request/data/dev/dev_dummy_request_store.dart';
import 'package:blood_donor_finder/features/request/data/models/request_detail_model.dart';
import 'package:blood_donor_finder/features/request/data/models/request_summary_model.dart';
import 'package:blood_donor_finder/features/request/data/repositories/request_repository_impl.dart';
import 'package:blood_donor_finder/features/request/domain/constants/request_constants.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_detail.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_filter.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_page_result.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockRequestRemoteDataSource extends Mock
    implements RequestRemoteDataSource {}

void main() {
  group('RequestSummaryModel', () {
    Map<String, dynamic> row({String status = 'open'}) => {
      'id': 'req-1',
      'patient_blood_group': 'O+',
      'units': 3,
      'hospital_name': 'Bir Hospital',
      'urgency': 'urgent',
      'needed_by': '2026-12-22T15:00:00Z',
      'status': status,
      'created_at': '2026-12-22T09:00:00Z',
      'closed_at': status == 'open' ? null : '2026-12-22T12:00:00Z',
      'expires_at': '2026-12-22T18:00:00Z',
    };

    test('maps summary row and combines accepted and donated counts', () {
      final summary = RequestSummaryModel.fromRow(
        row(),
        acceptedCount: 1,
        donatedCount: 1,
      );

      expect(summary.id, 'req-1');
      expect(summary.patientBloodGroup, BloodGroup.oPositive);
      expect(summary.units, 3);
      expect(summary.hospitalName, 'Bir Hospital');
      expect(summary.urgency, RequestUrgency.urgent);
      expect(summary.status, RequestStatus.open);
      expect(summary.acceptedCount, 1);
      expect(summary.donatedCount, 1);
      expect(summary.acceptedForUnits, 2);
      expect(summary.closedAt, isNull);
    });

    test('throws FormatException for invalid status or counts', () {
      expect(
        () => RequestSummaryModel.fromRow(
          row(status: 'unknown'),
          acceptedCount: 0,
          donatedCount: 0,
        ),
        throwsFormatException,
      );
      expect(
        () => RequestSummaryModel.fromRow(
          row(),
          acceptedCount: -1,
          donatedCount: 0,
        ),
        throwsFormatException,
      );
    });
  });

  group('RequestDetailModel', () {
    test('parses plain lat/lng coordinates and rejects invalid ones', () {
      final detail = RequestDetailModel.fromRows(
        request: {
          'id': 'req-1',
          'patient_blood_group': 'O+',
          'units': 1,
          'hospital_name': 'Bir Hospital',
          'lat': 27.7172,
          'lng': '85.324',
          'urgency': 'normal',
          'needed_by': '2026-12-22T15:00:00Z',
          'status': 'open',
          'search_radius_km': 5,
          'created_at': '2026-12-22T09:00:00Z',
          'expires_at': '2026-12-22T18:00:00Z',
        },
        matches: const [],
        fallbackRequesterId: 'owner-from-auth',
      );
      expect(detail.requesterId, 'owner-from-auth');
      expect(detail.latitude, closeTo(27.7172, 1e-6));
      expect(detail.longitude, closeTo(85.324, 1e-6));

      final rpcDetail = RequestDetailModel.fromRows(
        request: {
          'id': 'req-2',
          'patient_blood_group': 'O+',
          'units': 1,
          'hospital_name': 'Bir Hospital',
          'location': '0101000020E6100000',
          'lat': 27.701,
          'lng': 85.319,
          'urgency': 'normal',
          'needed_by': '2026-12-22T15:00:00Z',
          'status': 'open',
          'search_radius_km': 5,
          'created_at': '2026-12-22T09:00:00Z',
          'expires_at': '2026-12-22T18:00:00Z',
        },
        matches: const [],
        fallbackRequesterId: 'owner-from-auth',
      );
      expect(rpcDetail.latitude, closeTo(27.701, 1e-6));
      expect(rpcDetail.longitude, closeTo(85.319, 1e-6));

      expect(
        () => RequestDetailModel.fromRows(
          request: {
            'id': 'req-1',
            'requester_id': 'owner-1',
            'patient_blood_group': 'O+',
            'units': 1,
            'hospital_name': 'Bir Hospital',
            'lat': 95.0,
            'lng': 85.324,
            'urgency': 'normal',
            'needed_by': '2026-12-22T15:00:00Z',
            'status': 'open',
            'search_radius_km': 5,
            'created_at': '2026-12-22T09:00:00Z',
            'expires_at': '2026-12-22T18:00:00Z',
          },
          matches: const [],
        ),
        throwsFormatException,
      );
    });

    test('maps detail and anonymous matches and sorts accepted donors', () {
      final detail = RequestDetailModel.fromRows(
        request: {
          'id': 'req-1',
          'requester_id': 'owner-1',
          'patient_blood_group': 'A-',
          'units': 2,
          'hospital_name': 'TUTH',
          'lat': 27.73,
          'lng': 85.33,
          'urgency': 'critical',
          'needed_by': '2026-12-22T15:00:00Z',
          'note': '  ICU gate  ',
          'status': 'open',
          'search_radius_km': 10,
          'created_at': '2026-12-22T09:00:00Z',
          'closed_at': null,
          'expires_at': '2026-12-22T18:00:00Z',
        },
        matches: [
          {
            'id': 'm1',
            'status': 'notified',
            'notified_at': '2026-12-22T09:01:00Z',
            'responded_at': null,
          },
          {
            'id': 'm2',
            'status': 'accepted',
            'notified_at': '2026-12-22T09:01:00Z',
            'responded_at': '2026-12-22T09:20:00Z',
          },
          {
            'id': 'm3',
            'status': 'donated',
            'notified_at': '2026-12-22T09:01:00Z',
            'responded_at': '2026-12-22T09:10:00Z',
          },
        ],
      );

      expect(detail.note, 'ICU gate');
      expect(detail.notifiedCount, 3);
      expect(detail.acceptedCount, 2);
      expect(detail.donatedCount, 1);
      expect(detail.acceptedDonors.map((m) => m.id).toList(), ['m3', 'm2']);
    });
  });

  group('RequestRepositoryImpl F07 methods', () {
    late MockRequestRemoteDataSource remote;
    late RequestRepositoryImpl repository;

    setUp(() {
      remote = MockRequestRemoteDataSource();
      repository = RequestRepositoryImpl(remote);
    });

    test('getMyRequests forwards filter/page and maps failures', () async {
      const expected = RequestPageResult(items: [], hasMore: false);
      when(
        () => remote.getMyRequests(filter: RequestFilter.completed, page: 1),
      ).thenAnswer((_) async => expected);

      expect(
        await repository.getMyRequests(
          filter: RequestFilter.completed,
          page: 1,
        ),
        const Right<Failure, RequestPageResult>(expected),
      );

      when(
        () => remote.getMyRequests(filter: RequestFilter.all, page: 0),
      ).thenThrow(const NetworkException('offline'));
      expect(
        await repository.getMyRequests(filter: RequestFilter.all, page: 0),
        const Left<Failure, RequestPageResult>(NetworkFailure('offline')),
      );
    });

    test('getRequestDetail maps ServerException request_not_found', () async {
      when(() => remote.getRequestDetail('req-x')).thenThrow(
        const ServerException(
          code: BackendErrorCode.requestNotFound,
          message: 'Not found',
        ),
      );

      final result = await repository.getRequestDetail('req-x');

      expect(
        result,
        const Left<Failure, RequestDetail>(
          ServerFailure(
            code: BackendErrorCode.requestNotFound,
            message: 'Not found',
          ),
        ),
      );
    });
  });

  group('DevDummyRequestStore F07 queries', () {
    test('filters by status, paginates by 20, and updates on close', () {
      final store = DevDummyRequestStore();
      final ids = <String>[];
      for (var i = 0; i < RequestConstants.myRequestsPageSize + 2; i++) {
        ids.add(
          store.add(
            NewRequestDraft(
              patientBloodGroup: BloodGroup.aPositive,
              units: 2,
              hospitalName: 'Hospital $i',
              latitude: 27.7,
              longitude: 85.3,
              neededBy: DateTime.now().add(const Duration(hours: 3)),
            ),
          ),
        );
      }

      final page0 = store.myRequests(filter: RequestFilter.all, page: 0);
      final page1 = store.myRequests(filter: RequestFilter.all, page: 1);
      expect(page0.items.length, RequestConstants.myRequestsPageSize);
      expect(page0.hasMore, isTrue);
      expect(page1.items.length, 2);
      expect(page1.hasMore, isFalse);

      expect(
        store.closeProgress(ids.first, status: RequestStatus.fulfilled),
        isTrue,
      );
      expect(
        store.closeProgress(ids[1], status: RequestStatus.cancelled),
        isTrue,
      );

      expect(
        store.myRequests(filter: RequestFilter.completed, page: 0).items.length,
        1,
      );
      expect(
        store.myRequests(filter: RequestFilter.closed, page: 0).items.length,
        1,
      );
      expect(
        store.myRequests(filter: RequestFilter.open, page: 0).items.length,
        RequestConstants.myRequestsPageSize,
      );
      expect(store.detailFor(ids.first)?.status, RequestStatus.fulfilled);
      expect(store.detailFor(ids.first)?.closedAt, isNotNull);
    });
  });

  group('DirectionsUriBuilder', () {
    test('builds Android, iOS and fallback maps URIs', () {
      final android = DirectionsUriBuilder.primaryUri(
        latitude: 27.7172,
        longitude: 85.324,
        label: 'Bir Hospital',
        platform: TargetPlatform.android,
      );
      expect(android.scheme, 'geo');
      expect(android.toString(), contains('27.717200,85.324000'));

      final ios = DirectionsUriBuilder.primaryUri(
        latitude: 27.7172,
        longitude: 85.324,
        label: 'Bir Hospital',
        platform: TargetPlatform.iOS,
      );
      expect(ios.host, 'maps.apple.com');
      expect(ios.queryParameters['daddr'], '27.717200,85.324000');

      final web = DirectionsUriBuilder.fallbackUri(
        latitude: 27.7172,
        longitude: 85.324,
      );
      expect(web.host, 'www.google.com');
      expect(web.queryParameters['query'], '27.717200,85.324000');
    });
  });
}
