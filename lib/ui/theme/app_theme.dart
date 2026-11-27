import 'package:flutter/material.dart';

import 'tokens.dart';

/// Builds the light and dark themes from the tokens.
///
/// Every component is styled here, so a screen never needs a one-off border,
/// colour or radius. The rules: one level of surface (cards are filled, not
/// outlined), fields are filled with no resting border, and the accent only
/// marks things you can act on or that are in progress.
abstract final class AppTheme {
  /// Bundled with the app for PDF rendering, so the UI reuses it rather than
  /// shipping a second family.
  static const _family = 'NotoSans';

  static ThemeData light() => _build(
    brightness: Brightness.light,
    background: Tone.paper,
    raised: Tone.paperRaised,
    field: Tone.paperField,
    line: Tone.paperLine,
    ink: Tone.ink,
    inkMuted: Tone.inkMuted,
    accent: Tone.accent,
    onAccent: Tone.onAccent,
    accentSoft: Tone.accentSoft,
    onAccentSoft: Tone.onAccentSoft,
    success: Tone.success,
    danger: Tone.danger,
  );

  static ThemeData dark() => _build(
    brightness: Brightness.dark,
    background: Tone.night,
    raised: Tone.nightRaised,
    field: Tone.nightField,
    line: Tone.nightLine,
    ink: Tone.nightInk,
    inkMuted: Tone.nightInkMuted,
    accent: Tone.accentDark,
    onAccent: Tone.onAccentDark,
    accentSoft: Tone.accentSoftDark,
    onAccentSoft: Tone.onAccentSoftDark,
    success: Tone.successDark,
    danger: Tone.dangerDark,
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color raised,
    required Color field,
    required Color line,
    required Color ink,
    required Color inkMuted,
    required Color accent,
    required Color onAccent,
    required Color accentSoft,
    required Color onAccentSoft,
    required Color success,
    required Color danger,
  }) {
    final isDark = brightness == Brightness.dark;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: accent,
      onPrimary: onAccent,
      primaryContainer: accentSoft,
      onPrimaryContainer: onAccentSoft,
      secondary: inkMuted,
      onSecondary: background,
      secondaryContainer: field,
      onSecondaryContainer: ink,
      tertiary: success,
      onTertiary: isDark ? Tone.night : Colors.white,
      tertiaryContainer: success.withValues(alpha: isDark ? 0.18 : 0.12),
      onTertiaryContainer: ink,
      error: danger,
      onError: isDark ? Tone.night : Colors.white,
      errorContainer: danger.withValues(alpha: isDark ? 0.18 : 0.10),
      onErrorContainer: ink,
      surface: background,
      onSurface: ink,
      onSurfaceVariant: inkMuted,
      surfaceDim: background,
      surfaceBright: raised,
      surfaceContainerLowest: background,
      surfaceContainerLow: raised,
      surfaceContainer: field,
      surfaceContainerHigh: field,
      surfaceContainerHighest: field,
      outline: line,
      outlineVariant: line,
      inverseSurface: ink,
      onInverseSurface: background,
      inversePrimary: isDark ? Tone.accent : Tone.accentDark,
      shadow: Colors.black,
      scrim: Colors.black,
    );

    final text = _typography(ink, inkMuted);
    final hover = ink.withValues(alpha: isDark ? 0.06 : 0.045);
    final press = ink.withValues(alpha: isDark ? 0.10 : 0.08);

    final controlShape = RoundedRectangleBorder(
      borderRadius: Corner.controlRadius,
    );
    const controlPadding = EdgeInsets.symmetric(
      horizontal: Gap.lg + 2,
      vertical: Gap.md,
    );
    const controlSize = Size(64, 44);

    OutlineInputBorder fieldBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: Corner.controlRadius,
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      fontFamily: _family,
      textTheme: text,
      splashFactory: InkSparkle.splashFactory,
      hoverColor: hover,
      highlightColor: Colors.transparent,
      splashColor: press,
      focusColor: accent.withValues(alpha: 0.14),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      extensions: [
        StatusColors(
          success: success,
          warning: accent,
          danger: danger,
          idle: inkMuted,
        ),
      ],

      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
        },
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: Gap.lg + 4,
        titleTextStyle: text.headlineSmall,
        actionsPadding: const EdgeInsets.only(right: Gap.sm),
      ),

      // Tiles are filled, never outlined. A filled tile on the page reads as
      // one surface, and nothing inside it gets a second border.
      cardTheme: CardThemeData(
        color: raised,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: Corner.cardRadius),
      ),

      dividerTheme: DividerThemeData(color: line, thickness: 1, space: 1),

      listTileTheme: ListTileThemeData(
        iconColor: inkMuted,
        textColor: ink,
        titleTextStyle: text.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
        subtitleTextStyle: text.bodySmall,
        leadingAndTrailingTextStyle: text.labelMedium,
        minVerticalPadding: Gap.md,
        horizontalTitleGap: Gap.lg,
        contentPadding: const EdgeInsets.symmetric(horizontal: Gap.lg + 4),
        shape: RoundedRectangleBorder(borderRadius: Corner.controlRadius),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: onAccent,
          disabledBackgroundColor: field,
          disabledForegroundColor: inkMuted,
          minimumSize: controlSize,
          padding: controlPadding,
          shape: controlShape,
          textStyle: text.labelLarge,
        ),
      ),

      // Secondary buttons are a soft fill rather than an outline, so a row
      // of buttons never looks like a row of boxes.
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          backgroundColor: field,
          side: BorderSide.none,
          minimumSize: controlSize,
          padding: controlPadding,
          shape: controlShape,
          textStyle: text.labelLarge,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          foregroundColor: ink,
          backgroundColor: field,
          elevation: 0,
          minimumSize: controlSize,
          padding: controlPadding,
          shape: controlShape,
          textStyle: text.labelLarge,
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          minimumSize: const Size(48, 40),
          padding: const EdgeInsets.symmetric(horizontal: Gap.md),
          shape: controlShape,
          textStyle: text.labelLarge,
        ),
      ),

      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: inkMuted,
          hoverColor: hover,
          highlightColor: press,
          shape: controlShape,
        ),
      ),

      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          side: WidgetStatePropertyAll(BorderSide(color: line)),
          shape: WidgetStatePropertyAll(controlShape),
          textStyle: WidgetStatePropertyAll(text.labelMedium),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? accentSoft : null,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? onAccentSoft : ink,
          ),
        ),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accent,
        foregroundColor: onAccent,
        elevation: 2,
        focusElevation: 2,
        hoverElevation: 4,
        highlightElevation: 2,
        extendedTextStyle: text.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: Corner.cardRadius),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: field,
        hoverColor: hover,
        isDense: false,
        hintStyle: text.bodyMedium?.copyWith(color: inkMuted),
        helperStyle: text.bodySmall,
        labelStyle: text.bodyMedium?.copyWith(color: inkMuted),
        floatingLabelStyle: text.bodyMedium?.copyWith(color: accent),
        prefixIconColor: inkMuted,
        suffixIconColor: inkMuted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Gap.lg,
          vertical: Gap.md + 2,
        ),
        border: fieldBorder(Colors.transparent),
        enabledBorder: fieldBorder(Colors.transparent),
        disabledBorder: fieldBorder(Colors.transparent),
        focusedBorder: fieldBorder(accent, 1.5),
        errorBorder: fieldBorder(danger),
        focusedErrorBorder: fieldBorder(danger, 1.5),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: raised,
        surfaceTintColor: Colors.transparent,
        indicatorColor: accentSoft,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: Corner.controlRadius,
        ),
        elevation: 0,
        height: 66,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected) ? onAccentSoft : inkMuted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? text.labelSmall?.copyWith(color: ink)
              : text.labelSmall,
        ),
      ),

      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: raised,
        indicatorColor: accentSoft,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: Corner.controlRadius,
        ),
        selectedIconTheme: IconThemeData(color: onAccentSoft),
        unselectedIconTheme: IconThemeData(color: inkMuted),
        selectedLabelTextStyle: text.labelSmall?.copyWith(color: ink),
        unselectedLabelTextStyle: text.labelSmall,
        groupAlignment: -0.9,
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accent,
        linearTrackColor: field,
        circularTrackColor: Colors.transparent,
        linearMinHeight: 4,
        borderRadius: BorderRadius.circular(Corner.pill),
      ),

      sliderTheme: SliderThemeData(
        activeTrackColor: accent,
        inactiveTrackColor: field,
        thumbColor: accent,
        overlayColor: accent.withValues(alpha: 0.12),
        valueIndicatorColor: ink,
        valueIndicatorTextStyle: text.labelMedium?.copyWith(color: background),
        trackHeight: 4,
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: text.bodyMedium?.copyWith(color: background),
        actionTextColor: isDark ? Tone.accent : Tone.accentDark,
        behavior: SnackBarBehavior.floating,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: Corner.controlRadius),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: raised,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: Corner.largeRadius),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium,
        actionsPadding: const EdgeInsets.fromLTRB(
          Gap.xl,
          0,
          Gap.xl,
          Gap.xl - 4,
        ),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: raised,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: raised,
        showDragHandle: true,
        dragHandleColor: line,
        elevation: 6,
        modalElevation: 6,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(Corner.large),
          ),
        ),
      ),

      popupMenuTheme: PopupMenuThemeData(
        color: raised,
        surfaceTintColor: Colors.transparent,
        elevation: 4,
        textStyle: text.bodyMedium,
        labelTextStyle: WidgetStatePropertyAll(text.bodyMedium),
        shape: RoundedRectangleBorder(
          borderRadius: Corner.controlRadius,
          side: BorderSide(color: line),
        ),
      ),

      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(raised),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(4),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: Corner.controlRadius,
              side: BorderSide(color: line),
            ),
          ),
        ),
      ),

      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 500),
        textStyle: text.labelSmall?.copyWith(color: background),
        decoration: BoxDecoration(
          color: ink.withValues(alpha: 0.92),
          borderRadius: Corner.smallRadius,
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: field,
        selectedColor: accentSoft,
        disabledColor: field,
        side: BorderSide.none,
        labelStyle: text.labelMedium?.copyWith(color: ink),
        secondaryLabelStyle: text.labelMedium?.copyWith(color: onAccentSoft),
        checkmarkColor: onAccentSoft,
        iconTheme: IconThemeData(color: inkMuted, size: 16),
        padding: const EdgeInsets.symmetric(horizontal: Gap.sm),
        shape: RoundedRectangleBorder(borderRadius: Corner.smallRadius),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? onAccent : inkMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? accent : field,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? accent : line,
        ),
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? accent : Colors.transparent,
        ),
        checkColor: WidgetStatePropertyAll(onAccent),
        side: BorderSide(color: inkMuted, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),

      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? accent : inkMuted,
        ),
      ),

      scrollbarTheme: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll(6),
        radius: const Radius.circular(Corner.pill),
        thumbColor: WidgetStatePropertyAll(inkMuted.withValues(alpha: 0.35)),
      ),

      tabBarTheme: TabBarThemeData(
        labelColor: ink,
        unselectedLabelColor: inkMuted,
        labelStyle: text.labelLarge,
        unselectedLabelStyle: text.labelLarge,
        indicatorColor: accent,
        dividerColor: line,
        indicatorSize: TabBarIndicatorSize.label,
      ),

      badgeTheme: BadgeThemeData(
        backgroundColor: accent,
        textColor: onAccent,
        textStyle: text.labelSmall,
      ),
    );
  }

  /// Tight tracking on large sizes, a comfortable line height on body copy,
  /// and muted secondary text that still passes AA.
  ///
  /// `ThemeData.fontFamily` reaches `textTheme` only. Component themes that
  /// get a `TextStyle` directly (app bar titles, button labels, chip labels)
  /// never see it, so the family is applied to every style here.
  static TextTheme _typography(Color ink, Color muted) => TextTheme(
    displaySmall: TextStyle(
      fontSize: 32,
      height: 1.12,
      letterSpacing: -0.8,
      fontWeight: FontWeight.w700,
      color: ink,
    ),
    headlineMedium: TextStyle(
      fontSize: 26,
      height: 1.18,
      letterSpacing: -0.6,
      fontWeight: FontWeight.w700,
      color: ink,
    ),
    headlineSmall: TextStyle(
      fontSize: 22,
      height: 1.22,
      letterSpacing: -0.45,
      fontWeight: FontWeight.w700,
      color: ink,
    ),
    titleLarge: TextStyle(
      fontSize: 18,
      height: 1.3,
      letterSpacing: -0.25,
      fontWeight: FontWeight.w600,
      color: ink,
    ),
    titleMedium: TextStyle(
      fontSize: 15.5,
      height: 1.35,
      letterSpacing: -0.15,
      fontWeight: FontWeight.w600,
      color: ink,
    ),
    titleSmall: TextStyle(
      fontSize: 14,
      height: 1.35,
      letterSpacing: -0.05,
      fontWeight: FontWeight.w600,
      color: ink,
    ),
    bodyLarge: TextStyle(fontSize: 15, height: 1.45, color: ink),
    bodyMedium: TextStyle(fontSize: 14, height: 1.5, color: ink),
    bodySmall: TextStyle(fontSize: 13, height: 1.45, color: muted),
    labelLarge: const TextStyle(
      fontSize: 14,
      height: 1.2,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.05,
    ),
    labelMedium: TextStyle(
      fontSize: 12.5,
      height: 1.25,
      fontWeight: FontWeight.w500,
      color: muted,
    ),
    labelSmall: TextStyle(
      fontSize: 11.5,
      height: 1.3,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.15,
      color: muted,
    ),
  ).apply(fontFamily: _family);
}
