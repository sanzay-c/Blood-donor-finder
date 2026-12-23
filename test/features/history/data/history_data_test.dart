import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/history/data/datasources/history_remote_data_source.dart';
import 'package:blood_donor_finder/features/history/data/dev/dev_dummy_history_repository.dart';
import 'package:blood_donor_finder/features/history/data/models/donation_record_model.dart';
import 'package:blood_donor_finder/features/history/data/models/donation_summary_model.dart';
import 'package:blood_donor_finder/features/history/data/repositories/history_repository_impl.dart';
import 'package:blood_donor_finder/features/history/domain/entities/donation_page_result.dart';
import 'package:blood_donor_finder/features/history/domain/entities/donation_record.dart';
import 'package:blood_donor_finder/features/history/domain/entities/donation_summary.dart';
import 'package:blood_donor_finder/features/profile/data/dev/dev_dummy_donor_profile_repository.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile_input.dart';
import 'package:blood_donor_finder/features/request/data/dev/dev_dummy_request_store.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockHistoryRemoteDataSource extends Mock
    implements HistoryRemoteDataSource {}

void main() {
  final recordRow = <String, dynamic>{
    'donation_id': ' donation-1 ',
    'donated_on': '2026-12-20T23:30:00Z',
    'request_id': 'request-1',
    'hospital_name': ' Bir Hospital ',
    'patient_blood_group': 'O+',
  };

  group('DonationRecordModel', () {
    test('parses row and keeps donated_on as a calendar date', () {
      final record = DonationRecordModel.fromRow(recordRow);

      expect(
        record,
        DonationRecord(
          id: 'donation-1',
          donatedOn: DateTime(2026, 12, 20),
          requestId: 'request-1',
          hospitalName: 'Bir Hospital',
          patientBloodGroup: BloodGroup.oPositive,
        ),
      );
      expect(record.toString(), 'DonationRecord(redacted)');
    });

    test('rejects invalid or missing values', () {
      expect(
        () => DonationRecordModel.fromRow({...recordRow, 'donation_id': ' '}),
        throwsFormatException,
      );
      expect(
        () => DonationRecordModel.fromRow({
          ...recordRow,
          'patient_blood_group': 'C+',
        }),
        throwsFormatException,
      );
      expect(
        () => DonationRecordModel.fromRow({
          ...recordRow,
          'donated_on': 'not-a-date',
        }),
        throwsFormatException,
      );
      expect(
        () =>
            DonationRecordModel.fromRow({...recordRow, 'hospital_name': null}),
        throwsFormatException,
      );
    });
  });

  group('DonationSummaryModel', () {
    test('parses null, empty list, list row, and map results', () {
      expect(
        DonationSummaryModel.fromRpcResult(null),
        const DonationSummary(totalDonations: 0),
      );
      expect(
        DonationSummaryModel.fromRpcResult(<dynamic>[]),
        const DonationSummary(totalDonations: 0),
      );
      expect(
        DonationSummaryModel.fromRpcResult([
          {'total_donations': '3', 'last_donated_on': '2026-12-20'},
        ]),
        DonationSummary(
          totalDonations: 3,
          lastDonatedOn: DateTime(2026, 12, 20),
        ),
      );
      expect(
        DonationSummaryModel.fromRpcResult({
          'total_donations': 0,
          'last_donated_on': null,
        }),
        const DonationSummary(totalDonations: 0),
      );
    });

    test('rejects negative counts and malformed rows', () {
      expect(
        () => DonationSummaryModel.fromRow({'total_donations': -1}),
        throwsFormatException,
      );
      expect(
        () => DonationSummaryModel.fromRow({'total_donations': 'nope'}),
        throwsFormatException,
      );
      expect(
        () => DonationSummaryModel.fromRow({
          'total_donations': 1,
          'last_donated_on': 'bad',
        }),
        throwsFormatException,
      );
      expect(
        () => DonationSummaryModel.fromRpcResult([1]),
        throwsFormatException,
      );
      expect(
        () => DonationSummaryModel.fromRpcResult('unexpected'),
        throwsFormatException,
      );
    });
  });

  group('HistoryRepositoryImpl', () {
    late MockHistoryRemoteDataSource remote;
    late HistoryRepositoryImpl repository;

    setUp(() {
      remote = MockHistoryRemoteDataSource();
      repository = HistoryRepositoryImpl(remote);
    });

    test('forwards summary, list, and mark calls', () async {
      const summary = DonationSummary(totalDonations: 2);
      const page = DonationPageResult(items: [], hasMore: true);
      when(() => remote.getDonationSummary()).thenAnswer((_) async => summary);
      when(
        () => remote.listMyDonations(limit: 20, offset: 40),
      ).thenAnswer((_) async => page);
      when(() => remote.markDonated('match-1')).thenAnswer((_) async {});

      expect(
        await repository.getDonationSummary(),
        const Right<Failure, DonationSummary>(summary),
      );
      expect(
        await repository.listMyDonations(limit: 20, offset: 40),
        const Right<Failure, DonationPageResult>(page),
      );
      expect(
        await repository.markDonated('match-1'),
        const Right<Failure, Unit>(unit),
      );
    });

    test('maps exceptions to typed failures', () async {
      when(() => remote.getDonationSummary()).thenThrow(
        const ServerException(
          code: BackendErrorCode.matchNotFound,
          message: 'match_not_found',
        ),
      );
      when(
        () => remote.listMyDonations(limit: 20, offset: 0),
      ).thenThrow(const NetworkException('offline'));
      when(
        () => remote.markDonated('match-1'),
      ).thenThrow(const FormatException('bad row'));

      expect(
        await repository.getDonationSummary(),
        const Left<Failure, DonationSummary>(
          ServerFailure(
            code: BackendErrorCode.matchNotFound,
            message: 'match_not_found',
          ),
        ),
      );
      expect(
        await repository.listMyDonations(limit: 20, offset: 0),
        const Left<Failure, DonationPageResult>(NetworkFailure('offline')),
      );
      expect(
        await repository.markDonated('match-1'),
        const Left<Failure, Unit>(ValidationFailure('bad row')),
      );
    });

    test('maps unexpected errors to UnknownFailure', () async {
      when(() => remote.getDonationSummary()).thenThrow(StateError('boom'));

      expect(
        await repository.getDonationSummary(),
        const Left<Failure, DonationSummary>(UnknownFailure()),
      );
    });
  });

  group('DevDummyHistoryRepository', () {
    late DevDummyRequestStore store;
    late DevDummyDonorProfileRepository profiles;
    late DevDummyHistoryRepository repository;

    final draft = NewRequestDraft(
      patientBloodGroup: BloodGroup.oPositive,
      units: 1,
      hospitalName: 'Bir Hospital',
      latitude: 27.7,
      longitude: 85.3,
      neededBy: DateTime(2026, 12, 23, 12),
    );

    setUp(() async {
      store = DevDummyRequestStore();
      profiles = DevDummyDonorProfileRepository();
      repository = DevDummyHistoryRepository(store, profiles);
      await profiles.saveDonorProfile(
        DonorProfileInput(
          bloodGroup: BloodGroup.oPositive,
          dateOfBirth: DateTime(2000, 1, 1),
          district: 'Kathmandu',
          latitude: 27.7,
          longitude: 85.3,
          isAvailable: true,
          consent: true,
        ),
      );
    });

    test('records donation, updates summary, list, and profile date', () async {
      final requestId = store.add(draft);
      final matchId = store.detailFor(requestId)!.matches.single.id;

      expect(
        await repository.getDonationSummary(),
        const Right<Failure, DonationSummary>(
          DonationSummary(totalDonations: 0),
        ),
      );
      expect(
        await repository.markDonated(matchId),
        const Right<Failure, Unit>(unit),
      );

      final summary = (await repository.getDonationSummary()).toNullable();
      expect(summary?.totalDonations, 1);
      expect(summary?.lastDonatedOn, isNotNull);

      final page = (await repository.listMyDonations(
        limit: 20,
        offset: 0,
      )).toNullable();
      expect(page?.items, hasLength(1));
      expect(page?.hasMore, isFalse);
      expect(page?.items.single.requestId, requestId);
      expect(page?.items.single.hospitalName, 'Bir Hospital');

      final profile = (await profiles.getMyDonorProfile()).toNullable();
      expect(profile?.lastDonationDate, summary?.lastDonatedOn);
      expect(store.detailFor(requestId)?.status.isTerminal, isTrue);
    });

    test('rejects repeated or unknown matches and paginates', () async {
      final firstId = store.add(draft);
      final secondId = store.add(draft);
      final firstMatch = store.detailFor(firstId)!.matches.single.id;
      final secondMatch = store.detailFor(secondId)!.matches.single.id;

      expect(
        await repository.markDonated('missing'),
        const Left<Failure, Unit>(
          ServerFailure(code: BackendErrorCode.notAllowed),
        ),
      );
      expect(
        await repository.markDonated(firstMatch),
        const Right<Failure, Unit>(unit),
      );
      expect(
        await repository.markDonated(firstMatch),
        const Left<Failure, Unit>(
          ServerFailure(code: BackendErrorCode.notAllowed),
        ),
      );
      expect(
        await repository.markDonated(secondMatch),
        const Right<Failure, Unit>(unit),
      );

      final firstPage = (await repository.listMyDonations(
        limit: 1,
        offset: 0,
      )).toNullable();
      final secondPage = (await repository.listMyDonations(
        limit: 1,
        offset: 1,
      )).toNullable();
      final beyond = (await repository.listMyDonations(
        limit: 1,
        offset: 5,
      )).toNullable();

      expect(firstPage?.items, hasLength(1));
      expect(firstPage?.hasMore, isTrue);
      expect(secondPage?.items, hasLength(1));
      expect(secondPage?.hasMore, isFalse);
      expect(beyond?.items, isEmpty);
      expect(beyond?.hasMore, isFalse);
    });
  });
}
