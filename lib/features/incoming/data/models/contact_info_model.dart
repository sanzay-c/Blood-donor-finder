import 'package:blood_donor_finder/features/incoming/domain/entities/contact_info.dart';

abstract final class ContactInfoModel {
  static ContactInfo fromRow(Map<String, dynamic> row) {
    final fullName = row['full_name'];
    final phone = row['phone'];
    if (fullName is! String ||
        fullName.trim().isEmpty ||
        phone is! String ||
        phone.trim().isEmpty) {
      throw const FormatException('Invalid contact response');
    }
    return ContactInfo(fullName: fullName.trim(), phone: phone.trim());
  }
}
