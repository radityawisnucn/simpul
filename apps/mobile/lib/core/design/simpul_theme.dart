import 'package:flutter/material.dart';

import 'tokens.g.dart';

/// Not wired into MaterialApp until the owner approves the tokens (ADR-0014).
ThemeData simpulTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final t = dark ? simpulDark : simpulLight;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: t.primary,
    onPrimary: t.onPrimary,
    primaryContainer: t.primaryContainer,
    onPrimaryContainer: t.onPrimaryContainer,
    secondary: t.primary,
    onSecondary: t.onPrimary,
    error: t.overspent,
    onError: t.background,
    errorContainer: t.overspentContainer,
    onErrorContainer: t.onOverspentContainer,
    surface: t.surface,
    onSurface: t.textPrimary,
    onSurfaceVariant: t.textSecondary,
    surfaceContainer: t.surfaceContainer,
    surfaceContainerHighest: t.surfaceContainer,
    outline: t.outline,
    outlineVariant: t.divider,
  );
  // M3 slots mapped to HIG roles (DESIGN.md 4).
  const text = TextTheme(
    headlineMedium: SimpulType.largeTitle,
    headlineSmall: SimpulType.title1,
    titleLarge: SimpulType.title2,
    titleMedium: SimpulType.headline,
    bodyLarge: SimpulType.body,
    bodyMedium: SimpulType.subhead,
    bodySmall: SimpulType.footnote,
    labelLarge: SimpulType.headline,
    labelMedium: SimpulType.callout,
    labelSmall: SimpulType.caption,
  );
  final buttonBase = ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(64, 52)),
    shape: const WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(SimpulRadius.md)),
      ),
    ),
    textStyle: const WidgetStatePropertyAll(SimpulType.headline),
  );
  return ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: t.background,
    dividerColor: t.divider,
    filledButtonTheme: FilledButtonThemeData(
      style: buttonBase.copyWith(
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) =>
              s.contains(WidgetState.disabled) ? t.surfaceContainer : t.primary,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) =>
              s.contains(WidgetState.disabled) ? t.textSecondary : t.onPrimary,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: buttonBase.copyWith(
        side: WidgetStatePropertyAll(BorderSide(color: t.outline)),
        foregroundColor: WidgetStatePropertyAll(t.primary),
        backgroundColor: WidgetStatePropertyAll(t.surface),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: buttonBase),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: t.surface,
      showDragHandle: true,
      dragHandleColor: t.outline,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(SimpulRadius.sheet),
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: t.textPrimary,
      contentTextStyle: SimpulType.subhead.copyWith(color: t.surface),
      actionTextColor: dark ? simpulLight.primary : simpulDark.primary,
    ),
    fontFamily: SimpulType.body.fontFamily,
    textTheme: text.apply(
      bodyColor: t.textPrimary,
      displayColor: t.textPrimary,
    ),
    extensions: [
      SimpulColors(
        tokens: t,
        amplop: dark ? simpulAmplopDark : simpulAmplopLight,
      ),
    ],
  );
}

/// Money states and the curated Amplop colors, which ColorScheme has no slots for.
class SimpulColors extends ThemeExtension<SimpulColors> {
  const SimpulColors({required this.tokens, required this.amplop});

  final SimpulColorTokens tokens;
  final List<Color> amplop;

  @override
  SimpulColors copyWith({SimpulColorTokens? tokens, List<Color>? amplop}) =>
      SimpulColors(
        tokens: tokens ?? this.tokens,
        amplop: amplop ?? this.amplop,
      );

  // shortcut: snaps at the midpoint instead of blending; fine while theme changes are instant.
  @override
  SimpulColors lerp(SimpulColors? other, double t) =>
      other == null || t < 0.5 ? this : other;
}
