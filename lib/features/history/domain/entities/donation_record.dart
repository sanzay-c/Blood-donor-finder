import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:equatable/equatable.dart';

class DonationRecord extends Equatable {
  const DonationRecord({
    required this.id,
    required this.donatedOn,
    required this.requestId,
    required this.hospitalName,
    required this.patientBloodGroup,
  });

  final String id;
  final DateTime donatedOn;
  final String requestId;
  final String hospitalName;
  final BloodGroup patientBloodGroup;

  @override
  List<Object?> get props => [
    id,
    donatedOn,
    requestId,
    hospitalName,
    patientBloodGroup,
  ];

  @override
  String toString() => 'DonationRecord(redacted)';
}
