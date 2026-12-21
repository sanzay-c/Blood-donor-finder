import 'package:blood_donor_finder/features/auth/data/models/profile_model.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProfileModel.fromJson', () {
    test('maps all profile columns', () {
      final model = ProfileModel.fromJson(const {
        'id': 'user-1',
        'email': 'donor@example.com',
        'full_name': 'Asha Rai',
        'phone': '+9779812345678',
        'preferred_locale': 'ne',
      });

      expect(model.id, 'user-1');
      expect(model.email, 'donor@example.com');
      expect(model.fullName, 'Asha Rai');
      expect(model.phone, '+9779812345678');
      expect(model.preferredLocale, 'ne');
    });

    test('defaults the locale and allows missing optional columns', () {
      final model = ProfileModel.fromJson(const {'id': 'user-1'});

      expect(model.email, isNull);
      expect(model.fullName, isNull);
      expect(model.phone, isNull);
      expect(model.preferredLocale, 'en');
    });
  });

  test('toEntity returns an equivalent profile', () {
    const model = ProfileModel(
      id: 'user-1',
      email: 'donor@example.com',
      fullName: 'Asha Rai',
      phone: '+9779812345678',
    );

    expect(
      model.toEntity(),
      const Profile(
        id: 'user-1',
        email: 'donor@example.com',
        fullName: 'Asha Rai',
        phone: '+9779812345678',
      ),
    );
  });
}
