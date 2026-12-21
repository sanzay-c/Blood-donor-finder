/// The eight blood groups accepted by the backend enum `public.blood_group`.
enum BloodGroup {
  aPositive('A+'),
  aNegative('A-'),
  bPositive('B+'),
  bNegative('B-'),
  abPositive('AB+'),
  abNegative('AB-'),
  oPositive('O+'),
  oNegative('O-');

  const BloodGroup(this.value);

  /// Value stored in Postgres and shown on blood group chips.
  final String value;

  /// Parses an API value such as `A+`; returns `null` when unknown.
  static BloodGroup? tryParse(String? value) {
    final normalized = value?.trim().toUpperCase();
    if (normalized == null) {
      return null;
    }
    for (final group in values) {
      if (group.value == normalized) {
        return group;
      }
    }
    return null;
  }
}
