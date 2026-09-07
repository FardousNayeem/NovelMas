import 'dart:collection';

import 'package:flutter/foundation.dart';

enum LogLevel { debug, info, warn, error }

class LogEntry {
  LogEntry(this.level, this.tag, this.message, [this.error])
      : time = DateTime.now();

  final DateTime time;
  final LogLevel level;
  final String tag;
  final String message;
  final Object? error;

  @override
  String toString() {
    final t = time.toIso8601String().substring(11, 23);
    final e = error == null ? '' : ' — $error';
    return '$t [${level.name.toUpperCase()}] $tag: $message$e';
  }
}

/// A tiny in-memory ring buffer so the Downloads screen can show why a job
/// stalled without the user having to attach a debugger.
abstract final class Log {
  static const _capacity = 500;
  static final Queue<LogEntry> _entries = Queue<LogEntry>();
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  static List<LogEntry> get entries => _entries.toList(growable: false);

  static void debug(String tag, String message) =>
      _add(LogEntry(LogLevel.debug, tag, message));

  static void info(String tag, String message) =>
      _add(LogEntry(LogLevel.info, tag, message));

  static void warn(String tag, String message, [Object? error]) =>
      _add(LogEntry(LogLevel.warn, tag, message, error));

  static void error(String tag, String message, [Object? error]) =>
      _add(LogEntry(LogLevel.error, tag, message, error));

  static void _add(LogEntry entry) {
    _entries.addLast(entry);
    while (_entries.length > _capacity) {
      _entries.removeFirst();
    }
    if (kDebugMode) debugPrint(entry.toString());
    revision.value++;
  }

  static void clear() {
    _entries.clear();
    revision.value++;
  }
}
