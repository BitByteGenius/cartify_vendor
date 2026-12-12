import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand & Semantic Palette (aligned with Cartify Customer App)
  static const Color primary = Color(0xFF174D35);
  static const Color primaryDark = Color(0xFF103B29);
  static const Color primaryLight = Color(0xFFE0EFE5);
  static const Color secondary = Color(0xFFC69B59);
  static const Color darkNavy = Color(0xFF103B29);
  static const Color accentGreen = Color(0xFF25834D);
  static const Color accentGreenSoft = Color(0xFFE0EFE5);
  static const Color warningOrange = Color(0xFFD99A32);
  static const Color warningOrangeSoft = Color(0xFFFEF3C7);
  static const Color errorRed = Color(0xFFD64545);
  static const Color errorRedSoft = Color(0xFFFEE2E2);
  static const Color discountBadgeBackground = Color(0xFFFCE8E4);
  static const Color discountBadgeText = Color(0xFFC24135);

  // Surfaces & Neutrals
  static const Color background = Color(0xFFF7F6F0);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFEFF2ED);
  static const Color primaryText = Color(0xFF202923);
  static const Color secondaryText = Color(0xFF66716A);
  static const Color border = Color(0xFFE3E8E2);
  static const Color white = Color(0xFFFFFFFF);

  // Shadows
  static final Color shadow = const Color(0xFF202923).withValues(alpha: 0.06);
}
