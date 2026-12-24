import 'package:equatable/equatable.dart';

enum AdminDonorFilter {
  unverified,
  verified,
  all;

  String get rpcValue => name;
}

class AdminDonorSummary extends Equatable {
  const AdminDonorSummary({
    required this.id,
    this.fullName,
    this.email,
    this.phone,
    this.bloodGroup,
    this.district,
    this.isVerified = false,
    this.isSuspended = false,
    this.createdAt,
  });

  final String id;
  final String? fullName;
  final String? email;
  final String? phone;
  final String? bloodGroup;
  final String? district;
  final bool isVerified;
  final bool isSuspended;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [
    id,
    fullName,
    email,
    phone,
    bloodGroup,
    district,
    isVerified,
    isSuspended,
    createdAt,
  ];
}

class AdminUserDetail extends Equatable {
  const AdminUserDetail({
    required this.id,
    this.fullName,
    this.email,
    this.phone,
    this.role = 'user',
    this.isSuspended = false,
    this.createdAt,
    this.hasDonorProfile = false,
    this.bloodGroup,
    this.dateOfBirth,
    this.district,
    this.isAvailable = false,
    this.lastDonationDate,
    this.isVerified = false,
    this.consentAt,
    this.donorUpdatedAt,
    this.requestsCount = 0,
    this.donationsCount = 0,
    this.reportsAgainst = 0,
    this.reportsFiled = 0,
  });

  final String id;
  final String? fullName;
  final String? email;
  final String? phone;
  final String role;
  final bool isSuspended;
  final DateTime? createdAt;
  final bool hasDonorProfile;
  final String? bloodGroup;
  final DateTime? dateOfBirth;
  final String? district;
  final bool isAvailable;
  final DateTime? lastDonationDate;
  final bool isVerified;
  final DateTime? consentAt;
  final DateTime? donorUpdatedAt;
  final int requestsCount;
  final int donationsCount;
  final int reportsAgainst;
  final int reportsFiled;

  AdminUserDetail copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? role,
    bool? isSuspended,
    DateTime? createdAt,
    bool? hasDonorProfile,
    String? bloodGroup,
    DateTime? dateOfBirth,
    String? district,
    bool? isAvailable,
    DateTime? lastDonationDate,
    bool? isVerified,
    DateTime? consentAt,
    DateTime? donorUpdatedAt,
    int? requestsCount,
    int? donationsCount,
    int? reportsAgainst,
    int? reportsFiled,
  }) {
    return AdminUserDetail(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      isSuspended: isSuspended ?? this.isSuspended,
      createdAt: createdAt ?? this.createdAt,
      hasDonorProfile: hasDonorProfile ?? this.hasDonorProfile,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      district: district ?? this.district,
      isAvailable: isAvailable ?? this.isAvailable,
      lastDonationDate: lastDonationDate ?? this.lastDonationDate,
      isVerified: isVerified ?? this.isVerified,
      consentAt: consentAt ?? this.consentAt,
      donorUpdatedAt: donorUpdatedAt ?? this.donorUpdatedAt,
      requestsCount: requestsCount ?? this.requestsCount,
      donationsCount: donationsCount ?? this.donationsCount,
      reportsAgainst: reportsAgainst ?? this.reportsAgainst,
      reportsFiled: reportsFiled ?? this.reportsFiled,
    );
  }

  @override
  List<Object?> get props => [
    id,
    fullName,
    email,
    phone,
    role,
    isSuspended,
    createdAt,
    hasDonorProfile,
    bloodGroup,
    dateOfBirth,
    district,
    isAvailable,
    lastDonationDate,
    isVerified,
    consentAt,
    donorUpdatedAt,
    requestsCount,
    donationsCount,
    reportsAgainst,
    reportsFiled,
  ];
}
