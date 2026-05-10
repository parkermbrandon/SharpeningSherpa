import 'package:flutter/material.dart';

/// Design tokens for Sharpening Sherpa.
///
/// Source of truth: `design/tokens.css` + `design/tailwind.config.js`.
/// Names preserve the CSS/Tailwind semantics in Dart's `lowerCamelCase`
/// convention. When adding values, update both web and Dart sides together
/// — this file is intentionally not a derivation.
class SsColors {
  SsColors._();

  // Surfaces — warm parchment family.
  static const Color bgCanvas = Color(0xFFECE6D9);
  static const Color bgApp = Color(0xFFF6F2EA);
  static const Color bgApp2 = Color(0xFFEFEAE0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSunk = Color(0xFFF2EEE5);

  /// Tab-bar background — parchment with translucency.
  static const Color appGlass = Color(0xEBF6F2EA); // rgba(246,242,234,0.92)

  // Parchment (inverse — used as foreground on steel-deep cards).
  static const Color parchment = Color(0xFFF4EFE5);
  static const Color parchment85 = Color(0xD9F4EFE5);
  static const Color parchment70 = Color(0xB3F4EFE5);
  static const Color parchment65 = Color(0xA6F4EFE5);
  static const Color parchment60 = Color(0x99F4EFE5);
  static const Color parchment55 = Color(0x8CF4EFE5);
  static const Color parchment16 = Color(0x29F4EFE5);

  // Ink — text and borders.
  static const Color ink = Color(0xFF1B1E22);
  static const Color ink2 = Color(0xFF2C3036);
  static const Color inkMuted = Color(0xFF6B6962);
  static const Color inkSoft = Color(0xFF98948B);

  static const Color hairline = Color(0x141B1E22); // 8% ink
  static const Color hairline2 = Color(0x241B1E22); // 14% ink

  // Numbered ink alphas — fillers for backgrounds and glows.
  static const Color ink04 = Color(0x0A1B1E22);
  static const Color ink05 = Color(0x0D1B1E22);
  static const Color ink06 = Color(0x0F1B1E22);
  static const Color ink07 = Color(0x121B1E22);
  static const Color ink10 = Color(0x1A1B1E22);
  static const Color ink18 = Color(0x2E1B1E22);
  static const Color ink20 = Color(0x331B1E22);
  static const Color ink30 = Color(0x4D1B1E22);
  static const Color ink42 = Color(0x6B1B1E22);
  static const Color ink55 = Color(0x8C1B1E22);

  // Steel — primary data accent.
  static const Color steel = Color(0xFF426E8A);
  static const Color steelDeep = Color(0xFF2B4D63);
  static const Color steelDarker = Color(0xFF1F3B4F);
  static const Color steelTint = Color(0xFFE1EBF1);

  // Brass — craft moment, used sparingly.
  static const Color brass = Color(0xFFA6822C);
  static const Color brassTint = Color(0xFFF1E9D2);
  static const Color brassTintRing = Color(0x2EA6822C); // 18%
  static const Color brassInk = Color(0xFF5E4914);
  static const Color brassInkSoft = Color(0xFF7A6326);

  // Signal — good / warn / bad.
  static const Color signalGood = Color(0xFF5E8F66);
  static const Color signalGoodTint = Color(0xFFDCE8DC);
  static const Color goodTint40 = Color(0x665E8F66);
  static const Color goodTint22 = Color(0x385E8F66);
  static const Color goodHalo = Color(0x295E8F66); // 16%
  static const Color goodGlow = Color(0x8C5E8F66); // 55%

  static const Color signalWarn = Color(0xFFC58A2D);
  static const Color warnTint = Color(0x24C58A2D); // 14%

  static const Color signalBad = Color(0xFFB65447);
  static const Color badTint32 = Color(0x52B65447);
  static const Color badGlow = Color(0x8CB65447); // 55%
}

/// Type scale — every numeric size used in the app gets a name.
/// Don't introduce arbitrary sizes; drop a step instead.
class SsFontSize {
  SsFontSize._();

  static const double meta = 9;
  static const double meta2 = 9.5;
  static const double metaLg = 10;
  static const double kickerSm = 10.5;
  static const double label = 11;
  static const double kicker = 11.5;
  static const double caption = 12;
  static const double tab = 12.5;
  static const double bodySm = 13;
  static const double body2 = 13.5;
  static const double body = 14;
  static const double btn = 14.5;
  static const double bodyLg = 15;
  static const double bodyXl = 16;
  static const double h3 = 17;
  static const double h2 = 22;
  static const double h2Lg = 24;
  static const double h2Xl = 26;
  static const double numMd = 28;
  static const double h1 = 30;
  static const double h1Lg = 36;
  static const double numLg = 48;
  static const double display = 56;
  static const double num2xl = 64;
  static const double displayLg = 78;
}

/// Letter-spacing tokens. Values are em multipliers — multiply by font
/// size to get the Dart `letterSpacing` (px) value, or use
/// [SsTracking.absoluteFor].
class SsTracking {
  SsTracking._();

  // Uppercase kicker tracking (em).
  static const double kicker = 0.10;
  static const double kickerTight = 0.07;
  static const double kickerWide = 0.13;
  static const double kickerXl = 0.16;

  // Negative tracking for headlines and display numerals (em).
  static const double tight1 = -0.015;
  static const double tight2 = -0.025;
  static const double tight3 = -0.04;
  static const double display = -0.04;
  static const double displayLg = -0.06;

  /// Convert an em-tracking token to Flutter's px-based `letterSpacing`
  /// for a given [fontSize].
  static double absoluteFor(double em, double fontSize) => em * fontSize;
}

/// Custom spacing values that fill gaps in Tailwind's default scale.
/// All other spacing follows the standard 4-pixel rhythm; reach for
/// `4`, `8`, `12`, `16`, `24` etc. directly.
class SsSpacing {
  SsSpacing._();

  /// Standard left/right gutter on cards.
  static const double s4_5 = 18;

  /// Standard left/right gutter on screen content. Section kickers, headlines.
  static const double s5_5 = 22;

  /// Avatar / device-icon size.
  static const double s13 = 52;

  /// Reserved.
  static const double s14_5 = 58;
}

/// Border-radius tiers. Reach for [card] first; hero cards earn [hero].
class SsRadius {
  SsRadius._();

  static const double tight = 4;
  static const double sm2 = 10;
  static const double md2 = 12;
  static const double lg2 = 14;

  /// Compact card / onboarding promise card.
  static const double xl2 = 16;

  /// Default card radius across the app.
  static const double card = 18;

  /// Hero cards — Home Continue, Add-knife angle hero, Summary score.
  static const double hero = 22;
}

/// Shadow tokens, tuned for parchment.
/// If you need a shadow not on this list, you almost certainly want one
/// of the existing ones with adjusted alpha.
class SsShadow {
  SsShadow._();

  /// Black-ink CTAs at the bottom of every screen.
  static const List<BoxShadow> btn = [
    BoxShadow(
      color: Color(0x2E1B1E22), // rgba(27,30,34,0.18)
      offset: Offset(0, 12),
      blurRadius: 24,
    ),
  ];

  /// Onboarding "Begin" CTA — slightly heavier than [btn].
  static const List<BoxShadow> hero = [
    BoxShadow(
      color: Color(0x331B1E22), // 0.20
      offset: Offset(0, 14),
      blurRadius: 28,
    ),
  ];

  /// Home Continue hero card — steel-tinted drop + faint highlight inset.
  /// Note: Flutter's `BoxShadow` doesn't model an inset highlight; the
  /// drop component is honored here, the highlight is a TODO.
  static const List<BoxShadow> steelCard = [
    BoxShadow(
      color: Color(0x382B4D63), // rgba(43,77,99,0.22)
      offset: Offset(0, 20),
      blurRadius: 36,
    ),
  ];

  /// Parchment "Start" button on the steel-deep card.
  static const List<BoxShadow> onSteelBtn = [
    BoxShadow(
      color: Color(0x2E000000),
      offset: Offset(0, 6),
      blurRadius: 14,
    ),
  ];

  /// Lit bar on Sharpen when in band — 16px green halo.
  static const List<BoxShadow> goodGlow = [
    BoxShadow(color: SsColors.goodGlow, blurRadius: 16, spreadRadius: 0),
  ];

  /// Lit bar on Sharpen when out of band — 16px red halo.
  static const List<BoxShadow> badGlow = [
    BoxShadow(color: SsColors.badGlow, blurRadius: 16, spreadRadius: 0),
  ];

  /// Connection / "active" status dots — 4px green ring.
  static const List<BoxShadow> goodHalo = [
    BoxShadow(color: SsColors.goodHalo, blurRadius: 0, spreadRadius: 4),
  ];

  /// Reserved for milestone moments. Currently unused.
  static const List<BoxShadow> brassHalo = [
    BoxShadow(color: SsColors.brassTintRing, blurRadius: 0, spreadRadius: 4),
  ];

  /// 1px inset border on KnifePhoto placeholders. Modeled with a faint
  /// outer shadow as Flutter's BoxShadow has no `inset` flag.
  static const List<BoxShadow> photoEdge = [
    BoxShadow(color: Color(0x0F1B1E22), blurRadius: 0, spreadRadius: 1),
  ];

  /// Settings toggle thumb.
  static const List<BoxShadow> thumb = [
    BoxShadow(
      color: Color(0x2E000000),
      offset: Offset(0, 1),
      blurRadius: 3,
    ),
  ];
}

/// Background gradients used as mood elements; do not apply to ordinary
/// surfaces.
class SsGradient {
  SsGradient._();

  /// 170° steel-deep gradient — Home hero card, Pairing background,
  /// (visually echoed) Settings device-icon tiles.
  static const LinearGradient steelCard = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [SsColors.steelDeep, SsColors.steelDarker],
  );
}

/// Type families. `Geist` / `Geist Mono` aren't on either OS by default;
/// substitute with the platform recommendations until fonts are bundled.
/// See `design/tokens.md` § Typography.
class SsFontFamily {
  SsFontFamily._();

  /// UI face. iOS substitute: SF Pro. Android substitute: Inter.
  /// Passing `null` lets Flutter pick the platform default.
  static const String? ui = null;

  /// Monospace face — load-bearing for numeric readouts (tabular numerals).
  /// JetBrains Mono is the preferred substitute when Geist Mono isn't bundled.
  static const String? mono = null;

  /// Font features required on numeric readouts: tabular numerals + the
  /// Geist `ss01` stylistic set. `ss01` is preserved for when Geist ships;
  /// substitute fonts will simply ignore it.
  ///
  /// `static final` (not `const`) because [FontFeature.stylisticSet] is
  /// not a const constructor.
  static final List<FontFeature> monoFeatures = <FontFeature>[
    const FontFeature.tabularFigures(),
    FontFeature.stylisticSet(1),
  ];
}

/// Backdrop blur for the tab bar — pair with [SsColors.appGlass].
/// On Android, fall back to a solid `appGlass` color without a blur view.
class SsBlur {
  SsBlur._();

  static const double tab = 14;
}
