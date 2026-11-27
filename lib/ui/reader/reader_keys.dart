import 'package:flutter/services.dart';

/// The page a key press should land on, or null when the key is not a
/// paging key or the page would not change.
///
/// Arrow keys, Page Up and Page Down and the space bar step one page. Home
/// and End jump to the first and last page.
int? pageForKey(
  LogicalKeyboardKey key, {
  required int current,
  required int count,
}) {
  if (count < 1) return null;
  final target = switch (key) {
    LogicalKeyboardKey.arrowRight ||
    LogicalKeyboardKey.arrowDown ||
    LogicalKeyboardKey.pageDown ||
    LogicalKeyboardKey.space => current + 1,
    LogicalKeyboardKey.arrowLeft ||
    LogicalKeyboardKey.arrowUp ||
    LogicalKeyboardKey.pageUp => current - 1,
    LogicalKeyboardKey.home => 1,
    LogicalKeyboardKey.end => count,
    _ => null,
  };
  if (target == null) return null;
  final clamped = target.clamp(1, count);
  return clamped == current ? null : clamped;
}
