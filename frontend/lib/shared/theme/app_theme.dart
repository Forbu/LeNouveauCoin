import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

/// The single source of truth for the app's visual identity.
/// Source: `threadweave-DESIGN.md` — editorial / forum dialect.
///
/// Key signatures:
/// - **Crimson Pro** (serif) for display + titles — literary, editorial
/// - **Inter** (sans) for body, labels, UI — clean, readable
/// - Warm cream page canvas, pure white cards
/// - **Indigo** (`#4338CA`) as the single primary action color
/// - Amber / teal used only for status accents (pinned, resolved…)
/// - Generous whitespace: 880px editorial column, 1120px wide column
/// - Subtle warm-gray 1px borders, soft shadows on raised surfaces
class AppTheme {
  AppTheme._();

  // ── Typography tokens ────────────────────────────────────────

  /// Display — Crimson Pro (serif, 500–600). Hero / page titles.
  static TextStyle _serif(
    double size,
    FontWeight weight, {
    double? height,
    double? letterSpacing,
    Color? color,
  }) {
    return GoogleFonts.crimsonPro(
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing ?? -0.01,
      color: color ?? AppColors.ink,
    );
  }

  /// Body / UI — Inter (sans, 400–500).
  static TextStyle _sans(
    double size,
    FontWeight weight, {
    double? height,
    double? letterSpacing,
    Color? color,
    TextDecoration? decoration,
  }) {
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing ?? 0,
      decoration: decoration,
      color: color ?? AppColors.ink,
    );
  }

  // Display (serif)
  static final displayXl =
      _serif(64, FontWeight.w600, height: 1.05, letterSpacing: -0.02);
  static final displayLg =
      _serif(48, FontWeight.w600, height: 1.1, letterSpacing: -0.02);
  static final displayMd =
      _serif(36, FontWeight.w600, height: 1.15, letterSpacing: -0.015);
  static final displaySm =
      _serif(26, FontWeight.w600, height: 1.25, letterSpacing: -0.01);

  // Title (serif for prominent, sans for UI)
  static final titleLgSerif =
      _serif(20, FontWeight.w600, height: 1.3, letterSpacing: -0.005);
  static final titleMd = _sans(16, FontWeight.w500, height: 1.4, letterSpacing: -0.005);
  static final titleSm = _sans(14, FontWeight.w500, height: 1.4);

  // Body (sans 400)
  static final bodyLg = _sans(16, FontWeight.w400, height: 1.6, color: AppColors.body);
  static final bodyMd = _sans(15, FontWeight.w400, height: 1.6, color: AppColors.body);
  static final bodySm = _sans(13, FontWeight.w400, height: 1.5, color: AppColors.muted);

  // Caption
  static final caption = _sans(12, FontWeight.w400, height: 1.4, color: AppColors.muted);

  // Section label — UPPERCASE, indigo, tracked
  static final labelSection = _sans(
    11,
    FontWeight.w600,
    height: 1.3,
    letterSpacing: 0.12 * 11,
    color: AppColors.primary,
  );
  static final labelSectionMuted = _sans(
    11,
    FontWeight.w600,
    height: 1.3,
    letterSpacing: 0.12 * 11,
    color: AppColors.muted,
  );

  // Button (sans 500)
  static final button = _sans(14, FontWeight.w500, height: 1.0, letterSpacing: 0.2);

  // Numbers (slight serif, large for prices)
  static final numberLg = _serif(28, FontWeight.w500, height: 1.0, letterSpacing: -0.01);
  static final numberMd = _serif(18, FontWeight.w500, height: 1.0, letterSpacing: -0.005);

  // ── Material 3 light theme ────────────────────────────────────
  static ThemeData light() {
    final scheme = const ColorScheme.light(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      secondary: AppColors.amber,
      onSecondary: AppColors.onPrimary,
      tertiary: AppColors.teal,
      onTertiary: AppColors.onPrimary,
      surface: AppColors.bgSurface,
      onSurface: AppColors.ink,
      surfaceContainerHighest: AppColors.bgTint,
      error: AppColors.error,
      onError: AppColors.onPrimary,
      outline: AppColors.borderDefault,
      outlineVariant: AppColors.borderSubtle,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.bgPage,
      canvasColor: AppColors.bgPage,
      splashFactory: InkSparkle.splashFactory,
      hoverColor: AppColors.bgTint,
      highlightColor: AppColors.primarySoft,
      dividerColor: AppColors.borderSubtle,
      dividerTheme: const DividerThemeData(
        color: AppColors.borderSubtle,
        thickness: 1,
        space: 1,
      ),
      iconTheme: const IconThemeData(color: AppColors.ink, size: 18),
      primaryIconTheme: const IconThemeData(color: AppColors.onPrimary, size: 18),

      // Typography
      textTheme: TextTheme(
        displayLarge: displayXl,
        displayMedium: displayLg,
        displaySmall: displayMd,
        headlineLarge: displayLg,
        headlineMedium: displaySm,
        headlineSmall: titleLgSerif,
        titleLarge: titleLgSerif,
        titleMedium: titleMd,
        titleSmall: titleSm,
        bodyLarge: bodyLg,
        bodyMedium: bodyMd,
        bodySmall: bodySm,
        labelLarge: button,
        labelMedium: labelSection,
        labelSmall: labelSection,
      ),

      // AppBar — slim, white, subtle bottom border
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.bgSurface,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: titleMd,
        toolbarHeight: 64,
        shape: const Border(
          bottom: BorderSide(color: AppColors.borderSubtle, width: 1),
        ),
        iconTheme: const IconThemeData(color: AppColors.ink, size: 18),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),

      // Primary button — indigo, rounded
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) {
              if (states.contains(WidgetState.disabled)) return AppColors.bgTint;
              if (states.contains(WidgetState.pressed)) return AppColors.primaryActive;
              if (states.contains(WidgetState.hovered)) return AppColors.primaryHover;
              return AppColors.primary;
            },
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? AppColors.mutedSoft
                : AppColors.onPrimary,
          ),
          textStyle: WidgetStatePropertyAll(button),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          ),
          minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
          maximumSize: const WidgetStatePropertyAll(Size(double.infinity, 48)),
          elevation: const WidgetStatePropertyAll(0),
        ),
      ),

      // Text button — uppercase, indigo
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.hovered)
                ? AppColors.primaryHover
                : AppColors.primary,
          ),
          textStyle: WidgetStatePropertyAll(labelSection),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
      ),

      // Outlined button — secondary
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: const WidgetStatePropertyAll(AppColors.bgSurface),
          foregroundColor: const WidgetStatePropertyAll(AppColors.ink),
          textStyle: WidgetStatePropertyAll(button),
          side: const WidgetStatePropertyAll(
            BorderSide(color: AppColors.borderDefault, width: 1),
          ),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          ),
          minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
        ),
      ),

      // Text fields — white surface, subtle border, focus → indigo
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bgSurface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: bodyMd.copyWith(color: AppColors.mutedSoft),
        labelStyle: bodyMd.copyWith(color: AppColors.muted),
        floatingLabelStyle: bodyMd.copyWith(color: AppColors.primary),
        helperStyle: caption,
        errorStyle: caption.copyWith(color: AppColors.error),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.borderDefault, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.borderDefault, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),

      // Card — white surface, soft border + very subtle shadow
      cardTheme: CardThemeData(
        color: AppColors.bgSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: AppColors.borderSubtle, width: 1),
          borderRadius: BorderRadius.circular(14),
        ),
      ),

      // Chip — used for category filter pills
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.bgSurface,
        selectedColor: AppColors.primary,
        labelStyle: bodySm.copyWith(color: AppColors.ink),
        secondaryLabelStyle: bodySm.copyWith(color: AppColors.onPrimary),
        side: const BorderSide(color: AppColors.borderDefault, width: 1),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(9999)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        showCheckmark: false,
      ),

      // Snackbar
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.ink,
        contentTextStyle: bodySm.copyWith(color: AppColors.onDark),
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        actionTextColor: AppColors.onDark,
      ),

      visualDensity: VisualDensity.standard,
    );
  }
}
