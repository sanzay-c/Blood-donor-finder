import 'dart:async';

import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/home/domain/entities/my_open_request.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/get_my_open_requests.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/domain/entities/needed_by_preset.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_draft_validation.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/create_blood_request.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/get_recent_hospitals.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/save_recent_hospital.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/validate_request_draft.dart';
import 'package:blood_donor_finder/features/request/domain/validators/request_validators.dart';
import 'package:blood_donor_finder/features/request/presentation/bloc/create_request_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockValidateRequestDraft extends Mock implements ValidateRequestDraft {}

class MockCreateBloodRequest extends Mock implements CreateBloodRequest {}

class MockGetRecentHospitals extends Mock implements GetRecentHospitals {}

class MockSaveRecentHospital extends Mock implements SaveRecentHospital {}

class MockGetMyOpenRequests extends Mock implements GetMyOpenRequests {}

void main() {
  late MockValidateRequestDraft validateRequest;
  late MockCreateBloodRequest createRequest;
  late MockGetRecentHospitals getRecentHospitals;
  late MockSaveRecentHospital saveRecentHospital;
  late MockGetMyOpenRequests getMyOpenRequests;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      ValidateRequestDraftParams(
        draft: const NewRequestDraft(),
        now: DateTime(2026),
      ),
    );
    registerFallbackValue(const CreateBloodRequestParams(NewRequestDraft()));
    registerFallbackValue(const SaveRecentHospitalParams(''));
  });

  setUp(() {
    validateRequest = MockValidateRequestDraft();
    createRequest = MockCreateBloodRequest();
    getRecentHospitals = MockGetRecentHospitals();
    saveRecentHospital = MockSaveRecentHospital();
    getMyOpenRequests = MockGetMyOpenRequests();

    when(() => validateRequest(any())).thenAnswer((invocation) async {
      final params =
          invocation.positionalArguments.first as ValidateRequestDraftParams;
      return Right<Failure, RequestDraftValidation>(
        RequestValidators.validate(params.draft, now: params.now),
      );
    });
    when(
      () => getRecentHospitals(any()),
    ).thenAnswer((_) async => const Right<Failure, List<String>>([]));
    when(
      () => saveRecentHospital(any()),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => getMyOpenRequests(any()),
    ).thenAnswer((_) async => const Right<Failure, List<MyOpenRequest>>([]));
    when(
      () => createRequest(any()),
    ).thenAnswer((_) async => const Right<Failure, String>('req-1'));
  });

  CreateRequestCubit buildCubit() => CreateRequestCubit(
    validateRequest,
    createRequest,
    getRecentHospitals,
    saveRecentHospital,
    getMyOpenRequests,
  );

  void fillValid(CreateRequestCubit cubit) {
    cubit
      ..setBloodGroup(BloodGroup.aPositive)
      ..setUnits(2)
      ..setHospitalName('Bir Hospital')
      ..setLocation(latitude: 27.7172, longitude: 85.324)
      ..setCustomNeededBy(DateTime.now().add(const Duration(hours: 3)))
      ..setUrgency(RequestUrgency.urgent)
      ..setNote('Ward 3');
  }

  MyOpenRequest openRequest() => MyOpenRequest(
    id: 'open-1',
    patientBloodGroup: BloodGroup.oPositive,
    units: 1,
    hospitalName: 'Patan Hospital',
    neededBy: DateTime.now().add(const Duration(hours: 4)),
  );

  test('starts on the form with an empty clean draft', () {
    final cubit = buildCubit();
    addTearDown(cubit.close);

    expect(cubit.state.step, CreateRequestStep.form);
    expect(cubit.state.status, CreateRequestStatus.idle);
    expect(cubit.state.draft, const NewRequestDraft());
    expect(cubit.state.recentHospitals, isEmpty);
    expect(cubit.state.showErrors, isFalse);
    expect(cubit.state.showDuplicateWarning, isFalse);
    expect(cubit.state.errorFor(RequestField.hospitalName), isNull);
    expect(cubit.state.isOffline, isFalse);
    expect(cubit.state.isSuccess, isFalse);
  });

  test('prefills a similar draft without time or location', () {
    final cubit = buildCubit()
      ..prefill(
        const NewRequestDraft(
          patientBloodGroup: BloodGroup.abNegative,
          units: 3,
          hospitalName: 'Patan Hospital',
          urgency: RequestUrgency.critical,
        ),
      );
    addTearDown(cubit.close);

    expect(cubit.state.draft.patientBloodGroup, BloodGroup.abNegative);
    expect(cubit.state.draft.units, 3);
    expect(cubit.state.draft.hospitalName, 'Patan Hospital');
    expect(cubit.state.draft.urgency, RequestUrgency.critical);
    expect(cubit.state.draft.neededBy, isNull);
    expect(cubit.state.draft.hasLocation, isFalse);
    expect(cubit.state.draft.note, isEmpty);
    expect(cubit.state.step, CreateRequestStep.form);
    expect(cubit.state.selectedPreset, isNull);
    expect(cubit.state.showErrors, isFalse);
    expect(cubit.state.validation.errors, isEmpty);
  });

  group('loadRecentHospitals', () {
    test('stores recent hospitals returned by the use case', () async {
      when(() => getRecentHospitals(any())).thenAnswer(
        (_) async => const Right<Failure, List<String>>([
          'Bir Hospital',
          'Patan Hospital',
        ]),
      );
      final cubit = buildCubit();
      addTearDown(cubit.close);

      await cubit.loadRecentHospitals();

      expect(cubit.state.recentHospitals, ['Bir Hospital', 'Patan Hospital']);
    });

    test('ignores failures and keeps the current list', () async {
      when(() => getRecentHospitals(any())).thenAnswer(
        (_) async => const Left<Failure, List<String>>(NetworkFailure()),
      );
      final cubit = buildCubit();
      addTearDown(cubit.close);

      await cubit.loadRecentHospitals();

      expect(cubit.state.recentHospitals, isEmpty);
    });
  });

  group('form updates', () {
    test('updates every field and marks the draft dirty', () {
      final cubit = buildCubit();
      addTearDown(cubit.close);

      cubit
        ..setBloodGroup(BloodGroup.abNegative)
        ..setHospitalName('Patan Hospital')
        ..setLocation(latitude: 27.67, longitude: 85.32)
        ..setUrgency(RequestUrgency.critical)
        ..setNote('Near emergency');
      final custom = DateTime.now().add(const Duration(hours: 2));
      cubit
        ..setCustomNeededBy(custom)
        ..selectNeededByPreset(NeededByPreset.within3Hours);

      expect(cubit.state.draft.patientBloodGroup, BloodGroup.abNegative);
      expect(cubit.state.draft.hospitalName, 'Patan Hospital');
      expect(cubit.state.draft.latitude, 27.67);
      expect(cubit.state.draft.longitude, 85.32);
      expect(cubit.state.draft.urgency, RequestUrgency.critical);
      expect(cubit.state.draft.note, 'Near emergency');
      expect(cubit.state.draft.isDirty, isTrue);
      expect(cubit.state.selectedPreset, NeededByPreset.within3Hours);
      final resolved = cubit.state.draft.neededBy;
      expect(resolved, isNotNull);
      final delta = resolved!.difference(DateTime.now());
      expect(delta.inMinutes, inInclusiveRange(179, 180));
    });

    test('tracks a custom needed-by time', () {
      final cubit = buildCubit();
      addTearDown(cubit.close);
      final custom = DateTime(2026, 12, 23, 11, 30);

      cubit.setCustomNeededBy(custom);

      expect(cubit.state.draft.neededBy, custom);
      expect(cubit.state.selectedPreset, NeededByPreset.custom);
    });

    test('clamps units between 1 and 10', () {
      final cubit = buildCubit();
      addTearDown(cubit.close);

      cubit.setUnits(0);
      expect(cubit.state.draft.units, 1);

      cubit.setUnits(99);
      expect(cubit.state.draft.units, 10);

      cubit.setUnits(4);
      expect(cubit.state.draft.units, 4);
    });

    test('clears only the edited field error after a failed review', () async {
      final cubit = buildCubit();
      addTearDown(cubit.close);
      await cubit.review();
      expect(cubit.state.showErrors, isTrue);
      expect(
        cubit.state.errorFor(RequestField.patientBloodGroup),
        BackendErrorCode.bloodGroupRequired,
      );

      cubit.setBloodGroup(BloodGroup.oPositive);

      expect(cubit.state.errorFor(RequestField.patientBloodGroup), isNull);
      expect(
        cubit.state.errorFor(RequestField.hospitalName),
        BackendErrorCode.hospitalRequired,
      );
    });
  });

  group('review', () {
    test(
      'stays on the form and shows errors when the draft is invalid',
      () async {
        final cubit = buildCubit();
        addTearDown(cubit.close);

        await cubit.review();

        expect(cubit.state.step, CreateRequestStep.form);
        expect(cubit.state.showErrors, isTrue);
        expect(
          cubit.state.errorFor(RequestField.patientBloodGroup),
          BackendErrorCode.bloodGroupRequired,
        );
        expect(
          cubit.state.errorFor(RequestField.hospitalName),
          BackendErrorCode.hospitalRequired,
        );
        expect(
          cubit.state.errorFor(RequestField.location),
          BackendErrorCode.hospitalLocationRequired,
        );
        expect(
          cubit.state.errorFor(RequestField.neededBy),
          BackendErrorCode.neededByRequired,
        );
        verifyNever(() => createRequest(any()));
      },
    );

    test('moves to review for a valid draft', () async {
      final cubit = buildCubit();
      addTearDown(cubit.close);
      fillValid(cubit);

      await cubit.review();

      expect(cubit.state.step, CreateRequestStep.review);
      expect(cubit.state.showErrors, isFalse);
      expect(cubit.state.validation.isValid, isTrue);
      expect(cubit.state.status, CreateRequestStatus.idle);
      verify(() => validateRequest(any())).called(1);
    });

    test('treats a validator failure as invalid', () async {
      when(() => validateRequest(any())).thenAnswer(
        (_) async =>
            const Left<Failure, RequestDraftValidation>(UnknownFailure()),
      );
      final cubit = buildCubit();
      addTearDown(cubit.close);

      await cubit.review();

      expect(cubit.state.step, CreateRequestStep.form);
      expect(cubit.state.showErrors, isTrue);
      expect(cubit.state.errorFor(RequestField.hospitalName), isNotNull);
    });

    test('edit returns to the form and clears failure state', () async {
      final cubit = buildCubit();
      addTearDown(cubit.close);
      fillValid(cubit);
      await cubit.review();
      when(() => createRequest(any())).thenAnswer(
        (_) async => const Left<Failure, String>(
          ServerFailure(code: BackendErrorCode.rateLimited),
        ),
      );
      await cubit.submit();
      expect(cubit.state.status, CreateRequestStatus.failure);

      cubit.edit();

      expect(cubit.state.step, CreateRequestStep.form);
      expect(cubit.state.status, CreateRequestStatus.idle);
      expect(cubit.state.failureCode, isNull);
      expect(cubit.state.draft.hospitalName, 'Bir Hospital');
    });
  });

  group('submit', () {
    test('creates the request and saves the recent hospital', () async {
      final cubit = buildCubit();
      addTearDown(cubit.close);
      fillValid(cubit);
      await cubit.review();

      await cubit.submit();
      await pumpEventQueue();

      expect(cubit.state.step, CreateRequestStep.success);
      expect(cubit.state.status, CreateRequestStatus.success);
      expect(cubit.state.createdRequestId, 'req-1');
      expect(cubit.state.failureCode, isNull);
      expect(cubit.state.isSuccess, isTrue);
      final createParams =
          verify(() => createRequest(captureAny())).captured.single
              as CreateBloodRequestParams;
      expect(createParams.draft.hospitalName, 'Bir Hospital');
      final saveParams =
          verify(() => saveRecentHospital(captureAny())).captured.single
              as SaveRecentHospitalParams;
      expect(saveParams.name, 'Bir Hospital');
    });

    test('ignores recent hospital persistence failures', () async {
      when(
        () => saveRecentHospital(any()),
      ).thenAnswer((_) async => const Left<Failure, Unit>(UnknownFailure()));
      final cubit = buildCubit();
      addTearDown(cubit.close);
      fillValid(cubit);
      await cubit.review();

      await cubit.submit();
      await pumpEventQueue();

      expect(cubit.state.isSuccess, isTrue);
      expect(cubit.state.createdRequestId, 'req-1');
    });

    test('validates again before creating and returns to the form', () async {
      final cubit = buildCubit();
      addTearDown(cubit.close);

      await cubit.submit();

      expect(cubit.state.step, CreateRequestStep.form);
      expect(cubit.state.showErrors, isTrue);
      expect(cubit.state.status, CreateRequestStatus.idle);
      verifyNever(() => getMyOpenRequests(any()));
      verifyNever(() => createRequest(any()));
    });

    test(
      'asks before submitting when an open request already exists',
      () async {
        when(() => getMyOpenRequests(any())).thenAnswer(
          (_) async => Right<Failure, List<MyOpenRequest>>([openRequest()]),
        );
        final cubit = buildCubit();
        addTearDown(cubit.close);
        fillValid(cubit);
        await cubit.review();

        await cubit.submit();

        expect(cubit.state.showDuplicateWarning, isTrue);
        expect(cubit.state.step, CreateRequestStep.review);
        expect(cubit.state.status, CreateRequestStatus.idle);
        verifyNever(() => createRequest(any()));

        cubit.cancelDuplicate();
        expect(cubit.state.showDuplicateWarning, isFalse);
        verifyNever(() => createRequest(any()));

        cubit.confirmDuplicate();
        await pumpEventQueue();

        expect(cubit.state.showDuplicateWarning, isFalse);
        expect(cubit.state.isSuccess, isTrue);
        expect(cubit.state.createdRequestId, 'req-1');
        verify(() => getMyOpenRequests(any())).called(1);
        verify(() => createRequest(any())).called(1);
      },
    );

    test('skips the duplicate check when explicitly requested', () async {
      when(() => getMyOpenRequests(any())).thenAnswer(
        (_) async => Right<Failure, List<MyOpenRequest>>([openRequest()]),
      );
      final cubit = buildCubit();
      addTearDown(cubit.close);
      fillValid(cubit);
      await cubit.review();

      await cubit.submit(skipDuplicateCheck: true);

      expect(cubit.state.isSuccess, isTrue);
      verifyNever(() => getMyOpenRequests(any()));
      verify(() => createRequest(any())).called(1);
    });

    test('proceeds when the duplicate check fails', () async {
      when(() => getMyOpenRequests(any())).thenAnswer(
        (_) async => const Left<Failure, List<MyOpenRequest>>(NetworkFailure()),
      );
      final cubit = buildCubit();
      addTearDown(cubit.close);
      fillValid(cubit);
      await cubit.review();

      await cubit.submit();

      expect(cubit.state.showDuplicateWarning, isFalse);
      expect(cubit.state.isSuccess, isTrue);
      verify(() => createRequest(any())).called(1);
    });

    test(
      'maps a server failure to review state and retries without duplicate check',
      () async {
        when(() => createRequest(any())).thenAnswer(
          (_) async => const Left<Failure, String>(
            ServerFailure(
              code: BackendErrorCode.rateLimited,
              message: 'slow down',
            ),
          ),
        );
        final cubit = buildCubit();
        addTearDown(cubit.close);
        fillValid(cubit);
        await cubit.review();

        await cubit.submit();

        expect(cubit.state.step, CreateRequestStep.review);
        expect(cubit.state.status, CreateRequestStatus.failure);
        expect(cubit.state.failureCode, BackendErrorCode.rateLimited);
        expect(cubit.state.isOffline, isFalse);

        cubit.setNote('Updated note');
        expect(cubit.state.status, CreateRequestStatus.idle);
        expect(cubit.state.failureCode, isNull);

        when(
          () => createRequest(any()),
        ).thenAnswer((_) async => const Right<Failure, String>('req-2'));
        cubit.retry();
        await pumpEventQueue();

        expect(cubit.state.isSuccess, isTrue);
        expect(cubit.state.createdRequestId, 'req-2');
        verify(() => createRequest(any())).called(2);
        verify(() => getMyOpenRequests(any())).called(1);
      },
    );

    test('exposes the offline flag for a network failure', () async {
      when(
        () => createRequest(any()),
      ).thenAnswer((_) async => const Left<Failure, String>(NetworkFailure()));
      final cubit = buildCubit();
      addTearDown(cubit.close);
      fillValid(cubit);
      await cubit.review();

      await cubit.submit();

      expect(cubit.state.status, CreateRequestStatus.failure);
      expect(cubit.state.failureCode, BackendErrorCode.networkError);
      expect(cubit.state.isOffline, isTrue);
    });

    test(
      'clearFailure is a no-op without a failure and resets one when present',
      () async {
        final cubit = buildCubit();
        addTearDown(cubit.close);
        final states = <CreateRequestState>[];
        final subscription = cubit.stream.listen(states.add);
        addTearDown(subscription.cancel);

        cubit.clearFailure();
        await pumpEventQueue();
        expect(states, isEmpty);

        fillValid(cubit);
        states.clear();
        await cubit.review();
        when(() => createRequest(any())).thenAnswer(
          (_) async => const Left<Failure, String>(
            ServerFailure(code: BackendErrorCode.rateLimited),
          ),
        );
        await cubit.submit();
        expect(cubit.state.failureCode, BackendErrorCode.rateLimited);

        cubit.clearFailure();

        expect(cubit.state.status, CreateRequestStatus.idle);
        expect(cubit.state.failureCode, isNull);
        expect(cubit.state.step, CreateRequestStep.review);
      },
    );

    test('ignores duplicate submissions while one is in flight', () async {
      final completer = Completer<Either<Failure, String>>();
      when(() => createRequest(any())).thenAnswer((_) => completer.future);
      final cubit = buildCubit();
      addTearDown(cubit.close);
      fillValid(cubit);
      await cubit.review();

      final first = cubit.submit();
      await pumpEventQueue();
      expect(cubit.state.isSubmitting, isTrue);
      expect(cubit.state.status, CreateRequestStatus.submitting);

      await cubit.submit();
      cubit.retry();
      await pumpEventQueue();

      verify(() => createRequest(any())).called(1);
      expect(cubit.state.isSubmitting, isTrue);

      completer.complete(const Right<Failure, String>('req-1'));
      await first;

      expect(cubit.state.isSuccess, isTrue);
      await cubit.submit();
      expect(cubit.state.createdRequestId, 'req-1');
      verify(() => validateRequest(any())).called(2);
    });
  });
}
