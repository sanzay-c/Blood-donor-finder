import 'package:blood_donor_finder/features/matching/domain/entities/search_progress.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:injectable/injectable.dart';

/// Localized labels supplied by the presentation layer for a share message.
class ShareTextLabels {
  const ShareTextLabels({
    required this.appName,
    required this.bloodGroupLabel,
    required this.unitsLabel,
    required this.hospitalLabel,
    required this.neededByLabel,
  });

  final String appName;
  final String bloodGroupLabel;
  final String unitsLabel;
  final String hospitalLabel;
  final String neededByLabel;
}

/// Builds a short, privacy-safe request share message.
@injectable
class BuildShareText {
  const BuildShareText();

  String call({
    required SearchProgress progress,
    required String neededByText,
    required ShareTextLabels labels,
  }) {
    return forDetails(
      patientBloodGroup: progress.patientBloodGroup,
      units: progress.units,
      hospitalName: progress.hospitalName,
      neededByText: neededByText,
      labels: labels,
    );
  }

  String forDetails({
    required BloodGroup patientBloodGroup,
    required int units,
    required String hospitalName,
    required String neededByText,
    required ShareTextLabels labels,
  }) {
    return [
      labels.appName,
      '${labels.bloodGroupLabel}: ${patientBloodGroup.value}',
      '${labels.unitsLabel}: $units',
      '${labels.hospitalLabel}: ${hospitalName.trim()}',
      '${labels.neededByLabel}: $neededByText',
    ].join('\n');
  }
}
