import 'dart:convert';

import 'package:adblock_plugin_flutter/adblock_plugin_flutter.dart';

import '../data/repos/settings_repo.dart';

/// Keeps the ad blocker's state in the app settings table, next to every
/// other preference, instead of a separate JSON file.
class SettingsAdblockStore implements AdblockStore {
  SettingsAdblockStore(this._settings);

  final SettingsRepo _settings;

  @override
  Future<Map<String, Object?>?> read() async {
    final text = _settings.adblockState;
    if (text == null || text.isEmpty) return null;
    try {
      final json = jsonDecode(text);
      return json is Map ? json.cast<String, Object?>() : null;
    } on FormatException {
      // A damaged value means defaults, not a failed start.
      return null;
    }
  }

  @override
  Future<void> write(Map<String, Object?> state) =>
      _settings.setAdblockState(jsonEncode(state));
}
