abstract interface class PhoneActionLauncher {
  Future<bool> callPhone(String phone);

  Future<bool> sendSms(String phone);
}
