import 'package:blood_donor_finder/features/incoming/domain/repositories/phone_action_launcher.dart';
import 'package:injectable/injectable.dart';
import 'package:url_launcher/url_launcher.dart';

@LazySingleton(as: PhoneActionLauncher)
class UrlLauncherPhoneActionLauncher implements PhoneActionLauncher {
  const UrlLauncherPhoneActionLauncher();

  @override
  Future<bool> callPhone(String phone) => _launch('tel', phone);

  @override
  Future<bool> sendSms(String phone) => _launch('sms', phone);

  Future<bool> _launch(String scheme, String phone) async {
    final value = phone.trim();
    if (value.isEmpty) {
      return false;
    }
    try {
      return await launchUrl(
        Uri(scheme: scheme, path: value),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }
}
