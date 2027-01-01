import 'package:flutter/material.dart';

import 'tokens.dart';

/// Light and dark themes built from the FigCraft tokens (ADR-0022).
ThemeData simpulTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors = ColorScheme(
    brightness: brightness,
    primary: dark ? WarnaDark.primary : Warna.primary,
    onPrimary: dark ? WarnaDark.onPrimary : Warna.onPrimary,
    primaryContainer: dark
        ? WarnaDark.primaryContainer
        : Warna.primaryContainer,
    onPrimaryContainer: dark
        ? WarnaDark.onPrimaryContainer
        : Warna.onPrimaryContainer,
    secondary: dark ? WarnaDark.primary : Warna.primary,
    onSecondary: dark ? WarnaDark.onPrimary : Warna.onPrimary,
    secondaryContainer: dark ? WarnaDark.surfaceAlt : Warna.surfaceAlt,
    onSecondaryContainer: dark ? WarnaDark.text : Warna.text,
    error: dark ? WarnaDark.danger : Warna.danger,
    onError: dark ? Palet.tinta : Palet.putih,
    surface: dark ? WarnaDark.surface : Warna.surface,
    onSurface: dark ? WarnaDark.text : Warna.text,
    onSurfaceVariant: dark ? WarnaDark.textSub : Warna.textSub,
    outline: dark ? WarnaDark.outline : Warna.outline,
    outlineVariant: dark ? WarnaDark.line : Warna.line,
    // The action on a snackbar, which is light in dark mode and dark in light.
    inversePrimary: dark ? Palet.tinta : Palet.putih,
  );

  // Line heights sit on a 4 px grid; the sizes are those of a phone list, not
  // of a page to read (ADR-0049).
  TextStyle style(double size, double line, FontWeight weight) => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: size,
    height: line / size,
    fontWeight: weight,
    color: colors.onSurface,
  );
  final text = TextTheme(
    headlineLarge: style(28, 36, FontWeight.w700),
    headlineMedium: style(24, 32, FontWeight.w700),
    headlineSmall: style(20, 28, FontWeight.w700),
    titleLarge: style(18, 24, FontWeight.w700),
    titleMedium: style(15, 20, FontWeight.w600),
    titleSmall: style(14, 20, FontWeight.w600),
    bodyLarge: style(15, 20, FontWeight.w400),
    bodyMedium: style(14, 20, FontWeight.w400),
    bodySmall: style(12, 16, FontWeight.w400),
    labelLarge: style(15, 20, FontWeight.w600),
    labelMedium: style(12, 16, FontWeight.w600),
    labelSmall: style(12, 16, FontWeight.w500),
  );

  OutlineInputBorder field(BorderSide side) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: side,
  );

  const buttonSize = Size(88, 52);
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  );
  return ThemeData(
    brightness: brightness,
    colorScheme: colors,
    fontFamily: 'PlusJakartaSans',
    textTheme: text,
    scaffoldBackgroundColor: dark ? WarnaDark.bg : Warna.bg,
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? WarnaDark.bg : Warna.bg,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    // The main action is ink, not amethyst: that is the accent, kept for what
    // is picked, how far something is, and focus (ADR-0033).
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: colors.onSurface,
        foregroundColor: colors.surface,
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: text.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: text.labelLarge,
        foregroundColor: colors.onSurface,
        side: BorderSide(color: colors.outlineVariant),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(44, 44),
        textStyle: text.labelLarge,
        // Amethyst is a fill, never a text colour (ADR-0028).
        foregroundColor: colors.onSurface,
      ),
    ),
    // Material's box is square and grey when it cannot be changed (ADR-0054).
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      side: BorderSide(color: colors.outline, width: 1.5),
      checkColor: WidgetStatePropertyAll(colors.onPrimary),
      fillColor: WidgetStateProperty.resolveWith(
        (states) => !states.contains(WidgetState.selected)
            ? null
            : colors.primary.withValues(
                alpha: states.contains(WidgetState.disabled) ? 0.5 : 1,
              ),
      ),
    ),
    // The bead of the navigation bar; the tick says it without the colour
    // (ADR-0083).
    switchTheme: SwitchThemeData(
      thumbIcon: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? Icon(Icons.check, color: colors.primary)
            : null,
      ),
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? colors.onPrimary
            : colors.onSurfaceVariant,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? colors.primary
            : Colors.transparent,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? Colors.transparent
            : colors.onSurfaceVariant,
      ),
    ),
    // Here, not on each sheet: an open one follows a change of light or dark.
    bottomSheetTheme: BottomSheetThemeData(
      modalBackgroundColor: dark ? WarnaDark.bg : Warna.bg,
      surfaceTintColor: Colors.transparent,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surface,
      floatingLabelStyle: TextStyle(color: colors.onSurface),
      // Flat at rest like the mockup; focus and errors must still be visible.
      border: field(BorderSide.none),
      enabledBorder: field(BorderSide.none),
      focusedBorder: field(BorderSide(color: colors.primary, width: 2)),
      errorBorder: field(BorderSide(color: colors.error)),
      focusedErrorBorder: field(BorderSide(color: colors.error, width: 2)),
    ),
  );
}

/// The muted text under a title before the app itself: Welcome and setup.
TextStyle introBody(ThemeData theme) => theme.textTheme.bodyLarge!.copyWith(
  color: theme.colorScheme.onSurfaceVariant,
  fontSize: 14,
  height: 20 / 14,
);
