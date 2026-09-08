import 'package:flutter/material.dart';

/// The design tokens for NovelMas.
///
/// The brief is a reading tool, so the interface is built to recede: warm
/// paper-and-ink neutrals, one muted accent, and a type scale that does the
/// hierarchy work instead of raw size. The default Material blue was replaced
/// because it reads as generic app chrome — wrong for something you stare at
/// for two hours at a time.
abstract final class Tone {
  // Light: warm off-white rather than pure white, which glares under a lamp
  // and makes long reading sessions tiring.
  static const paper = Color(0xFFFBFAF7);
  static const paperRaised = Color(0xFFFFFFFF);
  static const paperSunken = Color(0xFFF2F0EA);
  static const paperLine = Color(0xFFE4E1D9);
  static const ink = Color(0xFF1B1815);
  static const inkMuted = Color(0xFF6B6560);

  // Dark: warm near-black, never pure black — that kills depth and smears on
  // OLED while scrolling.
  static const night = Color(0xFF141513);
  static const nightRaised = Color(0xFF1D1F1B);
  static const nightSunken = Color(0xFF0F100E);
  static const nightLine = Color(0xFF2C2F29);
  static const nightInk = Color(0xFFE9E7E1);
  static const nightInkMuted = Color(0xFF9A968E);

  /// One accent, used identically everywhere. Muted forest green: bookish,
  /// calm, and distinct from the stock Material blue.
  static const accent = Color(0xFF3F6B4F);
  static const accentDark = Color(0xFF86B394);

  static const danger = Color(0xFF9B3D33);
  static const dangerDark = Color(0xFFE0928A);
  static const caution = Color(0xFF8A6A2F);
  static const cautionDark = Color(0xFFD9B268);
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

/// One corner-radius system, applied consistently: containers use [card],
/// small chips and covers use [small], interactive pills use [pill].
abstract final class Corner {
  static const small = 6.0;
  static const card = 12.0;
  static const large = 18.0;
  static const pill = 999.0;

  static BorderRadius get smallRadius => BorderRadius.circular(small);
  static BorderRadius get cardRadius => BorderRadius.circular(card);
  static BorderRadius get largeRadius => BorderRadius.circular(large);
}

/// Motion is deliberately low. The only things that animate are state changes
/// the user caused, so nothing competes with the text.
abstract final class Motion {
  static const quick = Duration(milliseconds: 140);
  static const normal = Duration(milliseconds: 220);
  static const curve = Curves.easeOutCubic;
}
