import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/features/request/domain/constants/request_constants.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_draft_validation.dart';

abstract final class RequestValidators {
  static RequestDraftValidation validate(
    NewRequestDraft draft, {
    required DateTime now,
  }) {
    final errors = <RequestField, String>{};

    if (draft.patientBloodGroup == null) {
      errors[RequestField.patientBloodGroup] =
          BackendErrorCode.bloodGroupRequired;
    }

    if (draft.units < RequestConstants.minUnits ||
        draft.units > RequestConstants.maxUnits) {
      errors[RequestField.units] = BackendErrorCode.invalidUnits;
    }

    final hospital = draft.hospitalName.trim();
    final hospitalLength = hospital.runes.length;
    if (hospital.isEmpty) {
      errors[RequestField.hospitalName] = BackendErrorCode.hospitalRequired;
    } else if (hospitalLength < RequestConstants.hospitalNameMinLength ||
        hospitalLength > RequestConstants.hospitalNameMaxLength) {
      errors[RequestField.hospitalName] = BackendErrorCode.invalidHospitalName;
    }

    final latitude = draft.latitude;
    final longitude = draft.longitude;
    if (latitude == null || longitude == null) {
      errors[RequestField.location] = BackendErrorCode.hospitalLocationRequired;
    } else if (!_isValidCoordinate(latitude, longitude)) {
      errors[RequestField.location] = BackendErrorCode.invalidLocation;
    }

    final neededBy = draft.neededBy;
    if (neededBy == null) {
      errors[RequestField.neededBy] = BackendErrorCode.neededByRequired;
    } else if (neededBy.isBefore(now.add(RequestConstants.minimumLeadTime))) {
      errors[RequestField.neededBy] = BackendErrorCode.neededByTooSoon;
    } else if (neededBy.isAfter(now.add(RequestConstants.maximumAhead))) {
      errors[RequestField.neededBy] = BackendErrorCode.neededByTooFar;
    }

    if (draft.note.trim().runes.length > RequestConstants.noteMaxLength) {
      errors[RequestField.note] = BackendErrorCode.noteTooLong;
    }

    return RequestDraftValidation(errors);
  }

  static bool _isValidCoordinate(double latitude, double longitude) {
    return latitude.isFinite &&
        longitude.isFinite &&
        latitude >= -90 &&
        latitude <= 90 &&
        longitude >= -180 &&
        longitude <= 180;
  }
}
