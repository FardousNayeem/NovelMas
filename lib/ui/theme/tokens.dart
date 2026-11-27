import 'package:flutter/material.dart';

/// The design tokens for NovelMas.
///
/// The app is a reading tool, so the chrome stays quiet: cool ink neutrals,
/// one warm ember accent that marks what you can act on, and a type scale that
/// carries hierarchy instead of boxes and borders. Surfaces come in three
/// steps only (page, raised, field) so nothing ends up nested.
abstract final class Tone {
  // Light: warm paper rather than pure white, which glares under a lamp.
  static const paper = Color(0xFFF6F4EF);
  static const paperRaised = Color(0xFFFFFFFF);
  static const paperField = Color(0xFFECE9E2);
  static const paperLine = Color(0xFFE2DED5);
  static const ink = Color(0xFF17191E);
  static const inkMuted = Color(0xFF5F6470);

  // Dark: blue-black ink, never pure black, which kills depth and smears on
  // OLED while scrolling.
  static const night = Color(0xFF111317);
  static const nightRaised = Color(0xFF1A1D23);
  static const nightField = Color(0xFF242830);
  static const nightLine = Color(0xFF2B2F37);
  static const nightInk = Color(0xFFECEAE6);
  static const nightInkMuted = Color(0xFF9CA2AD);

  /// The one accent. Ember amber: warm like lamplight on a page, and far
  /// from the stock Material blue and purple.
  static const accent = Color(0xFFB4561B);
  static const accentDark = Color(0xFFF0A852);
  static const onAccent = Color(0xFFFFFFFF);
  static const onAccentDark = Color(0xFF241505);
  static const accentSoft = Color(0xFFFAE4D2);
  static const accentSoftDark = Color(0xFF3A2A17);
  static const onAccentSoft = Color(0xFF4A2106);
  static const onAccentSoftDark = Color(0xFFFFDDB5);

  static const success = Color(0xFF2E7A4E);
  static const successDark = Color(0xFF7CC89B);
  static const danger = Color(0xFFB3382C);
  static const dangerDark = Color(0xFFF2958B);
}

/// Status colours that are not the accent: done, failed, waiting.
///
/// Read them with `StatusColors.of(context)` rather than reaching for
/// `Colors.green`, so both themes stay in one palette.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.success,
    required this.warning,
    required this.danger,
    required this.idle,
  });

  final Color success;
  final Color warning;
  final Color danger;
  final Color idle;

  static StatusColors of(BuildContext context) =>
      Theme.of(context).extension<StatusColors>()!;

  @override
  StatusColors copyWith({
    Color? success,
    Color? warning,
    Color? danger,
    Color? idle,
  }) => StatusColors(
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    idle: idle ?? this.idle,
  );

  @override
  StatusColors lerp(StatusColors? other, double t) {
    if (other == null) return this;
    return StatusColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      idle: Color.lerp(idle, other.idle, t)!,
    );
  }
}

/// A single spacing scale. Every gap in the app comes from here, so vertical
/// rhythm stays consistent across screens.
abstract final class Gap {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const huge = 48.0;
}

/// One corner-radius system: [small] for covers and tags, [control] for
/// buttons and fields, [card] for tiles, [large] for dialogs and sheets.
abstract final class Corner {
  static const small = 6.0;
  static const control = 10.0;
  static const card = 14.0;
  static const large = 20.0;
  static const pill = 999.0;

  static BorderRadius get smallRadius => BorderRadius.circular(small);
  static BorderRadius get controlRadius => BorderRadius.circular(control);
  static BorderRadius get cardRadius => BorderRadius.circular(card);
  static BorderRadius get largeRadius => BorderRadius.circular(large);
}

/// Motion stays low. Only state changes the user caused animate, so nothing
/// competes with the text.
abstract final class Motion {
  static const quick = Duration(milliseconds: 140);
  static const normal = Duration(milliseconds: 220);
  static const curve = Curves.easeOutCubic;
}
