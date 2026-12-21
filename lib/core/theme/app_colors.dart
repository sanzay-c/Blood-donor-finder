import 'package:flutter/material.dart';

/// Design tokens for light and dark themes from `DESIGN.md`.
abstract final class AppColors {
  // Brand & semantic colors
  static const Color terracotta = Color(0xFFC65D3B);
  static const Color amber = Color(0xFFE8A33D);
  static const Color onAmber = Color(0xFF2B1B17);
  static const Color success = Color(0xFF2E7D4F);
  static const Color onSuccess = Color(0xFFFFFFFF);
  static const Color error = Color(0xFFC62828);
  static const Color onError = Color(0xFFFFFFFF);

  // Light palette
  static const Color lightPrimary = Color(0xFFB3261E);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFFFFEDEA);
  static const Color lightOnPrimaryContainer = Color(0xFF690003);
  static const Color lightSecondary = Color(0xFF9F4021);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightSecondaryContainer = Color(0xFFFFDBD0);
  static const Color lightOnSecondaryContainer = Color(0xFF5E1700);
  static const Color lightAccent = Color(0xFFE8A33D);
  static const Color lightOnAccent = Color(0xFF2B1B17);
  static const Color lightAccentContainer = Color(0xFFFFEEDD);
  static const Color lightOnAccentContainer = Color(0xFF462B00);
  static const Color lightBackground = Color(0xFFFFF8F2);
  static const Color lightOnBackground = Color(0xFF2B1B17);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightOnSurface = Color(0xFF2B1B17);
  static const Color lightSurfaceContainerLow = Color(0xFFFFF3EA);
  static const Color lightSurfaceContainer = Color(0xFFFBECE2);
  static const Color lightSurfaceContainerHigh = Color(0xFFF5E2D6);
  static const Color lightMuted = Color(0xFF7A625A);
  static const Color lightOutline = Color(0xFFA79089);
  static const Color lightOutlineVariant = Color(0xFFF0DBD3);
  static const Color lightSuccessContainer = Color(0xFFE3F5EA);
  static const Color lightOnSuccessContainer = Color(0xFF00391D);
  static const Color lightErrorContainer = Color(0xFFFFDAD6);
  static const Color lightOnErrorContainer = Color(0xFF690007);

  // Dark palette
  static const Color darkPrimary = Color(0xFFFF8A75);
  static const Color darkOnPrimary = Color(0xFF2B1B17);
  static const Color darkPrimaryContainer = Color(0xFF690003);
  static const Color darkOnPrimaryContainer = Color(0xFFFFDAD5);
  static const Color darkSecondary = Color(0xFFFF8B66);
  static const Color darkOnSecondary = Color(0xFF3A0B00);
  static const Color darkSecondaryContainer = Color(0xFF5E1700);
  static const Color darkOnSecondaryContainer = Color(0xFFFFDBD0);
  static const Color darkAccent = Color(0xFFFFB956);
  static const Color darkOnAccent = Color(0xFF2A1800);
  static const Color darkAccentContainer = Color(0xFF462B00);
  static const Color darkOnAccentContainer = Color(0xFFFFDDB5);
  static const Color darkBackground = Color(0xFF1A1210);
  static const Color darkOnBackground = Color(0xFFF7EDE8);
  static const Color darkSurface = Color(0xFF261B18);
  static const Color darkOnSurface = Color(0xFFF7EDE8);
  static const Color darkSurfaceContainerLow = Color(0xFF211714);
  static const Color darkSurfaceContainer = Color(0xFF30231F);
  static const Color darkSurfaceContainerHigh = Color(0xFF3B2B26);
  static const Color darkMuted = Color(0xFFC2A59C);
  static const Color darkOutline = Color(0xFF76645F);
  static const Color darkOutlineVariant = Color(0xFF3F2C25);
  static const Color darkSuccessContainer = Color(0xFF00391D);
  static const Color darkOnSuccessContainer = Color(0xFFA4F4BC);
  static const Color darkErrorContainer = Color(0xFF690007);
  static const Color darkOnErrorContainer = Color(0xFFFFDAD6);
}
