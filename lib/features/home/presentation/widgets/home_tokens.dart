import 'package:blood_donor_finder/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Success container/foreground pair matching the active brightness.
({Color container, Color onContainer}) successPalette(ThemeData theme) {
  if (theme.brightness == Brightness.dark) {
    return (
      container: AppColors.darkSuccessContainer,
      onContainer: AppColors.darkOnSuccessContainer,
    );
  }
  return (
    container: AppColors.lightSuccessContainer,
    onContainer: AppColors.lightOnSuccessContainer,
  );
}

/// Accent (amber) container/foreground pair from the active color scheme.
({Color container, Color onContainer}) accentPalette(ThemeData theme) {
  return (
    container: theme.colorScheme.tertiaryContainer,
    onContainer: theme.colorScheme.onTertiaryContainer,
  );
}
