import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/history/domain/constants/history_constants.dart';
import 'package:blood_donor_finder/features/history/domain/entities/donation_page_result.dart';
import 'package:blood_donor_finder/features/history/domain/entities/donation_record.dart';
import 'package:blood_donor_finder/features/history/domain/entities/donation_summary.dart';
import 'package:blood_donor_finder/features/history/domain/repositories/history_repository.dart';
import 'package:blood_donor_finder/features/history/domain/usecases/get_donation_summary.dart';
import 'package:blood_donor_finder/features/history/domain/usecases/list_my_donations.dart';
import 'package:blood_donor_finder/features/history/domain/usecases/mark_donated.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockHistoryRepository extends Mock implements HistoryRepository {}

void main() {
  late MockHistoryRepository repository;

  setUp(() {
    repository = MockHistoryRepository();
  });

  test('history constants stay within backend limits', () {
    expect(historyMaxLimit, 50);
    expect(historyPageSize, 20);
    expect(historyMaxOffset, 10000);
    expect(historyLoadMoreThreshold, 240);
    expect(historyRootPreviewCount, 3);
  });

  test('GetDonationSummary returns the repository result', () async {
    const summary = DonationSummary(totalDonations: 4);
    when(
      () => repository.getDonationSummary(),
    ).thenAnswer((_) async => const Right(summary));

    expect(
      await GetDonationSummary(repository)(const NoParams()),
      const Right<Failure, DonationSummary>(summary),
    );
  });

  group('ListMyDonations', () {
    test('forwards valid pagination parameters', () async {
      final record = DonationRecord(
        id: 'd1',
        donatedOn: DateTime(2026, 12, 20),
        requestId: 'r1',
        hospitalName: 'Bir Hospital',
        patientBloodGroup: BloodGroup.aPositive,
      );
      final page = DonationPageResult(items: [record], hasMore: true);
      when(
        () => repository.listMyDonations(limit: 20, offset: 40),
      ).thenAnswer((_) async => Right(page));

      expect(
        await ListMyDonations(repository)(
          const ListMyDonationsParams(offset: 40),
        ),
        Right<Failure, DonationPageResult>(page),
      );
    });

    test(
      'rejects out-of-range limit and offset without calling repo',
      () async {
        final usecase = ListMyDonations(repository);

        for (final params in const [
          ListMyDonationsParams(limit: 0),
          ListMyDonationsParams(limit: 51),
          ListMyDonationsParams(offset: -1),
          ListMyDonationsParams(offset: 10001),
        ]) {
          final result = await usecase(params);
          expect(result.isLeft(), isTrue);
          result.fold(
            (failure) => expect(failure, isA<ValidationFailure>()),
            (_) => fail('Expected validation failure'),
          );
        }
        verifyNever(
          () => repository.listMyDonations(
            limit: any(named: 'limit'),
            offset: any(named: 'offset'),
          ),
        );
      },
    );
  });

  group('MarkDonated', () {
    test('trims the match id and forwards the call', () async {
      when(
        () => repository.markDonated('match-1'),
      ).thenAnswer((_) async => const Right(unit));

      expect(
        await MarkDonated(repository)('  match-1  '),
        const Right<Failure, Unit>(unit),
      );
      verify(() => repository.markDonated('match-1')).called(1);
    });

    test('rejects a blank match id with match_not_found', () async {
      expect(
        await MarkDonated(repository)('   '),
        const Left<Failure, Unit>(
          ServerFailure(
            code: BackendErrorCode.matchNotFound,
            message: 'Match not found',
          ),
        ),
      );
      verifyNever(() => repository.markDonated(any()));
    });
  });
}
