import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/incoming/data/datasources/incoming_remote_data_source.dart';
import 'package:blood_donor_finder/features/incoming/data/models/contact_info_model.dart';
import 'package:blood_donor_finder/features/incoming/data/models/incoming_request_model.dart';
import 'package:blood_donor_finder/features/incoming/data/repositories/incoming_repository_impl.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/contact_info.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_filter.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_page_result.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_request.dart';
import 'package:blood_donor_finder/features/request/domain/entities/match_summary.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../incoming_test_helpers.dart';

class MockIncomingRemoteDataSource extends Mock
    implements IncomingRemoteDataSource {}

void main() {
  group('IncomingRequestModel', () {
    test('maps RPC coordinates and statuses, ignoring encoded location', () {
      final request = IncomingRequestModel.fromRow(incomingRequestRow());

      expect(request.matchId, 'match-1');
      expect(request.matchStatus, MatchStatus.notified);
      expect(request.patientBloodGroup.value, 'O+');
      expect(request.latitude, closeTo(27.7172, 1e-6));
      expect(request.longitude, closeTo(85.324, 1e-6));
      expect(request.distanceKm, 2.4);
      expect(request.note, 'Ward 2');
      expect(request.canRespond, isTrue);
      expect(request.toString(), 'IncomingRequest(redacted)');
    });

    test('rejects invalid coordinates and status values', () {
      expect(
        () => IncomingRequestModel.fromRow(incomingRequestRow()..['lat'] = 95),
        throwsFormatException,
      );
      expect(
        () => IncomingRequestModel.fromRow(
          incomingRequestRow()..['match_status'] = 'unknown',
        ),
        throwsFormatException,
      );
    });
  });

  test('ContactInfoModel parses values without exposing them in toString', () {
    final parsed = ContactInfoModel.fromRow({
      'full_name': '  Asha Rai ',
      'phone': ' +9779812345678 ',
    });

    expect(
      parsed,
      const ContactInfo(fullName: 'Asha Rai', phone: '+9779812345678'),
    );
    expect(parsed.toString(), 'ContactInfo(redacted)');
    expect(
      () => ContactInfoModel.fromRow({'full_name': 'Asha Rai', 'phone': ''}),
      throwsFormatException,
    );
  });

  group('IncomingRepositoryImpl', () {
    late MockIncomingRemoteDataSource remote;
    late IncomingRepositoryImpl repository;

    setUp(() {
      remote = MockIncomingRemoteDataSource();
      repository = IncomingRepositoryImpl(remote);
    });

    test('forwards list query and detail read', () async {
      final request = incomingRequest();
      const page = IncomingPageResult(items: [], hasMore: false);
      when(
        () => remote.listIncomingRequests(
          filter: IncomingFilter.pending,
          limit: 20,
          offset: 40,
        ),
      ).thenAnswer((_) async => page);
      when(
        () => remote.getIncomingRequest('match-1'),
      ).thenAnswer((_) async => request);

      expect(
        await repository.listIncomingRequests(
          filter: IncomingFilter.pending,
          limit: 20,
          offset: 40,
        ),
        const Right<Failure, IncomingPageResult>(page),
      );
      expect(
        await repository.getIncomingRequest('match-1'),
        Right<Failure, IncomingRequest>(request),
      );
    });

    test('maps action and contact errors to typed failures', () async {
      when(
        () => remote.respondToRequest(matchId: 'match-1', accept: true),
      ).thenThrow(
        const ServerException(
          code: BackendErrorCode.requestFull,
          message: 'request_full',
        ),
      );
      when(
        () => remote.withdrawAcceptance('match-1'),
      ).thenThrow(const NetworkException('offline'));
      when(() => remote.getContact('match-1')).thenThrow(
        const ServerException(
          code: BackendErrorCode.notAllowed,
          message: 'not_allowed',
        ),
      );

      expect(
        await repository.respondToRequest(matchId: 'match-1', accept: true),
        const Left<Failure, Unit>(
          ServerFailure(
            code: BackendErrorCode.requestFull,
            message: 'request_full',
          ),
        ),
      );
      expect(
        await repository.withdrawAcceptance('match-1'),
        const Left<Failure, Unit>(NetworkFailure('offline')),
      );
      expect(
        await repository.getContact('match-1'),
        const Left<Failure, ContactInfo>(
          ServerFailure(
            code: BackendErrorCode.notAllowed,
            message: 'not_allowed',
          ),
        ),
      );
    });

    test('maps success for respond, withdraw, and contact', () async {
      const contact = ContactInfo(
        fullName: 'Asha Rai',
        phone: '+9779812345678',
      );
      when(
        () => remote.respondToRequest(matchId: 'match-1', accept: false),
      ).thenAnswer((_) async {});
      when(() => remote.withdrawAcceptance('match-1')).thenAnswer((_) async {});
      when(() => remote.getContact('match-1')).thenAnswer((_) async => contact);

      expect(
        await repository.respondToRequest(matchId: 'match-1', accept: false),
        const Right<Failure, Unit>(unit),
      );
      expect(
        await repository.withdrawAcceptance('match-1'),
        const Right<Failure, Unit>(unit),
      );
      expect(
        await repository.getContact('match-1'),
        const Right<Failure, ContactInfo>(contact),
      );
    });
  });
}
