/// Reasons accepted by the `report_match` RPC.
enum ReportReason {
  fakeRequest('fake_request'),
  askingForMoney('asking_for_money'),
  harassment('harassment'),
  wrongInformation('wrong_information'),
  noShow('no_show'),
  spam('spam'),
  other('other');

  const ReportReason(this.code);

  final String code;

  /// Reasons that can also block the other person by default.
  bool get defaultsToBlock =>
      this == fakeRequest || this == askingForMoney || this == harassment;
}
