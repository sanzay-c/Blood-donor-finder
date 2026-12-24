import 'package:equatable/equatable.dart';

class AdminPage<T> extends Equatable {
  AdminPage({
    required List<T> items,
    required this.limit,
    required this.offset,
    this.total,
  }) : items = List.unmodifiable(items);

  final List<T> items;
  final int limit;
  final int offset;
  final int? total;

  bool get hasPrevious => offset > 0;
  bool get hasNext {
    if (items.length < limit) {
      return false;
    }
    final knownTotal = total;
    return knownTotal == null || offset + items.length < knownTotal;
  }

  int get pageNumber => (offset ~/ limit) + 1;

  @override
  List<Object?> get props => [items, limit, offset, total];
}
