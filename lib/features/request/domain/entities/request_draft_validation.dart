import 'package:equatable/equatable.dart';

enum RequestField {
  patientBloodGroup,
  units,
  hospitalName,
  location,
  neededBy,
  urgency,
  note,
}

class RequestDraftValidation extends Equatable {
  const RequestDraftValidation([this.errors = const {}]);

  final Map<RequestField, String> errors;

  bool get isValid => errors.isEmpty;

  String? errorFor(RequestField field) => errors[field];

  RequestField? get firstInvalidField {
    for (final field in RequestField.values) {
      if (errors.containsKey(field)) {
        return field;
      }
    }
    return null;
  }

  @override
  List<Object?> get props => [errors];
}
