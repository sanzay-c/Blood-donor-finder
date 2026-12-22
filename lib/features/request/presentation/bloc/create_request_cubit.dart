import 'dart:async';

import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/get_my_open_requests.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/domain/constants/request_constants.dart';
import 'package:blood_donor_finder/features/request/domain/entities/needed_by_preset.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_draft_validation.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/create_blood_request.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/get_recent_hospitals.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/save_recent_hospital.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/validate_request_draft.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

const Object _unset = Object();

enum CreateRequestStep { form, review, success }

enum CreateRequestStatus { idle, submitting, success, failure }

class CreateRequestState extends Equatable {
  const CreateRequestState({
    this.step = CreateRequestStep.form,
    this.draft = const NewRequestDraft(),
    this.validation = const RequestDraftValidation(),
    this.recentHospitals = const [],
    this.status = CreateRequestStatus.idle,
    this.selectedPreset,
    this.showErrors = false,
    this.showDuplicateWarning = false,
    this.failureCode,
    this.createdRequestId,
  });

  final CreateRequestStep step;
  final NewRequestDraft draft;
  final RequestDraftValidation validation;
  final List<String> recentHospitals;
  final CreateRequestStatus status;
  final NeededByPreset? selectedPreset;
  final bool showErrors;
  final bool showDuplicateWarning;
  final String? failureCode;
  final String? createdRequestId;

  bool get isSubmitting => status == CreateRequestStatus.submitting;
  bool get isOffline => failureCode == BackendErrorCode.networkError;
  bool get isSuccess => status == CreateRequestStatus.success;

  String? errorFor(RequestField field) {
    if (!showErrors) {
      return null;
    }
    return validation.errorFor(field);
  }

  CreateRequestState copyWith({
    CreateRequestStep? step,
    NewRequestDraft? draft,
    RequestDraftValidation? validation,
    List<String>? recentHospitals,
    CreateRequestStatus? status,
    Object? selectedPreset = _unset,
    bool? showErrors,
    bool? showDuplicateWarning,
    Object? failureCode = _unset,
    Object? createdRequestId = _unset,
  }) {
    return CreateRequestState(
      step: step ?? this.step,
      draft: draft ?? this.draft,
      validation: validation ?? this.validation,
      recentHospitals: recentHospitals ?? this.recentHospitals,
      status: status ?? this.status,
      selectedPreset: identical(selectedPreset, _unset)
          ? this.selectedPreset
          : selectedPreset as NeededByPreset?,
      showErrors: showErrors ?? this.showErrors,
      showDuplicateWarning: showDuplicateWarning ?? this.showDuplicateWarning,
      failureCode: identical(failureCode, _unset)
          ? this.failureCode
          : failureCode as String?,
      createdRequestId: identical(createdRequestId, _unset)
          ? this.createdRequestId
          : createdRequestId as String?,
    );
  }

  @override
  List<Object?> get props => [
    step,
    draft,
    validation,
    recentHospitals,
    status,
    selectedPreset,
    showErrors,
    showDuplicateWarning,
    failureCode,
    createdRequestId,
  ];
}

@injectable
class CreateRequestCubit extends Cubit<CreateRequestState> {
  CreateRequestCubit(
    this._validateRequest,
    this._createRequest,
    this._getRecentHospitals,
    this._saveRecentHospital,
    this._getMyOpenRequests,
  ) : super(const CreateRequestState());

  final ValidateRequestDraft _validateRequest;
  final CreateBloodRequest _createRequest;
  final GetRecentHospitals _getRecentHospitals;
  final SaveRecentHospital _saveRecentHospital;
  final GetMyOpenRequests _getMyOpenRequests;

  bool _duplicateConfirmed = false;

  void prefill(NewRequestDraft draft) {
    emit(
      state.copyWith(
        step: CreateRequestStep.form,
        draft: draft,
        validation: const RequestDraftValidation(),
        status: CreateRequestStatus.idle,
        selectedPreset: null,
        showErrors: false,
        failureCode: null,
        showDuplicateWarning: false,
      ),
    );
  }

  Future<void> loadRecentHospitals() async {
    final result = await _getRecentHospitals(const NoParams());
    if (isClosed) {
      return;
    }
    result.fold(
      (_) {},
      (hospitals) => emit(state.copyWith(recentHospitals: hospitals)),
    );
  }

  void setBloodGroup(BloodGroup group) {
    _updateDraft(
      state.draft.copyWith(patientBloodGroup: group),
      RequestField.patientBloodGroup,
    );
  }

  void setUnits(int units) {
    final clamped = units
        .clamp(RequestConstants.minUnits, RequestConstants.maxUnits)
        .toInt();
    _updateDraft(state.draft.copyWith(units: clamped), RequestField.units);
  }

  void setHospitalName(String name) {
    _updateDraft(
      state.draft.copyWith(hospitalName: name),
      RequestField.hospitalName,
    );
  }

  void setLocation({required double latitude, required double longitude}) {
    _updateDraft(
      state.draft.copyWith(latitude: latitude, longitude: longitude),
      RequestField.location,
    );
  }

  void selectNeededByPreset(NeededByPreset preset) {
    final resolved = NeededByPresets.resolve(preset, DateTime.now());
    _updateDraft(
      state.draft.copyWith(neededBy: resolved),
      RequestField.neededBy,
      selectedPreset: preset,
    );
  }

  void setCustomNeededBy(DateTime value) {
    _updateDraft(
      state.draft.copyWith(neededBy: value),
      RequestField.neededBy,
      selectedPreset: NeededByPreset.custom,
    );
  }

  void setUrgency(RequestUrgency urgency) {
    _updateDraft(state.draft.copyWith(urgency: urgency), RequestField.urgency);
  }

  void setNote(String note) {
    _updateDraft(state.draft.copyWith(note: note), RequestField.note);
  }

  Future<void> review() async {
    final validation = await _validate();
    if (isClosed) {
      return;
    }
    if (!validation.isValid) {
      emit(
        state.copyWith(
          step: CreateRequestStep.form,
          validation: validation,
          showErrors: true,
          status: CreateRequestStatus.idle,
          failureCode: null,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        step: CreateRequestStep.review,
        validation: validation,
        showErrors: false,
        status: CreateRequestStatus.idle,
        failureCode: null,
      ),
    );
  }

  void edit() {
    emit(
      state.copyWith(
        step: CreateRequestStep.form,
        status: CreateRequestStatus.idle,
        failureCode: null,
      ),
    );
  }

  Future<void> submit({bool skipDuplicateCheck = false}) async {
    if (state.isSubmitting || state.step == CreateRequestStep.success) {
      return;
    }
    final validation = await _validate();
    if (isClosed) {
      return;
    }
    if (!validation.isValid) {
      emit(
        state.copyWith(
          step: CreateRequestStep.form,
          validation: validation,
          showErrors: true,
          status: CreateRequestStatus.idle,
          failureCode: null,
        ),
      );
      return;
    }

    if (!skipDuplicateCheck && !_duplicateConfirmed) {
      final openResult = await _getMyOpenRequests(const NoParams());
      if (isClosed) {
        return;
      }
      var hasOpenRequest = false;
      openResult.fold(
        (_) {},
        (requests) => hasOpenRequest = requests.isNotEmpty,
      );
      if (hasOpenRequest) {
        emit(state.copyWith(showDuplicateWarning: true));
        return;
      }
    }

    emit(
      state.copyWith(
        status: CreateRequestStatus.submitting,
        showDuplicateWarning: false,
        failureCode: null,
        validation: validation,
      ),
    );
    final result = await _createRequest(CreateBloodRequestParams(state.draft));
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          step: CreateRequestStep.review,
          status: CreateRequestStatus.failure,
          failureCode: errorCodeOf(failure),
        ),
      ),
      (requestId) {
        emit(
          state.copyWith(
            step: CreateRequestStep.success,
            status: CreateRequestStatus.success,
            createdRequestId: requestId,
            failureCode: null,
            showDuplicateWarning: false,
          ),
        );
        unawaited(
          _saveRecentHospital(
            SaveRecentHospitalParams(state.draft.hospitalName),
          ),
        );
      },
    );
  }

  void confirmDuplicate() {
    _duplicateConfirmed = true;
    unawaited(submit(skipDuplicateCheck: true));
  }

  void cancelDuplicate() {
    emit(state.copyWith(showDuplicateWarning: false));
  }

  void clearFailure() {
    if (state.failureCode == null) {
      return;
    }
    emit(state.copyWith(status: CreateRequestStatus.idle, failureCode: null));
  }

  void retry() {
    unawaited(submit(skipDuplicateCheck: true));
  }

  Future<RequestDraftValidation> _validate() async {
    final result = await _validateRequest(
      ValidateRequestDraftParams(draft: state.draft, now: DateTime.now()),
    );
    return result.fold(
      (_) =>
          const RequestDraftValidation({RequestField.hospitalName: 'unknown'}),
      (value) => value,
    );
  }

  void _updateDraft(
    NewRequestDraft draft,
    RequestField field, {
    Object? selectedPreset = _unset,
  }) {
    final errors = Map<RequestField, String>.of(state.validation.errors)
      ..remove(field);
    emit(
      state.copyWith(
        draft: draft,
        validation: RequestDraftValidation(errors),
        selectedPreset: selectedPreset,
        status: state.status == CreateRequestStatus.failure
            ? CreateRequestStatus.idle
            : state.status,
        failureCode: null,
      ),
    );
  }
}
