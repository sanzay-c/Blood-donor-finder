import 'package:blood_donor_finder/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

/// Shorthand getter for [AppLocalizations] on [BuildContext].
extension L10nExtension on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
