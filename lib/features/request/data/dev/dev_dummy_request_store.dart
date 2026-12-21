import 'package:blood_donor_finder/features/home/domain/entities/my_open_request.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';

/// Dev-only in-memory store so created requests appear on the Home screen.
class DevDummyRequestStore {
  final List<MyOpenRequest> _requests = [];

  List<MyOpenRequest> get openRequests => List.unmodifiable(_requests);

  String add(NewRequestDraft draft) {
    final id = 'dev-request-${DateTime.now().microsecondsSinceEpoch}';
    final bloodGroup = draft.patientBloodGroup;
    if (bloodGroup != null) {
      _requests.insert(
        0,
        MyOpenRequest(
          id: id,
          patientBloodGroup: bloodGroup,
          units: draft.units,
          hospitalName: draft.hospitalName.trim(),
          neededBy: draft.neededBy ?? DateTime.now(),
        ),
      );
    }
    return id;
  }
}
