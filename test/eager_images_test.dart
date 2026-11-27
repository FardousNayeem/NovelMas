import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:novelmas/ui/browser/eager_images.dart';

/// Runs the page script in node against a minimal fake page with one lazy
/// image already parsed, then adds a second through the observer, and prints
/// both `loading` values.
Future<String> _run(String script) async {
  final dir = await Directory.systemTemp.createTemp('eager_images');
  final file = File('${dir.path}/run.js')
    ..writeAsStringSync('''
var img = function () {
  return { nodeType: 1, tagName: 'IMG', loading: 'lazy',
    getAttribute: function (n) { return n === 'loading' ? this.loading : null; } };
};
var first = img(), later = img();
var observers = [];
globalThis.window = globalThis;
window.MutationObserver = function (cb) {
  observers.push(cb);
  this.observe = function () {};
};
globalThis.document = {
  documentElement: { nodeType: 1, tagName: 'HTML',
    querySelectorAll: function () { return [first]; } }
};
$script
$script
observers.forEach(function (cb) { cb([{ type: 'childList', addedNodes: [later] }]); });
console.log(first.loading + ' ' + later.loading + ' ' + observers.length);
''');
  final res = await Process.run('node', [file.path]);
  await dir.delete(recursive: true);
  if (res.exitCode != 0) fail('node failed: ${res.stderr}');
  return (res.stdout as String).trim();
}

void main() {
  final node = Process.runSync('which', ['node']).exitCode == 0;

  test('lazy images, parsed or added later, load eagerly, one observer per page', () async {
    expect(await _run(EagerImages.script), 'eager eager 1');
  }, skip: !node);
}
