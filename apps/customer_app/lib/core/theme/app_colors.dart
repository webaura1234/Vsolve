// feature: core | layer: theme

import 'package:flutter/material.dart';

/// V SOLVE HUB design tokens — all color values live here only.
abstract final class AppColors {
  // Brand — deep purple header (#2E008B family)
  static const Color primary = Color(0xFF3B187F);
  static const Color primaryDark = Color(0xFF2A0F5C);
  static const Color primaryLight = Color(0xFF5A2D9A);
  static const Color headerPurple = Color(0xFF34156E);

  // Gold tagline / logo accent
  static const Color accent = Color(0xFFFFC107);
  static const Color accentLight = Color(0xFFFFF8E1);

  // Surfaces
  static const Color background = Color(0xFFF4F2F8);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFEDE8F5);

  // Text
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Semantic
  static const Color success = Color(0xFF22C55E);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);

  // Service icon foregrounds
  static const Color iconFgPurple = Color(0xFF6B21A8);
  static const Color iconFgGreen = Color(0xFF16A34A);
  static const Color iconFgOrange = Color(0xFFEA580C);
  static const Color iconFgBlue = Color(0xFF2563EB);
  static const Color iconFgRed = Color(0xFFDC2626);
  static const Color iconFgYellow = Color(0xFFCA8A04);
  static const Color iconFgPink = Color(0xFFDB2777);
  static const Color iconFgTeal = Color(0xFF0891B2);

  // Promo card tints
  static const Color promoYellow = Color(0xFFFFF3D6);
  static const Color promoPurple = Color(0xFFF0E6FF);
  static const Color promoGreen = Color(0xFFE3F9ED);

  // Service icon backgrounds
  static const Color iconPurple = Color(0xFFE9D5FF);
  static const Color iconGreen = Color(0xFFD1FAE5);
  static const Color iconOrange = Color(0xFFFFEDD5);
  static const Color iconBlue = Color(0xFFDBEAFE);
  static const Color iconRed = Color(0xFFFEE2E2);
  static const Color iconYellow = Color(0xFFFEF9C3);
  static const Color iconPink = Color(0xFFFCE7F3);
  static const Color iconTeal = Color(0xFFCCFBF1);

  // Skeleton
  static const Color shimmerBase = Color(0xFFE2E8F0);
  static const Color shimmerHighlight = Color(0xFFF8FAFC);

  static const Color border = Color(0xFFE5E7EB);
  static const Color disabled = Color(0xFF9CA3AF);
  static const Color notificationBadge = Color(0xFFEF4444);
  static const Color walletBackground = Color(0xFFFFFFFF);
  static const Color walletText = Color(0xFF3B187F);
  static const Color navInactive = Color(0xFF9CA3AF);
}
