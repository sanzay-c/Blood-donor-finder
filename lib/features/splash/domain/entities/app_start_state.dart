import 'package:equatable/equatable.dart';

/// Persisted startup flags and session state used to decide the first route.
class AppStartState extends Equatable {
  const AppStartState({
    required this.languageChosen,
    required this.onboardingSeen,
    required this.hasSession,
    this.profileComplete = false,
  });

  final bool languageChosen;
  final bool onboardingSeen;
  final bool hasSession;

  /// Only meaningful when [hasSession] is true.
  final bool profileComplete;

  @override
  List<Object?> get props => [
        languageChosen,
        onboardingSeen,
        hasSession,
        profileComplete,
      ];
}
