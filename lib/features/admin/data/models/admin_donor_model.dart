import 'package:blood_donor_finder/features/admin/data/models/admin_json.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_donor.dart';

class AdminDonorModel {
  const AdminDonorModel({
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

  factory AdminDonorModel.fromJson(Object? raw) {
    final root = readJsonMap(raw);
    if (root == null) {
      throw const FormatException('Invalid donor row');
    }
    final profile = readChildMap(root, const ['profile', 'user']) ?? root;
    final donor =
        readChildMap(root, const ['donor_profile', 'donorProfile', 'donor']) ??
        root;

    final id =
        readString(profile, const ['id', 'user_id', 'userId']) ??
        readString(root, const ['id', 'user_id', 'userId']);
    if (id == null) {
      throw const FormatException('Invalid donor id');
    }

    return AdminDonorModel(
      id: id,
      fullName: readString(profile, const ['full_name', 'fullName', 'name']),
      email: readString(profile, const ['email']),
      phone: readString(profile, const ['phone']),
      bloodGroup: readString(donor, const ['blood_group', 'bloodGroup']),
      district: readString(donor, const ['district']),
      isVerified:
          readBool(donor, const ['verified', 'is_verified', 'isVerified']) ??
          false,
      isSuspended:
          readBool(profile, const [
            'is_suspended',
            'isSuspended',
            'suspended',
          ]) ??
          false,
      createdAt: readDate(profile, const ['created_at', 'createdAt']),
    );
  }

  final String id;
  final String? fullName;
  final String? email;
  final String? phone;
  final String? bloodGroup;
  final String? district;
  final bool isVerified;
  final bool isSuspended;
  final DateTime? createdAt;

  AdminDonorSummary toEntity() {
    return AdminDonorSummary(
      id: id,
      fullName: fullName,
      email: email,
      phone: phone,
      bloodGroup: bloodGroup,
      district: district,
      isVerified: isVerified,
      isSuspended: isSuspended,
      createdAt: createdAt,
    );
  }
}

class AdminUserDetailModel {
  const AdminUserDetailModel({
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

  factory AdminUserDetailModel.fromJson(Object? raw) {
    final root = readJsonMap(raw);
    if (root == null) {
      throw const FormatException('Invalid user response');
    }
    final unwrapped = readChildMap(root, const ['data', 'result']) ?? root;
    final profile =
        readChildMap(unwrapped, const ['profile', 'user']) ?? unwrapped;
    var donor = readChildMap(unwrapped, const [
      'donor_profile',
      'donorProfile',
      'donor',
    ]);
    if (donor == null) {
      final looksLikeDonor =
          readField(unwrapped, const [
            'blood_group',
            'bloodGroup',
            'date_of_birth',
            'dateOfBirth',
            'verified',
          ]) !=
          null;
      if (looksLikeDonor) {
        donor = unwrapped;
      }
    }

    final id =
        readString(profile, const ['id', 'user_id', 'userId']) ??
        readString(unwrapped, const ['id', 'user_id', 'userId']);
    if (id == null) {
      throw const FormatException('Invalid user id');
    }

    return AdminUserDetailModel(
      id: id,
      fullName: readString(profile, const ['full_name', 'fullName', 'name']),
      email: readString(profile, const ['email']),
      phone: readString(profile, const ['phone']),
      role: readString(profile, const ['role']) ?? 'user',
      isSuspended:
          readBool(profile, const [
            'is_suspended',
            'isSuspended',
            'suspended',
          ]) ??
          false,
      createdAt: readDate(profile, const ['created_at', 'createdAt']),
      hasDonorProfile: donor != null,
      bloodGroup: donor == null
          ? null
          : readString(donor, const ['blood_group', 'bloodGroup']),
      dateOfBirth: donor == null
          ? null
          : readDate(donor, const ['date_of_birth', 'dateOfBirth']),
      district: donor == null ? null : readString(donor, const ['district']),
      isAvailable: donor == null
          ? false
          : readBool(donor, const [
                  'is_available',
                  'isAvailable',
                  'available',
                ]) ??
                false,
      lastDonationDate: donor == null
          ? null
          : readDate(donor, const ['last_donation_date', 'lastDonationDate']),
      isVerified: donor == null
          ? false
          : readBool(donor, const ['verified', 'is_verified', 'isVerified']) ??
                false,
      consentAt: donor == null
          ? null
          : readDate(donor, const ['consent_at', 'consentAt']),
      donorUpdatedAt: donor == null
          ? null
          : readDate(donor, const ['updated_at', 'updatedAt']),
      requestsCount:
          readInt(unwrapped, const ['requests_count', 'requestsCount']) ?? 0,
      donationsCount:
          readInt(unwrapped, const ['donations_count', 'donationsCount']) ?? 0,
      reportsAgainst:
          readInt(unwrapped, const ['reports_against', 'reportsAgainst']) ?? 0,
      reportsFiled:
          readInt(unwrapped, const ['reports_filed', 'reportsFiled']) ?? 0,
    );
  }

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

  AdminUserDetail toEntity() {
    return AdminUserDetail(
      id: id,
      fullName: fullName,
      email: email,
      phone: phone,
      role: role,
      isSuspended: isSuspended,
      createdAt: createdAt,
      hasDonorProfile: hasDonorProfile,
      bloodGroup: bloodGroup,
      dateOfBirth: dateOfBirth,
      district: district,
      isAvailable: isAvailable,
      lastDonationDate: lastDonationDate,
      isVerified: isVerified,
      consentAt: consentAt,
      donorUpdatedAt: donorUpdatedAt,
      requestsCount: requestsCount,
      donationsCount: donationsCount,
      reportsAgainst: reportsAgainst,
      reportsFiled: reportsFiled,
    );
  }
}
