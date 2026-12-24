import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists and emits the user's preferred [ThemeMode] (`system`, `light`, `dark`).
@lazySingleton
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._prefs) : super(_loadSavedTheme(_prefs));

  static const String storageKey = 'app_theme_mode';
  final SharedPreferences _prefs;

  static ThemeMode _loadSavedTheme(SharedPreferences prefs) {
    final raw = prefs.getString(storageKey);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  /// Updates the active theme mode and persists it to [SharedPreferences].
  Future<void> setThemeMode(ThemeMode mode) async {
    emit(mode);
    await _prefs.setString(storageKey, mode.name);
  }
}
