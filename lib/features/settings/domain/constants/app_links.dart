enum AppLinkTarget { privacyPolicy, termsOfUse, supportEmail }

abstract final class AppLinks {
  static const String privacyPolicyUrl = 'https://blooddonorfinder.app/privacy';
  static const String termsOfUseUrl = 'https://blooddonorfinder.app/terms';
  static const String supportEmail = 'support@blooddonorfinder.app';

  static Uri uriFor(AppLinkTarget target) {
    return switch (target) {
      AppLinkTarget.privacyPolicy => Uri.parse(privacyPolicyUrl),
      AppLinkTarget.termsOfUse => Uri.parse(termsOfUseUrl),
      AppLinkTarget.supportEmail => Uri(
        scheme: 'mailto',
        path: supportEmail,
        queryParameters: {'subject': 'Blood Donor Finder support'},
      ),
    };
  }
}
