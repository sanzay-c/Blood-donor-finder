import 'package:equatable/equatable.dart';

/// A district of Nepal with both official-language names.
class District extends Equatable {
  const District({required this.en, required this.ne});

  final String en;
  final String ne;

  /// Returns the name for [languageCode], falling back to English.
  String nameFor(String languageCode) => languageCode == 'ne' ? ne : en;

  @override
  List<Object?> get props => [en, ne];
}
