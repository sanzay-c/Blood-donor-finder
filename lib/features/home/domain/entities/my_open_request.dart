import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:equatable/equatable.dart';

/// One of the signed-in user's own open requests.
class MyOpenRequest extends Equatable {
  const MyOpenRequest({
    required this.id,
    required this.patientBloodGroup,
    required this.units,
    required this.hospitalName,
    required this.neededBy,
  });

  final String id;
  final BloodGroup patientBloodGroup;
  final int units;
  final String hospitalName;
  final DateTime neededBy;

  @override
  List<Object?> get props => [
    id,
    patientBloodGroup,
    units,
    hospitalName,
    neededBy,
  ];
}
