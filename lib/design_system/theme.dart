import 'package:flutter/material.dart';

import 'tokens.dart';

/// Light-mode `ThemeData`, built from the design tokens.
///
/// Dark mode is **deferred** — see `design/tokens.md` § Dark mode. When
/// it's taken up, surfaces map to a *warm* dark, steel-deep darkens less
/// than surfaces, signals desaturate slightly, and brass stays as-is.
/// Don't try to derive dark from these tokens mechanically.
ThemeData buildLightTheme() {
  final colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: SsColors.steelDeep,
    onPrimary: SsColors.parchment,
    secondary: SsColors.steel,
    onSecondary: SsColors.parchment,
    tertiary: SsColors.brass,
    onTertiary: SsColors.parchment,
    error: SsColors.signalBad,
    onError: SsColors.parchment,
    surface: SsColors.surface,
    onSurface: SsColors.ink,
    surfaceContainerLowest: SsColors.bgApp,
    surfaceContainerLow: SsColors.bgApp2,
    surfaceContainer: SsColors.surface,
    surfaceContainerHigh: SsColors.surface,
    surfaceContainerHighest: SsColors.surface,
    surfaceDim: SsColors.surfaceSunk,
    surfaceTint: SsColors.steel,
    outline: SsColors.hairline2,
    outlineVariant: SsColors.hairline,
  );

  final textTheme = _buildTextTheme();

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: SsColors.bgApp,
    canvasColor: SsColors.bgApp,
    fontFamily: SsFontFamily.ui,
    textTheme: textTheme,
    primaryTextTheme: textTheme,
    appBarTheme: const AppBarTheme(
      backgroundColor: SsColors.bgApp,
      foregroundColor: SsColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
    ),
    cardTheme: CardThemeData(
      color: SsColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SsRadius.card),
        side: const BorderSide(color: SsColors.hairline),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: SsColors.hairline,
      space: 1,
      thickness: 1,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: SsColors.ink,
        foregroundColor: SsColors.parchment,
        textStyle: TextStyle(
          fontSize: SsFontSize.btn,
          fontWeight: FontWeight.w600,
          letterSpacing:
              SsTracking.absoluteFor(SsTracking.tight1, SsFontSize.btn),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SsRadius.card),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: SsColors.ink2,
        textStyle: TextStyle(
          fontSize: SsFontSize.btn,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    iconTheme: const IconThemeData(color: SsColors.ink2, size: 22),
    splashFactory: NoSplash.splashFactory,
    visualDensity: VisualDensity.standard,
  );
}

/// Build the Material `TextTheme` from the Sherpa type scale.
///
/// We map the most common scale entries onto Material's roles. Components
/// that need a specific scale step (`displayLg`, `numLg`, `kicker`) should
/// reach for [SsFontSize] + [SsTracking] directly rather than overloading
/// these roles.
TextTheme _buildTextTheme() {
  TextStyle base(
    double size,
    FontWeight weight, {
    double? trackingEm,
    Color color = SsColors.ink,
    String? family = SsFontFamily.ui,
  }) {
    return TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color,
      fontFamily: family,
      letterSpacing:
          trackingEm != null ? SsTracking.absoluteFor(trackingEm, size) : null,
      height: null,
    );
  }

  return TextTheme(
    // Display = the biggest numeric readouts.
    displayLarge: base(
      SsFontSize.displayLg,
      FontWeight.w600,
      trackingEm: SsTracking.displayLg,
    ),
    displayMedium: base(
      SsFontSize.display,
      FontWeight.w600,
      trackingEm: SsTracking.display,
    ),
    displaySmall: base(
      SsFontSize.numLg,
      FontWeight.w600,
      trackingEm: SsTracking.tight3,
    ),
    // Headlines = top-level screen titles.
    headlineLarge: base(
      SsFontSize.h1Lg,
      FontWeight.w600,
      trackingEm: SsTracking.tight2,
    ),
    headlineMedium: base(
      SsFontSize.h1,
      FontWeight.w600,
      trackingEm: SsTracking.tight2,
    ),
    headlineSmall: base(
      SsFontSize.h2Xl,
      FontWeight.w600,
      trackingEm: SsTracking.tight2,
    ),
    // Titles = card titles, in-content section headlines.
    titleLarge: base(
      SsFontSize.h2Lg,
      FontWeight.w600,
      trackingEm: SsTracking.tight2,
    ),
    titleMedium: base(SsFontSize.h2, FontWeight.w600,
        trackingEm: SsTracking.tight1),
    titleSmall: base(SsFontSize.h3, FontWeight.w600),
    // Body = primary text. `body` (14px) is the workhorse.
    bodyLarge: base(SsFontSize.bodyXl, FontWeight.w400, color: SsColors.ink2),
    bodyMedium: base(SsFontSize.body, FontWeight.w400, color: SsColors.ink2),
    bodySmall: base(SsFontSize.bodySm, FontWeight.w400, color: SsColors.ink2),
    // Labels = uppercase kickers, form labels, pill text.
    labelLarge: base(SsFontSize.btn, FontWeight.w600),
    labelMedium: base(
      SsFontSize.kicker,
      FontWeight.w600,
      trackingEm: SsTracking.kicker,
      color: SsColors.inkMuted,
    ),
    labelSmall: base(
      SsFontSize.label,
      FontWeight.w600,
      trackingEm: SsTracking.kicker,
      color: SsColors.inkMuted,
    ),
  );
}
