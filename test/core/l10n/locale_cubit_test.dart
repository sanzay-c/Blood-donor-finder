import 'package:bloc_test/bloc_test.dart';
import 'package:blood_donor_finder/core/l10n/locale_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockSharedPreferences extends Mock implements SharedPreferences {}

void main() {
  late MockSharedPreferences prefs;

  setUp(() {
    prefs = MockSharedPreferences();
    when(() => prefs.getString(LocaleCubit.storageKey)).thenReturn(null);
    when(() => prefs.setString(any(), any())).thenAnswer((_) async => true);
  });

  group('LocaleCubit', () {
    test('defaults to English when no preference is stored', () {
      final cubit = LocaleCubit(prefs);
      expect(cubit.state, LocaleCubit.english);
      cubit.close();
    });

    test('loads saved Nepali locale on initialization', () {
      when(() => prefs.getString(LocaleCubit.storageKey)).thenReturn('ne');
      final cubit = LocaleCubit(prefs);
      expect(cubit.state, LocaleCubit.nepali);
      cubit.close();
    });

    blocTest<LocaleCubit, Locale>(
      'emits Nepali and persists choice when setLocale(ne) is called',
      build: () => LocaleCubit(prefs),
      act: (cubit) => cubit.setLocale(const Locale('ne')),
      expect: () => const [Locale('ne')],
      verify: (_) {
        verify(() => prefs.setString(LocaleCubit.storageKey, 'ne')).called(1);
      },
    );

    blocTest<LocaleCubit, Locale>(
      'toggles between English and Nepali and persists each change',
      build: () => LocaleCubit(prefs),
      act: (cubit) async {
        await cubit.toggleLocale();
        await cubit.toggleLocale();
      },
      expect: () => const [Locale('ne'), Locale('en')],
      verify: (_) {
        verify(() => prefs.setString(LocaleCubit.storageKey, 'ne')).called(1);
        verify(() => prefs.setString(LocaleCubit.storageKey, 'en')).called(1);
      },
    );

    blocTest<LocaleCubit, Locale>(
      'normalizes unsupported locale codes to English',
      build: () => LocaleCubit(prefs),
      act: (cubit) => cubit.setLocale(const Locale('fr')),
      expect: () => const [Locale('en')],
      verify: (_) {
        verify(() => prefs.setString(LocaleCubit.storageKey, 'en')).called(1);
      },
    );
  });
}
