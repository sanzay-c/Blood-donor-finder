import 'package:blood_donor_finder/features/history/domain/entities/donation_record.dart';
import 'package:equatable/equatable.dart';

class DonationPageResult extends Equatable {
  const DonationPageResult({required this.items, required this.hasMore});

  final List<DonationRecord> items;
  final bool hasMore;

  @override
  List<Object?> get props => [items, hasMore];
}
