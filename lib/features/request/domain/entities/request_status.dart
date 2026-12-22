/// Lifecycle state of a blood request stored by the backend.
enum RequestStatus {
  open('open'),
  fulfilled('fulfilled'),
  cancelled('cancelled'),
  expired('expired');

  const RequestStatus(this.value);

  final String value;

  bool get isTerminal => this != open;

  static RequestStatus? tryParse(String? value) {
    final normalized = value?.trim().toLowerCase();
    for (final status in values) {
      if (status.value == normalized) {
        return status;
      }
    }
    return null;
  }
}
