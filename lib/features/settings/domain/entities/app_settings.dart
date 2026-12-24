import 'package:blood_donor_finder/features/settings/domain/entities/notification_preferences.dart';
import 'package:equatable/equatable.dart';

enum AppThemeMode { system, light, dark }

class AppSettings extends Equatable {
  const AppSettings({
    this.languageCode = 'en',
    this.themeMode = AppThemeMode.system,
    this.notifications = const NotificationPreferences(),
  });

  final String languageCode;
  final AppThemeMode themeMode;
  final NotificationPreferences notifications;

  AppSettings copyWith({
    String? languageCode,
    AppThemeMode? themeMode,
    NotificationPreferences? notifications,
  }) {
    return AppSettings(
      languageCode: languageCode ?? this.languageCode,
      themeMode: themeMode ?? this.themeMode,
      notifications: notifications ?? this.notifications,
    );
  }

  @override
  List<Object?> get props => [languageCode, themeMode, notifications];
}

class AppInfo extends Equatable {
  const AppInfo({
    required this.version,
    required this.buildNumber,
    required this.flavor,
  });

  final String version;
  final String buildNumber;
  final String flavor;

  bool get isDev => flavor == 'dev';

  @override
  List<Object?> get props => [version, buildNumber, flavor];
}
