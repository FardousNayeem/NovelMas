import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:novelmas/ui/browser/dark_web.dart';

/// Runs the page script in node against a minimal fake page and reports
/// whether it asked for dark.
Future<String> _run(String script, String host) async {
  final dir = await Directory.systemTemp.createTemp('dark_web');
  final file = File('${dir.path}/run.js')
    ..writeAsStringSync('''
var root = { style: {} };
globalThis.window = globalThis;
globalThis.location = { hostname: ${'"$host"'} };
globalThis.document = {
  documentElement: root, head: null, body: null, readyState: 'complete',
  querySelector: function () { return null; },
  getElementById: function () { return null; },
  addEventListener: function () {}
};
window.top = window;
window.addEventListener = function () {};
window.setTimeout = function () {};
$script
console.log(root.style.colorScheme || 'untouched');
''');
  final res = await Process.run('node', [file.path]);
  await dir.delete(recursive: true);
  if (res.exitCode != 0) fail('node failed: ${res.stderr}');
  return (res.stdout as String).trim();
}

void main() {
  final node = Process.runSync('which', ['node']).exitCode == 0;

  test('a site set to light is left untouched', () async {
    final script = DarkWeb.script(darken: true, siteModes: {'royalroad.com': 'light'});
    expect(await _run(script, 'www.royalroad.com'), 'untouched');
  }, skip: !node);

  test('other sites are asked for dark', () async {
    final script = DarkWeb.script(darken: true, siteModes: {'royalroad.com': 'light'});
    expect(await _run(script, 'wtr-lab.com'), 'dark');
  }, skip: !node);

  test('a site set to dark is asked for dark even with darkening off', () async {
    final script = DarkWeb.script(darken: false, siteModes: {'wtr-lab.com': 'dark'});
    expect(await _run(script, 'wtr-lab.com'), 'dark');
  }, skip: !node);
}
