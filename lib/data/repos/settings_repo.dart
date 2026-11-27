import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../db/app_database.dart';

/// App-wide preferences, kept in the database so they survive alongside the
/// library rather than in a separate prefs file.
class SettingsRepo {
  SettingsRepo(this._db);

  final AppDatabase _db;

  static const _keyDelayMs = 'download.delayMs';
  static const _keyChaptersPerVolume = 'pdf.chaptersPerVolume';
  static const _keyFontSize = 'pdf.fontSize';
  static const _keyPageFormat = 'pdf.pageFormat';
  static const _keyAutoBuild = 'pdf.autoBuild';
  static const _keyMaxAttempts = 'download.maxAttempts';
  static const _keyThemeMode = 'ui.themeMode';
  static const _keyReaderTheme = 'reader.theme';
  static const _keyAdblock = 'browser.adblock';
  static const _keyDarkenSites = 'browser.darkenSites';
  static const _keySiteThemes = 'browser.siteThemes';

  /// Three seconds of idle time between one chapter finishing and the next
  /// request going out. Both sites sit behind Cloudflare and a tight loop is
  /// what turns a working downloader into a blocked IP.
  static const defaultDelayMs = 3000;
  static const minDelayMs = 1000;

  final Map<String, String> _cache = {};

  Future<void> load() async {
    for (final row in await _db.select(_db.settings).get()) {
      _cache[row.key] = row.value;
    }
  }

  Future<void> _put(String key, String value) async {
    _cache[key] = value;
    await _db
        .into(_db.settings)
        .insertOnConflictUpdate(SettingRow(key: key, value: value));
  }

  int _int(String key, int fallback) =>
      int.tryParse(_cache[key] ?? '') ?? fallback;

  bool _bool(String key, bool fallback) => switch (_cache[key]) {
        'true' => true,
        'false' => false,
        _ => fallback,
      };

  /// Politeness gap between chapter fetches. Clamped so a user cannot set it
  /// low enough to get themselves blocked in one session.
  int get delayMs => _int(_keyDelayMs, defaultDelayMs);
  Future<void> setDelayMs(int value) => _put(
        _keyDelayMs,
        (value < minDelayMs ? minDelayMs : value).toString(),
      );

  int get chaptersPerVolume => _int(_keyChaptersPerVolume, 50);
  Future<void> setChaptersPerVolume(int value) =>
      _put(_keyChaptersPerVolume, value.clamp(1, 500).toString());

  double get fontSize => double.tryParse(_cache[_keyFontSize] ?? '') ?? 11.5;
  Future<void> setFontSize(double value) =>
      _put(_keyFontSize, value.clamp(8, 20).toString());

  /// `a4`, `letter` or `a5`. A5 suits phone reading; A4 suits printing.
  String get pageFormat => _cache[_keyPageFormat] ?? 'a5';
  Future<void> setPageFormat(String value) => _put(_keyPageFormat, value);

  bool get autoBuildPdf => _bool(_keyAutoBuild, true);
  Future<void> setAutoBuildPdf(bool value) =>
      _put(_keyAutoBuild, value.toString());

  /// How many times to retry one chapter before marking it failed and moving
  /// on. Failing the whole job over one bad page is worse than skipping it.
  int get maxAttempts => _int(_keyMaxAttempts, 3);
  Future<void> setMaxAttempts(int value) =>
      _put(_keyMaxAttempts, value.clamp(1, 10).toString());

  /// `system`, `light` or `dark`.
  ///
  /// Dark by default on every platform rather than following the OS. This is a
  /// reading tool: most of its use is long sessions of body text, often at
  /// night, and a light chrome around a dark page is the worst of both. The
  /// setting still offers `system` and `light` for anyone who disagrees.
  String get themeMode => _cache[_keyThemeMode] ?? 'dark';
  Future<void> setThemeMode(String value) => _put(_keyThemeMode, value);

  /// `paper`, `sepia` or `night`. Kept apart from [themeMode]: the page tint
  /// is a reading preference, and wanting a dark app is not the same as
  /// wanting an inverted page.
  String get readerTheme => _cache[_keyReaderTheme] ?? 'night';
  Future<void> setReaderTheme(String value) => _put(_keyReaderTheme, value);

  /// Ad blocker state (on or off, lists, paused sites, counts) as JSON,
  /// owned by `AdblockService`.
  String? get adblockState => _cache[_keyAdblock];
  Future<void> setAdblockState(String json) => _put(_keyAdblock, json);

  /// Darken sites that have no dark theme of their own. On by default: the
  /// app is dark, so a white page in the browser tab is the exception.
  bool get darkenSites => _bool(_keyDarkenSites, true);
  Future<void> setDarkenSites(bool value) async {
    await _put(_keyDarkenSites, value.toString());
    darkenSitesChanged.value = value;
  }

  /// Lets the browser tab, which stays alive in the background, rebuild its
  /// view when [darkenSites] changes.
  late final darkenSitesChanged = ValueNotifier<bool>(darkenSites);

  /// Dark or light chosen per site with the browser's toolbar button, as
  /// `{site: 'dark' | 'light'}`.
  Map<String, String> get siteThemes {
    try {
      final raw = _cache[_keySiteThemes];
      if (raw == null) return const {};
      return (jsonDecode(raw) as Map).map((k, v) => MapEntry('$k', '$v'));
    } catch (_) {
      return const {};
    }
  }

  Future<void> setSiteTheme(String site, String mode) async {
    final next = {...siteThemes, site: mode};
    await _put(_keySiteThemes, jsonEncode(next));
    siteThemesChanged.value = Object.hashAll(next.entries.map((e) => '${e.key}=${e.value}'));
  }

  /// Bumped when [siteThemes] changes, so the browser can rebuild its view.
  late final siteThemesChanged = ValueNotifier<int>(0);
}
