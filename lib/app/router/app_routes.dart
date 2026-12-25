/// Route names and path constants for `GoRouter`.
abstract final class AppRoutes {
  static const String accountSuspendedName = 'accountSuspended';
  static const String accountSuspendedPath = '/account-suspended';
  static const String splashName = 'splash';
  static const String splashPath = '/';

  static const String languageName = 'language';
  static const String languagePath = '/language';

  static const String onboardingName = 'onboarding';
  static const String onboardingPath = '/onboarding';

  static const String loginName = 'login';
  static const String loginPath = '/login';

  static const String otpName = 'otp';
  static const String otpPath = '/login/otp';

  static const String passwordResetName = 'passwordReset';
  static const String passwordResetPath = '/password-reset';

  static const String completeProfileName = 'completeProfile';
  static const String completeProfilePath = '/complete-profile';

  static const String homeName = 'home';
  static const String homePath = '/home';

  static const String requestsName = 'requests';
  static const String requestsPath = '/requests';

  static const String requestDetailsName = 'requestDetails';
  static const String requestDetailsPath = '/requests/:id';

  static String requestDetailsLocation(String id) => '/requests/$id';

  static const String incomingDetailName = 'incomingDetail';
  static const String incomingDetailPath = '/incoming/:matchId';

  static String incomingDetailLocation(String matchId) => '/incoming/$matchId';

  static const String requestSearchingName = 'requestSearching';
  static const String requestSearchingPath = '/requests/:id/searching';

  static String requestSearchingLocation(String id) =>
      '/requests/$id/searching';

  static const String safetyReportName = 'safetyReport';
  static const String safetyReportPath = '/safety/report/:matchId';

  static String safetyReportLocation(String matchId, {required String role}) =>
      Uri(
        path: '/safety/report/$matchId',
        queryParameters: {'role': role},
      ).toString();

  static const String historyName = 'history';
  static const String historyPath = '/history';

  static const String historyDonationsName = 'historyDonations';
  static const String historyDonationsPath = '/history/donations';

  static const String profileName = 'profile';
  static const String profilePath = '/profile';

  static const String settingsName = 'settings';
  static const String settingsPath = '/settings';

  static const String settingsAccountName = 'settingsAccount';
  static const String settingsAccountPath = '/settings/account';

  static const String settingsDataUseName = 'settingsDataUse';
  static const String settingsDataUsePath = '/settings/data-use';

  static const String settingsBlockedName = 'settingsBlocked';
  static const String settingsBlockedPath = '/settings/blocked';

  static const String settingsDeleteAccountName = 'settingsDeleteAccount';
  static const String settingsDeleteAccountPath = '/settings/delete-account';

  static const String notificationsName = 'notifications';
  static const String notificationsPath = '/notifications';

  static const String newRequestName = 'newRequest';
  static const String newRequestPath = '/request/new';

  static const String donorRegisterName = 'donorRegister';
  static const String donorRegisterPath = '/donor/register';

  static const String donorProfileName = 'donorProfile';
  static const String donorProfilePath = '/donor/profile';

  static const String donorEditName = 'donorEdit';
  static const String donorEditPath = '/donor/edit';
}
