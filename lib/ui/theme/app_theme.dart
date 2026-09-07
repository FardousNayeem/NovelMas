import 'package:flutter/material.dart';

import 'tokens.dart';

/// Builds the light and dark themes from the tokens.
///
/// The type scale is the main lever here. Stock Material sizes are tuned for
/// generic product UI; a library of long titles needs tighter display sizes,
/// a genuinely readable body size, and muted secondary text that stays legible
/// without shouting.
abstract final class AppTheme {
  /// Bundled with the app for PDF rendering, so the UI reuses it rather than
  /// shipping a second family. The craft here is in the scale and colour, not
  /// in picking a fashionable typeface — and a reading tool's chrome should be
  /// quiet anyway.
  static const _family = 'NotoSans';

  static ThemeData light() => _build(
        brightness: Brightness.light,
        background: Tone.paper,
        raised: Tone.paperRaised,
        sunken: Tone.paperSunken,
        line: Tone.paperLine,
        ink: Tone.ink,
        inkMuted: Tone.inkMuted,
        accent: Tone.accent,
        danger: Tone.danger,
      );

  static ThemeData dark() => _build(
        brightness: Brightness.dark,
        background: Tone.night,
        raised: Tone.nightRaised,
        sunken: Tone.nightSunken,
        line: Tone.nightLine,
        ink: Tone.nightInk,
        inkMuted: Tone.nightInkMuted,
        accent: Tone.accentDark,
        danger: Tone.dangerDark,
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color raised,
    required Color sunken,
    required Color line,
    required Color ink,
    required Color inkMuted,
    required Color accent,
    required Color danger,
  }) {
    final isDark = brightness == Brightness.dark;
    final onAccent = isDark ? Tone.night : Colors.white;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: accent,
      onPrimary: onAccent,
      primaryContainer: isDark ? const Color(0xFF25382C) : const Color(0xFFDFEAE1),
      onPrimaryContainer: isDark ? Tone.nightInk : const Color(0xFF1B2E21),
      secondary: inkMuted,
      onSecondary: background,
      secondaryContainer: sunken,
      onSecondaryContainer: ink,
      tertiary: isDark ? Tone.cautionDark : Tone.caution,
      onTertiary: onAccent,
      tertiaryContainer: isDark ? const Color(0xFF3A3020) : const Color(0xFFF3E9D4),
      onTertiaryContainer: isDark ? Tone.nightInk : const Color(0xFF3A2E14),
      error: danger,
      onError: onAccent,
      errorContainer: isDark ? const Color(0xFF3B211E) : const Color(0xFFF6E1DE),
      onErrorContainer: isDark ? Tone.nightInk : const Color(0xFF41190F),
      surface: background,
      onSurface: ink,
      onSurfaceVariant: inkMuted,
      surfaceContainerLowest: background,
      surfaceContainerLow: background,
      surfaceContainer: sunken,
      surfaceContainerHigh: sunken,
      surfaceContainerHighest: sunken,
      outline: line,
      outlineVariant: line,
      inverseSurface: ink,
      onInverseSurface: background,
      inversePrimary: accent,
      shadow: Colors.black,
      scrim: Colors.black,
    );

    final text = _typography(ink, inkMuted);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      fontFamily: _family,
      textTheme: text,
      splashFactory: InkSparkle.splashFactory,

      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),

      // Cards earn their elevation or do not appear. Most grouping in this app
      // is done with spacing and hairlines instead.
      cardTheme: CardThemeData(
        color: raised,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: Corner.cardRadius,
          side: BorderSide(color: line),
        ),
      ),

      dividerTheme: DividerThemeData(
        color: line,
        thickness: 1,
        space: 1,
      ),

      listTileTheme: ListTileThemeData(
        iconColor: inkMuted,
        textColor: ink,
        titleTextStyle: text.bodyLarge,
        subtitleTextStyle: text.bodySmall,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Gap.lg,
          vertical: Gap.xs,
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: onAccent,
          padding: const EdgeInsets.symmetric(
            horizontal: Gap.xl,
            vertical: Gap.md + 2,
          ),
          shape: RoundedRectangleBorder(borderRadius: Corner.smallRadius),
          textStyle: text.labelLarge,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: BorderSide(color: line),
          padding: const EdgeInsets.symmetric(
            horizontal: Gap.lg,
            vertical: Gap.md,
          ),
          shape: RoundedRectangleBorder(borderRadius: Corner.smallRadius),
          textStyle: text.labelLarge,
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          textStyle: text.labelLarge,
        ),
      ),

      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: inkMuted),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: sunken,
        // Helper and hint text stay above WCAG AA against the filled field
        // rather than fading into it.
        hintStyle: text.bodyMedium?.copyWith(color: inkMuted),
        helperStyle: text.bodySmall,
        labelStyle: text.bodyMedium?.copyWith(color: inkMuted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Gap.lg,
          vertical: Gap.md + 2,
        ),
        border: OutlineInputBorder(
          borderRadius: Corner.smallRadius,
          borderSide: BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: Corner.smallRadius,
          borderSide: BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: Corner.smallRadius,
          borderSide: BorderSide(color: accent, width: 1.6),
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
        height: 64,
        labelTextStyle: WidgetStatePropertyAll(text.labelSmall),
      ),

      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: background,
        indicatorColor: scheme.primaryContainer,
        selectedIconTheme: IconThemeData(color: scheme.onPrimaryContainer),
        unselectedIconTheme: IconThemeData(color: inkMuted),
        selectedLabelTextStyle: text.labelSmall?.copyWith(color: ink),
        unselectedLabelTextStyle: text.labelSmall,
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accent,
        linearTrackColor: sunken,
        linearMinHeight: 3,
      ),

      sliderTheme: SliderThemeData(
        activeTrackColor: accent,
        inactiveTrackColor: sunken,
        thumbColor: accent,
        overlayColor: accent.withValues(alpha: 0.12),
        trackHeight: 3,
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: text.bodyMedium?.copyWith(color: background),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: Corner.smallRadius),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: raised,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: Corner.largeRadius),
        titleTextStyle: text.titleLarge,
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: raised,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(Corner.large),
          ),
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: sunken,
        side: BorderSide(color: line),
        labelStyle: text.labelSmall,
        shape: RoundedRectangleBorder(borderRadius: Corner.smallRadius),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? onAccent : raised,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? accent : sunken,
        ),
      ),
    );
  }

  /// Tighter tracking on display sizes, a comfortable 1.5 line height on body
  /// copy, and secondary text that is muted but still passes AA.
  ///
  /// Every style names the family explicitly. `ThemeData.fontFamily` is applied
  /// to `textTheme` only — component themes that are handed a `TextStyle`
  /// directly (app bar titles, button labels, chip labels) never see it, and
  /// would otherwise render in the platform font while body copy used Noto.
  static TextTheme _typography(Color ink, Color muted) => _applyFamily(
        TextTheme(
        displaySmall: TextStyle(
          fontSize: 30,
          height: 1.15,
          letterSpacing: -0.6,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          height: 1.2,
          letterSpacing: -0.4,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
        headlineSmall: TextStyle(
          fontSize: 20,
          height: 1.25,
          letterSpacing: -0.3,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
        titleLarge: TextStyle(
          fontSize: 17,
          height: 1.3,
          letterSpacing: -0.2,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
        titleMedium: TextStyle(
          fontSize: 15,
          height: 1.35,
          letterSpacing: -0.1,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          height: 1.45,
          color: ink,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          height: 1.5,
          color: ink,
        ),
        bodySmall: TextStyle(
          fontSize: 13,
          height: 1.45,
          color: muted,
        ),
        labelLarge: const TextStyle(
          fontSize: 14,
          height: 1.2,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
        labelMedium: TextStyle(
          fontSize: 12.5,
          height: 1.2,
          fontWeight: FontWeight.w500,
          color: muted,
        ),
          labelSmall: TextStyle(
            fontSize: 12,
            height: 1.25,
            fontWeight: FontWeight.w500,
            color: muted,
          ),
        ),
      );

  static TextTheme _applyFamily(TextTheme base) =>
      base.apply(fontFamily: _family);
}
