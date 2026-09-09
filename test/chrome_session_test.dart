import 'package:flutter_test/flutter_test.dart';
import 'package:novelmas/net/chrome_session.dart';

void main() {
  group('cookie domain matching', () {
    test('a dotted domain covers the www host it was set for', () {
      // How cf_clearance actually arrives: set on .royalroad.com, and needed
      // for requests to www.royalroad.com.
      expect(ChromeSession.matchesHost('.royalroad.com', 'www.royalroad.com'),
          isTrue);
    });

    test('an exact host matches itself', () {
      expect(
          ChromeSession.matchesHost('wtr-lab.com', 'wtr-lab.com'), isTrue);
      expect(ChromeSession.matchesHost('.wtr-lab.com', 'wtr-lab.com'), isTrue);
    });

    test('a third-party ad domain is not carried over', () {
      // The browser profile is full of these; shipping them to the novel host
      // would be both useless and careless.
      expect(ChromeSession.matchesHost('.adsrvr.org', 'www.royalroad.com'),
          isFalse);
      expect(
          ChromeSession.matchesHost('.scorecardresearch.com', 'wtr-lab.com'),
          isFalse);
    });

    test('a lookalike suffix does not match', () {
      // "notroyalroad.com" ends with "royalroad.com" as a string, but is a
      // different site — the dot boundary is what makes this safe.
      expect(ChromeSession.matchesHost('.royalroad.com', 'notroyalroad.com'),
          isFalse);
    });

    test('empty values never match', () {
      expect(ChromeSession.matchesHost('', 'www.royalroad.com'), isFalse);
      expect(ChromeSession.matchesHost('.royalroad.com', ''), isFalse);
    });
  });
}
