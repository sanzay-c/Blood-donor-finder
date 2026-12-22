import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_request.dart';
import 'package:equatable/equatable.dart';

/// One offset-paginated page of incoming donor requests.
class IncomingPageResult extends Equatable {
  const IncomingPageResult({required this.items, required this.hasMore});

  final List<IncomingRequest> items;
  final bool hasMore;

  @override
  List<Object?> get props => [items, hasMore];
}
