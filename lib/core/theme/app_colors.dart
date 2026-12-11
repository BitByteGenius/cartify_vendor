import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand & Semantic Palette
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryLight = Color(0xFFDBEAFE);
  static const Color darkNavy = Color(0xFF0F172A);
  static const Color accentGreen = Color(0xFF10B981);
  static const Color accentGreenSoft = Color(0xFFD1FAE5);
  static const Color warningOrange = Color(0xFFF59E0B);
  static const Color warningOrangeSoft = Color(0xFFFEF3C7);
  static const Color errorRed = Color(0xFFEF4444);
  static const Color errorRedSoft = Color(0xFFFEE2E2);

  // Surfaces & Neutrals
  static const Color background = Color(0xFFF8FAFC);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF1F5F9);
  static const Color primaryText = Color(0xFF111827);
  static const Color secondaryText = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);
  static const Color white = Color(0xFFFFFFFF);

  // Shadows
  static final Color shadow = const Color(0xFF0F172A).withValues(alpha: 0.05);
}
