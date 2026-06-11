/// ThreadWeave spacing scale — generous by design.
/// Base unit: 4px. We push the scale up vs the AA version: content
/// breathes more, listings are centered in an 880px editorial column.
class AppSpacing {
  AppSpacing._();
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 40;
  static const double xxl = 64;
  static const double section = 96;

  // ── Layout widths ─────────────────────────────────────────────
  /// Editorial column for listings, search results, post details.
  static const double contentMaxWidth = 880;

  /// Wider column for the top sections (hero, search bars, categories).
  static const double wideMaxWidth = 1120;

  /// Form max width (login, register, post form).
  static const double formMaxWidth = 480;

  // ── Outer page gutters ───────────────────────────────────────
  static const double pageGutterH = 32; // mobile-friendly but generous
  static const double pageGutterHDesktop = 48;
}

/// Border-radius scale. The site is editorial/spacious: cards are
/// gently rounded (12–16px), pills for badges, full pill for FAB.
class AppRadius {
  AppRadius._();
  static const double none = 0;
  static const double xs = 4;
  static const double sm = 6;
  static const double md = 10;
  static const double lg = 14;
  static const double xl = 20;
  static const double pill = 9999;
  static const double full = 9999;
}
