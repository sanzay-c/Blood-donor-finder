import 'package:bloc_test/bloc_test.dart';
import 'package:blood_donor_finder/core/theme/theme_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockSharedPreferences extends Mock implements SharedPreferences {}

void main() {
  late MockSharedPreferences prefs;

  setUp(() {
    prefs = MockSharedPreferences();
    when(() => prefs.getString(ThemeCubit.storageKey)).thenReturn(null);
    when(() => prefs.setString(any(), any())).thenAnswer((_) async => true);
  });

  group('ThemeCubit', () {
    test('defaults to ThemeMode.system when no preference is stored', () {
      final cubit = ThemeCubit(prefs);
      expect(cubit.state, ThemeMode.system);
      cubit.close();
    });

    test('loads saved dark mode on initialization', () {
      when(() => prefs.getString(ThemeCubit.storageKey)).thenReturn('dark');
      final cubit = ThemeCubit(prefs);
      expect(cubit.state, ThemeMode.dark);
      cubit.close();
    });

    blocTest<ThemeCubit, ThemeMode>(
      'emits and persists updated ThemeMode',
      build: () => ThemeCubit(prefs),
      act: (cubit) async {
        await cubit.setThemeMode(ThemeMode.light);
        await cubit.setThemeMode(ThemeMode.dark);
      },
      expect: () => const [ThemeMode.light, ThemeMode.dark],
      verify: (_) {
        verify(() => prefs.setString(ThemeCubit.storageKey, 'light')).called(1);
        verify(() => prefs.setString(ThemeCubit.storageKey, 'dark')).called(1);
      },
    );
  });
}
