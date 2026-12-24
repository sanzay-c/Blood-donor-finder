import 'package:blood_donor_finder/features/safety/domain/entities/report_reason.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/safety_role.dart';
import 'package:injectable/injectable.dart';

/// Returns the report reasons that make sense for the user's side of a match.
@injectable
class GetReasonsForRole {
  const GetReasonsForRole();

  List<ReportReason> call(SafetyRole role) {
    return switch (role) {
      SafetyRole.donor => const [
        ReportReason.fakeRequest,
        ReportReason.askingForMoney,
        ReportReason.harassment,
        ReportReason.wrongInformation,
        ReportReason.spam,
        ReportReason.other,
      ],
      SafetyRole.requester => ReportReason.values,
    };
  }
}
