import 'package:blood_donor_finder/features/request/domain/entities/request_summary.dart';
import 'package:equatable/equatable.dart';

/// One page of the user's requests plus whether another page exists.
class RequestPageResult extends Equatable {
  const RequestPageResult({required this.items, required this.hasMore});

  final List<RequestSummary> items;
  final bool hasMore;

  @override
  List<Object?> get props => [items, hasMore];
}
