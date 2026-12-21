import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/features/request/domain/constants/request_constants.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class RecentHospitalsLocalDataSource {
  Future<List<String>> getRecentHospitals();

  Future<void> saveRecentHospital(String name);
}

@LazySingleton(as: RecentHospitalsLocalDataSource)
class SharedPreferencesRecentHospitalsLocalDataSource
    implements RecentHospitalsLocalDataSource {
  const SharedPreferencesRecentHospitalsLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<List<String>> getRecentHospitals() async {
    try {
      final raw = _prefs.getStringList(
        RequestConstants.recentHospitalsStorageKey,
      );
      return _sanitize(raw ?? const []);
    } catch (_) {
      throw const CacheException('Could not read recent hospitals');
    }
  }

  @override
  Future<void> saveRecentHospital(String name) async {
    final cleaned = name.trim();
    if (cleaned.isEmpty) {
      return;
    }
    try {
      final existing = _sanitize(
        _prefs.getStringList(RequestConstants.recentHospitalsStorageKey) ??
            const [],
      );
      final normalized = cleaned.toLowerCase();
      final updated = [
        cleaned,
        ...existing.where((item) => item.toLowerCase() != normalized),
      ].take(RequestConstants.maxRecentHospitals).toList(growable: false);
      final saved = await _prefs.setStringList(
        RequestConstants.recentHospitalsStorageKey,
        updated,
      );
      if (!saved) {
        throw const CacheException('Could not save the recent hospital');
      }
    } on CacheException {
      rethrow;
    } catch (_) {
      throw const CacheException('Could not save the recent hospital');
    }
  }

  List<String> _sanitize(List<String> values) {
    final seen = <String>{};
    final result = <String>[];
    for (final value in values) {
      final cleaned = value.trim();
      if (cleaned.isEmpty || !seen.add(cleaned.toLowerCase())) {
        continue;
      }
      result.add(cleaned);
      if (result.length == RequestConstants.maxRecentHospitals) {
        break;
      }
    }
    return result;
  }
}
