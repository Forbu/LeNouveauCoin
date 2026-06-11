import 'package:flutter/material.dart';

/// ThreadWeave design system — colors.
/// Source: `threadweave-DESIGN.md`
///
/// Light, warm, editorial: cream page canvas, white cards, indigo as the
/// single primary action color, amber/teal for status accents.
class AppColors {
  AppColors._();

  // ── Surfaces ─────────────────────────────────────────────────
  /// Page canvas — warm off-white (cream).
  static const Color bgPage = Color(0xFFFAFAF9);

  /// Raised surfaces — pure white cards, forms, sheets.
  static const Color bgSurface = Color(0xFFFFFFFF);

  /// Subtle elevated surface (menu, popover) — slightly cooler white.
  static const Color bgElevated = Color(0xFFFFFBF7);

  /// Hover / selected row tint.
  static const Color bgTint = Color(0xFFF5F5F4);

  // ── Borders ──────────────────────────────────────────────────
  static const Color borderSubtle = Color(0xFFE7E5E4);
  static const Color borderDefault = Color(0xFFD6D3D1);
  static const Color borderStrong = Color(0xFFA8A29E);

  // ── Text ─────────────────────────────────────────────────────
  /// Primary ink — warm near-black, softer than #000.
  static const Color ink = Color(0xFF1C1917);
  static const Color body = Color(0xFF44403C);
  static const Color muted = Color(0xFF78716C);
  static const Color mutedSoft = Color(0xFFA8A29E);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onDark = Color(0xFFF5F5F4);

  // ── Brand: indigo (single primary action color) ──────────────
  static const Color primary = Color(0xFF4338CA);
  static const Color primaryHover = Color(0xFF3730A3);
  static const Color primaryActive = Color(0xFF312E81);
  static const Color primarySoft = Color(0x1A4338CA); // 10% tint
  static const Color primaryGlow = Color(0x334338CA); // 20% glow

  // ── Accent colors (used sparingly for status) ────────────────
  /// Amber — highlights, pinned, premium.
  static const Color amber = Color(0xFFD97706);
  static const Color amberSoft = Color(0x1AD97706);

  /// Teal — resolved, moderator, success-tier-2.
  static const Color teal = Color(0xFF0F766E);
  static const Color tealSoft = Color(0x1A0F766E);

  // ── Semantic ─────────────────────────────────────────────────
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF2563EB);
}
