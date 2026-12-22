import 'dart:async';

import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/incoming/domain/constants/incoming_constants.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/contact_info.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_filter.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_page_result.dart';
import 'package:blood_donor_finder/features/incoming/domain/repositories/phone_action_launcher.dart';
import 'package:blood_donor_finder/features/incoming/domain/usecases/get_contact.dart';
import 'package:blood_donor_finder/features/incoming/domain/usecases/get_incoming_request.dart';
import 'package:blood_donor_finder/features/incoming/domain/usecases/list_incoming_requests.dart';
import 'package:blood_donor_finder/features/incoming/domain/usecases/respond_to_request.dart';
import 'package:blood_donor_finder/features/incoming/domain/usecases/withdraw_acceptance.dart';
import 'package:blood_donor_finder/features/incoming/presentation/bloc/contact_cubit.dart';
import 'package:blood_donor_finder/features/incoming/presentation/bloc/incoming_detail_cubit.dart';
import 'package:blood_donor_finder/features/incoming/presentation/bloc/incoming_list_cubit.dart';
import 'package:blood_donor_finder/features/request/domain/entities/match_summary.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/open_directions.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../incoming_test_helpers.dart';

class MockListIncomingRequests extends Mock implements ListIncomingRequests {}

class MockGetIncomingRequest extends Mock implements GetIncomingRequest {}

class MockRespondToRequest extends Mock implements RespondToRequest {}

class MockWithdrawAcceptance extends Mock implements WithdrawAcceptance {}

class MockOpenDirections extends Mock implements OpenDirections {}

class MockGetContact extends Mock implements GetContact {}

class MockPhoneActionLauncher extends Mock implements PhoneActionLauncher {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      const ListIncomingRequestsParams(filter: IncomingFilter.pending),
    );
    registerFallbackValue(
      const RespondToRequestParams(matchId: '', accept: false),
    );
    registerFallbackValue(
      const OpenDirectionsParams(latitude: 0, longitude: 0, label: ''),
    );
  });

  group('IncomingListCubit', () {
    late MockListIncomingRequests list;

    setUp(() {
      list = MockListIncomingRequests();
    });

    test(
      'filters and paginates incoming requests with page size and offset',
      () async {
        when(() => list(any())).thenAnswer((invocation) async {
          final params =
              invocation.positionalArguments.single
                  as ListIncomingRequestsParams;
          if (params.limit == IncomingConstants.maxLimit) {
            return const Right(IncomingPageResult(items: [], hasMore: false));
          }
          if (params.filter == IncomingFilter.accepted) {
            return Right(
              IncomingPageResult(
                items: [incomingRequest(matchStatus: MatchStatus.accepted)],
                hasMore: false,
              ),
            );
          }
          if (params.offset == 0) {
            return Right(
              IncomingPageResult(
                items: List.generate(20, (_) => incomingRequest()),
                hasMore: true,
              ),
            );
          }
          return Right(
            IncomingPageResult(
              items: [incomingRequest(), incomingRequest()],
              hasMore: false,
            ),
          );
        });
        final cubit = IncomingListCubit(list);
        addTearDown(cubit.close);

        await cubit.load();
        expect(cubit.state.status, IncomingListStatus.ready);
        expect(cubit.state.filter, IncomingFilter.pending);
        expect(cubit.state.items, hasLength(20));
        expect(cubit.state.hasMore, isTrue);

        await cubit.loadMore();
        expect(cubit.state.items, hasLength(22));
        verify(
          () => list(
            const ListIncomingRequestsParams(
              filter: IncomingFilter.pending,
              limit: 20,
              offset: 20,
            ),
          ),
        ).called(1);

        await cubit.setFilter(IncomingFilter.accepted);
        expect(cubit.state.filter, IncomingFilter.accepted);
        expect(cubit.state.items, hasLength(1));
        expect(cubit.state.items.single.matchStatus, MatchStatus.accepted);
      },
    );

    test('counts pending requests across max-sized pages', () async {
      when(() => list(any())).thenAnswer((invocation) async {
        final params =
            invocation.positionalArguments.single as ListIncomingRequestsParams;
        if (params.limit == IncomingConstants.maxLimit && params.offset == 0) {
          return Right(
            IncomingPageResult(
              items: List.generate(50, (_) => incomingRequest()),
              hasMore: true,
            ),
          );
        }
        if (params.limit == IncomingConstants.maxLimit) {
          return Right(
            IncomingPageResult(
              items: [incomingRequest(), incomingRequest()],
              hasMore: false,
            ),
          );
        }
        return const Right(IncomingPageResult(items: [], hasMore: false));
      });
      final cubit = IncomingListCubit(list);
      addTearDown(cubit.close);

      await cubit.refreshPendingCount();

      expect(cubit.state.pendingCount, 52);
      expect(cubit.state.pendingCountFailureCode, isNull);
    });
  });

  group('IncomingDetailCubit', () {
    late MockGetIncomingRequest getRequest;
    late MockRespondToRequest respond;
    late MockWithdrawAcceptance withdraw;
    late MockOpenDirections directions;

    setUp(() {
      getRequest = MockGetIncomingRequest();
      respond = MockRespondToRequest();
      withdraw = MockWithdrawAcceptance();
      directions = MockOpenDirections();
    });

    test('accepts and refreshes the match to its real state', () async {
      var fetchCount = 0;
      when(() => getRequest('match-1')).thenAnswer((_) async {
        fetchCount++;
        return Right(
          incomingRequest(
            matchStatus: fetchCount == 1
                ? MatchStatus.notified
                : MatchStatus.accepted,
          ),
        );
      });
      when(() => respond(any())).thenAnswer((_) async => const Right(unit));
      final cubit = _detailCubit(getRequest, respond, withdraw, directions);
      addTearDown(cubit.close);

      await cubit.load('match-1');
      expect(await cubit.respond(accept: true), isTrue);
      expect(cubit.state.request?.matchStatus, MatchStatus.accepted);
      expect(cubit.state.acceptedSuccessfully, isTrue);
      expect(cubit.state.isSubmitting, isFalse);
      verify(() => respond(any())).called(1);
      verify(() => getRequest('match-1')).called(2);
    });

    test(
      'decline moves the match to declined without polling it again',
      () async {
        when(
          () => getRequest('match-1'),
        ).thenAnswer((_) async => Right(incomingRequest()));
        when(() => respond(any())).thenAnswer((_) async => const Right(unit));
        final cubit = _detailCubit(getRequest, respond, withdraw, directions);
        addTearDown(cubit.close);

        await cubit.load('match-1');
        expect(await cubit.respond(accept: false), isTrue);
        expect(cubit.state.request?.matchStatus, MatchStatus.declined);
        expect(cubit.state.canRespond, isFalse);
        verify(() => getRequest('match-1')).called(1);
      },
    );

    for (final code in [
      BackendErrorCode.requestFull,
      BackendErrorCode.requestClosed,
      BackendErrorCode.alreadyResponded,
    ]) {
      test('maps $code and refreshes the request state', () async {
        var fetchCount = 0;
        when(() => getRequest('match-1')).thenAnswer((_) async {
          fetchCount++;
          return Right(
            incomingRequest(
              matchStatus:
                  code == BackendErrorCode.alreadyResponded && fetchCount > 1
                  ? MatchStatus.accepted
                  : MatchStatus.notified,
              requestStatus:
                  code == BackendErrorCode.requestClosed && fetchCount > 1
                  ? RequestStatus.cancelled
                  : RequestStatus.open,
            ),
          );
        });
        when(() => respond(any())).thenAnswer(
          (_) async => Left(ServerFailure(code: code, message: code)),
        );
        final cubit = _detailCubit(getRequest, respond, withdraw, directions);
        addTearDown(cubit.close);

        await cubit.load('match-1');
        expect(await cubit.respond(accept: true), isFalse);
        expect(cubit.state.actionFailureCode, code);
        verify(() => getRequest('match-1')).called(2);
        if (code == BackendErrorCode.requestClosed ||
            code == BackendErrorCode.alreadyResponded) {
          expect(cubit.state.canRespond, isFalse);
        }
      });
    }

    test('withdraws acceptance and clears the accepted action state', () async {
      when(() => getRequest('match-1')).thenAnswer(
        (_) async => Right(incomingRequest(matchStatus: MatchStatus.accepted)),
      );
      when(
        () => withdraw('match-1'),
      ).thenAnswer((_) async => const Right(unit));
      final cubit = _detailCubit(getRequest, respond, withdraw, directions);
      addTearDown(cubit.close);

      await cubit.load('match-1');
      expect(await cubit.withdraw(), isTrue);
      expect(cubit.state.request?.matchStatus, MatchStatus.declined);
      expect(cubit.state.withdrawnSuccessfully, isTrue);
      expect(cubit.state.canWithdraw, isFalse);
    });

    test('polling pauses in background and stops after request closes', () {
      fakeAsync((async) {
        var fetchCount = 0;
        when(() => getRequest('match-1')).thenAnswer((_) async {
          fetchCount++;
          return Right(
            incomingRequest(
              requestStatus: fetchCount > 1
                  ? RequestStatus.cancelled
                  : RequestStatus.open,
            ),
          );
        });
        final cubit = _detailCubit(getRequest, respond, withdraw, directions);
        unawaited(cubit.load('match-1'));
        async.flushMicrotasks();
        expect(fetchCount, 1);

        unawaited(cubit.setVisible(false));
        async.flushMicrotasks();
        async.elapse(IncomingConstants.pollInterval * 2);
        async.flushMicrotasks();
        expect(fetchCount, 1);

        unawaited(cubit.setVisible(true));
        async.flushMicrotasks();
        expect(fetchCount, 2);
        expect(cubit.state.request?.requestStatus, RequestStatus.cancelled);

        async.elapse(IncomingConstants.pollInterval * 2);
        async.flushMicrotasks();
        expect(fetchCount, 2);

        unawaited(cubit.close());
        async.flushMicrotasks();
      });
    });

    test('polling stops when the cubit is disposed', () {
      fakeAsync((async) {
        var fetchCount = 0;
        when(() => getRequest('match-1')).thenAnswer((_) async {
          fetchCount++;
          return Right(incomingRequest());
        });
        final cubit = _detailCubit(getRequest, respond, withdraw, directions);
        unawaited(cubit.load('match-1'));
        async.flushMicrotasks();
        expect(fetchCount, 1);

        unawaited(cubit.close());
        async.flushMicrotasks();
        async.elapse(IncomingConstants.pollInterval * 2);
        async.flushMicrotasks();
        expect(fetchCount, 1);
      });
    });
  });

  group('ContactCubit', () {
    late MockGetContact getContact;
    late MockPhoneActionLauncher phoneActions;

    setUp(() {
      getContact = MockGetContact();
      phoneActions = MockPhoneActionLauncher();
    });

    test('keeps revealed contact in memory and clears it on close', () async {
      const contact = ContactInfo(
        fullName: 'Asha Rai',
        phone: '+9779812345678',
      );
      when(
        () => getContact('match-1'),
      ).thenAnswer((_) async => const Right(contact));
      final cubit = ContactCubit(getContact, phoneActions);

      await cubit.load('match-1');
      expect(cubit.state.contact, contact);
      await cubit.close();
      expect(cubit.state.contact, isNull);
      expect(cubit.state.status, ContactStatus.idle);
    });

    test('maps not_allowed to unavailable contact state', () async {
      when(() => getContact('match-1')).thenAnswer(
        (_) async => const Left(
          ServerFailure(
            code: BackendErrorCode.notAllowed,
            message: 'not_allowed',
          ),
        ),
      );
      final cubit = ContactCubit(getContact, phoneActions);
      addTearDown(cubit.close);

      await cubit.load('match-1');

      expect(cubit.state.status, ContactStatus.unavailable);
      expect(cubit.state.contact, isNull);
    });
  });
}

IncomingDetailCubit _detailCubit(
  MockGetIncomingRequest getRequest,
  MockRespondToRequest respond,
  MockWithdrawAcceptance withdraw,
  MockOpenDirections directions,
) {
  return IncomingDetailCubit(getRequest, respond, withdraw, directions);
}
