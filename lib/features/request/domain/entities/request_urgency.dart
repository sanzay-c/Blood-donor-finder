enum RequestUrgency {
  normal('normal'),
  urgent('urgent'),
  critical('critical');

  const RequestUrgency(this.value);

  final String value;

  static RequestUrgency? tryParse(String? value) {
    final normalized = value?.trim().toLowerCase();
    for (final urgency in values) {
      if (urgency.value == normalized) {
        return urgency;
      }
    }
    return null;
  }
}
