import 'package:flutter_test/flutter_test.dart';
import 'package:novelmas/net/android_cookies.dart';

void main() {
  group('Android cookie header parsing', () {
    test('splits a normal header into name/value pairs', () {
      final cookies = AndroidCookies.parseHeader(
        'sessionid=abc123; theme=dark',
        'www.royalroad.com',
      );
      expect(cookies.map((c) => c.name), ['sessionid', 'theme']);
      expect(cookies.first.value, 'abc123');
      expect(cookies.first.domain, 'www.royalroad.com');
      expect(cookies.first.path, '/');
    });

    test('keeps a value containing = , which JWT-ish cookies do', () {
      // Splitting on every '=' instead of the first would truncate this and
      // hand back a session token that silently fails on the next request.
      final cookies = AndroidCookies.parseHeader(
        'cf_clearance=aB.cD_eF-gH==; x=1',
        'royalroad.com',
      );
      expect(cookies.first.name, 'cf_clearance');
      expect(cookies.first.value, 'aB.cD_eF-gH==');
    });

    test('drops one malformed cookie rather than the whole session', () {
      // A space is not legal in a cookie value and dart:io throws on it. The
      // session cookie beside it must still survive.
      final cookies = AndroidCookies.parseHeader(
        'good=keepme; bad=has space; alsogood=fine',
        'wtr-lab.com',
      );
      expect(cookies.map((c) => c.name), ['good', 'alsogood']);
    });

    test('ignores empty segments and valueless entries', () {
      final cookies = AndroidCookies.parseHeader(
        '; a=1;; novalue; =novalue; b=2 ;',
        'example.com',
      );
      expect(cookies.map((c) => c.name), ['a', 'b']);
    });

    test('an empty header yields nothing', () {
      expect(AndroidCookies.parseHeader('', 'example.com'), isEmpty);
      expect(AndroidCookies.parseHeader('   ', 'example.com'), isEmpty);
    });
  });
}
