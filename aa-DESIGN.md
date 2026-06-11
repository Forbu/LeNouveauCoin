---
version: alpha
name: artificial-analysis-design-analysis
description: Artificial Analysis (artificialanalysis.ai) — a data-dense, technical, leaderboard-style interface. Dark by default with a warm-near-black canvas, brand purple as the single accent, Suisse Int'l sans throughout, and very subtle hairline borders. Pairs uppercase tracking labels in brand purple with monochrome surfaces, with a "scientific / engineering" feel.
---

colors:
  # Surface
  bg-primary: "#0A0A0B"          # main canvas
  bg-secondary: "#111114"        # raised surfaces (cards, inputs)
  bg-tertiary: "#18181B"         # hover state, slightly raised
  bg-elevated: "#1F1F23"         # modal, sheet

  # Borders
  border-subtle: "#1F1F23"       # hairline 1px
  border-default: "#2A2A2E"      # stronger
  border-strong: "#3F3F46"       # emphasized

  # Text
  ink: "#FAFAFA"                 # primary text, headlines
  body: "#D4D4D8"                # body copy
  muted: "#A1A1AA"               # secondary
  muted-soft: "#71717A"          # tertiary, captions
  on-brand: "#FFFFFF"            # text on purple

  # Brand
  brand: "#8B5CF6"               # violet-500, single primary action color
  brand-hover: "#7C3AED"         # violet-600
  brand-active: "#6D28D9"        # violet-700
  brand-soft: "#8B5CF61A"        # violet @ 10% — tinted backgrounds
  brand-glow: "#8B5CF633"        # violet @ 20% — for focused states

  # Semantic
  success: "#22C55E"
  warning: "#F59E0B"
  error: "#EF4444"
  info: "#3B82F6"

typography:
  display-xl:
    fontFamily: "Suisse Int'l, Inter, system-ui, sans-serif"
    fontSize: 56
    fontWeight: 500
    lineHeight: 1.1
    letterSpacing: -0.02em
  display-lg:
    fontFamily: "Suisse Int'l, Inter, system-ui, sans-serif"
    fontSize: 40
    fontWeight: 500
    lineHeight: 1.15
    letterSpacing: -0.02em
  display-md:
    fontFamily: "Suisse Int'l, Inter, system-ui, sans-serif"
    fontSize: 28
    fontWeight: 500
    lineHeight: 1.2
    letterSpacing: -0.01em
  display-sm:
    fontFamily: "Suisse Int'l, Inter, system-ui, sans-serif"
    fontSize: 22
    fontWeight: 500
    lineHeight: 1.3
    letterSpacing: -0.01em
  title-lg:
    fontFamily: "Suisse Int'l, Inter, system-ui, sans-serif"
    fontSize: 18
    fontWeight: 500
    lineHeight: 1.4
    letterSpacing: -0.005em
  title-md:
    fontFamily: "Suisse Int'l, Inter, system-ui, sans-serif"
    fontSize: 15
    fontWeight: 500
    lineHeight: 1.4
  title-sm:
    fontFamily: "Suisse Int'l, Inter, system-ui, sans-serif"
    fontSize: 13
    fontWeight: 500
    lineHeight: 1.4
  body-md:
    fontFamily: "Suisse Int'l, Inter, system-ui, sans-serif"
    fontSize: 14
    fontWeight: 400
    lineHeight: 1.55
  body-sm:
    fontFamily: "Suisse Int'l, Inter, system-ui, sans-serif"
    fontSize: 13
    fontWeight: 400
    lineHeight: 1.5
  caption:
    fontFamily: "Suisse Int'l, Inter, system-ui, sans-serif"
    fontSize: 12
    fontWeight: 400
    lineHeight: 1.4
  label-uppercase:
    fontFamily: "Suisse Int'l, Inter, system-ui, sans-serif"
    fontSize: 11
    fontWeight: 500
    lineHeight: 1.3
    letterSpacing: 0.08em
    textTransform: uppercase
  button:
    fontFamily: "Suisse Int'l, Inter, system-ui, sans-serif"
    fontSize: 14
    fontWeight: 500
    lineHeight: 1.0
  number-lg:
    fontFamily: "Suisse Int'l, Inter, system-ui, sans-serif"
    fontSize: 24
    fontWeight: 500
    lineHeight: 1.0
    letterSpacing: -0.01em
  number-md:
    fontFamily: "Suisse Int'l, Inter, system-ui, sans-serif"
    fontSize: 15
    fontWeight: 500
    lineHeight: 1.0
    letterSpacing: -0.01em

rounded:
  none: 0px
  xs: 4px
  sm: 6px
  md: 8px
  lg: 12px
  xl: 16px
  pill: 9999px
  full: 9999px

spacing:
  xxs: 4
  xs: 8
  sm: 12
  md: 16
  lg: 24
  xl: 32
  xxl: 48
  section: 64

components:
  top-nav:
    backgroundColor: "{colors.bg-primary}"
    textColor: "{colors.ink}"
    typography: "{typography.body-sm}"
    height: 56
    border: "1px {colors.border-subtle}"
  search-bar:
    backgroundColor: "{colors.bg-secondary}"
    textColor: "{colors.body}"
    typography: "{typography.body-md}"
    rounded: "{rounded.pill}"
    height: 44
    border: "1px {colors.border-subtle}"
  search-bar-focus:
    border: "1px {colors.brand}"
    shadow: "0 0 0 4px {colors.brand-glow}"
  button-primary:
    backgroundColor: "{colors.brand}"
    textColor: "{colors.on-brand}"
    typography: "{typography.button}"
    rounded: "{rounded.md}"
    padding: "10px 18px"
    height: 40
  button-primary-hover:
    backgroundColor: "{colors.brand-hover}"
  button-secondary:
    backgroundColor: "{colors.bg-secondary}"
    textColor: "{colors.ink}"
    typography: "{typography.button}"
    rounded: "{rounded.md}"
    padding: "10px 18px"
    height: 40
    border: "1px {colors.border-default}"
  button-ghost:
    backgroundColor: transparent
    textColor: "{colors.body}"
    typography: "{typography.button}"
    rounded: "{rounded.md}"
    padding: "8px 12px"
  card-default:
    backgroundColor: "{colors.bg-secondary}"
    textColor: "{colors.ink}"
    typography: "{typography.body-md}"
    rounded: "{rounded.lg}"
    padding: "{spacing.md}"
    border: "1px {colors.border-subtle}"
  card-elevated:
    backgroundColor: "{colors.bg-tertiary}"
    border: "1px {colors.border-default}"
    rounded: "{rounded.lg}"
  badge-pill:
    backgroundColor: "{colors.brand}"
    textColor: "{colors.on-brand}"
    typography: "{typography.label-uppercase}"
    rounded: "{rounded.pill}"
    padding: "2px 8px"
  badge-soft:
    backgroundColor: "{colors.brand-soft}"
    textColor: "{colors.brand}"
    typography: "{typography.label-uppercase}"
    rounded: "{rounded.pill}"
    padding: "2px 8px"
  section-label:
    textColor: "{colors.brand}"
    typography: "{typography.label-uppercase}"
  icon-container:
    backgroundColor: "{colors.bg-tertiary}"
    rounded: "{rounded.md}"
    size: 32
  icon-container-hover:
    backgroundColor: "{colors.brand}"
    iconColor: "{colors.on-brand}"
  text-input:
    backgroundColor: "{colors.bg-secondary}"
    textColor: "{colors.ink}"
    placeholderColor: "{colors.muted}"
    typography: "{typography.body-md}"
    rounded: "{rounded.md}"
    padding: "10px 14px"
    height: 40
    border: "1px {colors.border-subtle}"
  text-input-focus:
    border: "1px {colors.brand}"
  divider:
    color: "{colors.border-subtle}"
    thickness: 1
  chat-bar:
    backgroundColor: "{colors.bg-secondary}"
    textColor: "{colors.body}"
    typography: "{typography.body-md}"
    rounded: "{rounded.pill}"
    height: 44
    border: "1px {colors.border-subtle}"
  fab:
    backgroundColor: "{colors.brand}"
    textColor: "{colors.on-brand}"
    rounded: "{rounded.pill}"
    padding: "12px 20px"
    shadow: "0 4px 14px {colors.brand-glow}"

principles:
  - "Dark by default — no light mode toggle in primary UX."
  - "Single accent: brand purple. Never use blue, red, or any other color for primary actions."
  - "Suisse Int'l is the only sans, weight range 400-500. No bold (700) for body."
  - "Section labels are UPPERCASE 11px with 0.08em tracking in brand purple."
  - "All borders are 1px and very subtle (border-subtle). No drop shadows except on FAB."
  - "Icon containers are 8x8 rounded squares on bg-tertiary, hover → brand purple bg + white icon."
  - "Data-density: the site is built for scanning; generous whitespace is the exception, not the rule."
  - "Hover effects use transition-colors over 150-200ms."
  - "Pills (rounded-full) for badges and search/chat bars; rectangles (6-8px) for buttons and cards."
---

## Note on the BMW pivot

This design supersedes `bmw-DESIGN.md` as the active visual language for LeNouveauCoin.
The original BMW reference file is kept for archival purposes. The Flutter theme
(`lib/shared/theme/`) is now built on the tokens above, not the BMW tokens.
