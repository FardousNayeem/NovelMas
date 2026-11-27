import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelmas/ui/reader/reader_keys.dart';

void main() {
  int? press(LogicalKeyboardKey key, int current, [int count = 10]) =>
      pageForKey(key, current: current, count: count);

  test('arrows and page keys step one page', () {
    expect(press(LogicalKeyboardKey.arrowRight, 4), 5);
    expect(press(LogicalKeyboardKey.pageDown, 4), 5);
    expect(press(LogicalKeyboardKey.space, 4), 5);
    expect(press(LogicalKeyboardKey.arrowLeft, 4), 3);
    expect(press(LogicalKeyboardKey.pageUp, 4), 3);
  });

  test('Home and End jump to the ends', () {
    expect(press(LogicalKeyboardKey.home, 4), 1);
    expect(press(LogicalKeyboardKey.end, 4), 10);
  });

  test('no move past either end', () {
    expect(press(LogicalKeyboardKey.arrowLeft, 1), isNull);
    expect(press(LogicalKeyboardKey.arrowRight, 10), isNull);
    expect(press(LogicalKeyboardKey.home, 1), isNull);
  });

  test('other keys and empty documents are ignored', () {
    expect(press(LogicalKeyboardKey.keyA, 4), isNull);
    expect(press(LogicalKeyboardKey.arrowRight, 1, 0), isNull);
  });
}
