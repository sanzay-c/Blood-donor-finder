import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';

/// Red blood cell donor-to-patient compatibility table.
abstract final class BloodCompatibility {
  static const Map<BloodGroup, Set<BloodGroup>> _compatiblePatients = {
    BloodGroup.oNegative: {
      BloodGroup.oNegative,
      BloodGroup.oPositive,
      BloodGroup.aNegative,
      BloodGroup.aPositive,
      BloodGroup.bNegative,
      BloodGroup.bPositive,
      BloodGroup.abNegative,
      BloodGroup.abPositive,
    },
    BloodGroup.oPositive: {
      BloodGroup.oPositive,
      BloodGroup.aPositive,
      BloodGroup.bPositive,
      BloodGroup.abPositive,
    },
    BloodGroup.aNegative: {
      BloodGroup.aNegative,
      BloodGroup.aPositive,
      BloodGroup.abNegative,
      BloodGroup.abPositive,
    },
    BloodGroup.aPositive: {BloodGroup.aPositive, BloodGroup.abPositive},
    BloodGroup.bNegative: {
      BloodGroup.bNegative,
      BloodGroup.bPositive,
      BloodGroup.abNegative,
      BloodGroup.abPositive,
    },
    BloodGroup.bPositive: {BloodGroup.bPositive, BloodGroup.abPositive},
    BloodGroup.abNegative: {BloodGroup.abNegative, BloodGroup.abPositive},
    BloodGroup.abPositive: {BloodGroup.abPositive},
  };

  /// Whether [donor] red blood cells can be given to [patient].
  static bool canDonate(BloodGroup donor, BloodGroup patient) {
    return _compatiblePatients[donor]?.contains(patient) ?? false;
  }

  /// Patient groups that [donor] can help.
  static Set<BloodGroup> patientGroupsFor(BloodGroup donor) {
    return _compatiblePatients[donor] ?? const {};
  }
}
