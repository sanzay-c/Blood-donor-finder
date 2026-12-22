import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/contact_info.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_filter.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_page_result.dart';
import 'package:blood_donor_finder/features/incoming/domain/repositories/incoming_repository.dart';
import 'package:blood_donor_finder/features/incoming/domain/usecases/get_contact.dart';
import 'package:blood_donor_finder/features/incoming/domain/usecases/get_incoming_request.dart';
import 'package:blood_donor_finder/features/incoming/domain/usecases/list_incoming_requests.dart';
import 'package:blood_donor_finder/features/incoming/domain/usecases/respond_to_request.dart';
import 'package:blood_donor_finder/features/incoming/domain/usecases/withdraw_acceptance.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../incoming_test_helpers.dart';

class MockIncomingRepository extends Mock implements IncomingRepository {}

void main() {
  late MockIncomingRepository repository;

  setUp(() {
    repository = MockIncomingRepository();
  });

  group('ListIncomingRequests', () {
    test('validates pagination and forwards filter, limit, offset', () async {
      const page = IncomingPageResult(items: [], hasMore: false);
      when(
        () => repository.listIncomingRequests(
          filter: IncomingFilter.accepted,
          limit: 20,
          offset: 40,
        ),
      ).thenAnswer((_) async => const Right(page));
      final useCase = ListIncomingRequests(repository);

      expect(
        await useCase(
          const ListIncomingRequestsParams(
            filter: IncomingFilter.accepted,
            limit: 20,
            offset: 40,
          ),
        ),
        const Right<Failure, IncomingPageResult>(page),
      );
      expect(
        (await useCase(
          const ListIncomingRequestsParams(
            filter: IncomingFilter.pending,
            limit: 51,
          ),
        )).isLeft(),
        isTrue,
      );
      verifyNever(
        () => repository.listIncomingRequests(
          filter: IncomingFilter.pending,
          limit: 51,
          offset: 0,
        ),
      );
    });
  });

  test('GetIncomingRequest trims the id and returns the request', () async {
    final request = incomingRequest();
    when(
      () => repository.getIncomingRequest('match-1'),
    ).thenAnswer((_) async => Right(request));

    expect(await GetIncomingRequest(repository)(' match-1 '), Right(request));
  });

  test('RespondToRequest forwards acceptance and decline choices', () async {
    when(
      () => repository.respondToRequest(matchId: 'match-1', accept: true),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => repository.respondToRequest(matchId: 'match-1', accept: false),
    ).thenAnswer((_) async => const Right(unit));
    final useCase = RespondToRequest(repository);

    expect(
      await useCase(
        const RespondToRequestParams(matchId: 'match-1', accept: true),
      ),
      const Right<Failure, Unit>(unit),
    );
    expect(
      await useCase(
        const RespondToRequestParams(matchId: 'match-1', accept: false),
      ),
      const Right<Failure, Unit>(unit),
    );
  });

  test('WithdrawAcceptance forwards the match id', () async {
    when(
      () => repository.withdrawAcceptance('match-1'),
    ).thenAnswer((_) async => const Right(unit));

    expect(
      await WithdrawAcceptance(repository)('match-1'),
      const Right<Failure, Unit>(unit),
    );
  });

  test('GetContact returns revealed contact only from repository', () async {
    const contact = ContactInfo(fullName: 'Asha Rai', phone: '+9779812345678');
    when(
      () => repository.getContact('match-1'),
    ).thenAnswer((_) async => const Right(contact));

    expect(await GetContact(repository)('match-1'), const Right(contact));
    expect(contact.toString(), 'ContactInfo(redacted)');
  });
}
