/// Server-side filter for the donor's incoming requests list.
enum IncomingFilter {
  pending('pending'),
  accepted('accepted'),
  past('past'),
  all('all');

  const IncomingFilter(this.value);

  final String value;
}
