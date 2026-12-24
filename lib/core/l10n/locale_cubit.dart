import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists and emits the active app [Locale] (`en` or `ne`).
@lazySingleton
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(this._prefs) : super(_loadSavedLocale(_prefs));

  static const String storageKey = 'app_locale_code';
  static const Locale english = Locale('en');
  static const Locale nepali = Locale('ne');
  static const List<Locale> supportedLocales = [english, nepali];

  final SharedPreferences _prefs;

  static Locale _loadSavedLocale(SharedPreferences prefs) {
    final code = prefs.getString(storageKey);
    return code == nepali.languageCode ? nepali : english;
  }

  /// Switches the app locale immediately and persists the language code.
  Future<void> setLocale(Locale locale) async {
    final normalized =
        locale.languageCode == nepali.languageCode ? nepali : english;
    emit(normalized);
    await _prefs.setString(storageKey, normalized.languageCode);
  }

  /// Toggles between English (`en`) and Nepali (`ne`).
  Future<void> toggleLocale() {
    final next = state.languageCode == english.languageCode ? nepali : english;
    return setLocale(next);
  }
}
