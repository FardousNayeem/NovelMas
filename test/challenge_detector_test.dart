import 'package:novelmas/sources/challenge_detector.dart';
import 'package:flutter_test/flutter_test.dart';

/// These cases come from real responses. Getting this wrong once already made
/// the downloader treat every healthy page as a bot check, so the false-positive
/// cases matter more than the true-positive ones.
void main() {
  group('healthy pages are not challenges', () {
    test('the Cloudflare beacon on a normal 200 is not a challenge', () {
      // Verified against live wtr-lab and Royal Road responses: both healthy
      // pages embed this script exactly once as passive bot scoring.
      const healthy = '''
<html><head><title>Noble Knight</title></head><body>
<script src="/cdn-cgi/challenge-platform/scripts/jsd/main.js"></script>
<script id="__NEXT_DATA__" type="application/json">{"props":{}}</script>
</body></html>''';

      expect(ChallengeDetector.isChallenge(body: healthy), isFalse);
    });

    test('a large 403 that still carries content is not a challenge', () {
      // Both sites use 403 for ordinary "forbidden" cases too.
      final body = '<html><body>${'Real content. ' * 200}</body></html>';
      expect(
        ChallengeDetector.isChallenge(body: body, status: 403),
        isFalse,
      );
    });

    test('the bare beacon string is documented as a non-marker', () {
      expect(
        ChallengeDetector.beaconThatIsNotAChallenge,
        'challenge-platform',
      );
      expect(
        ChallengeDetector.isChallenge(
          body: 'x challenge-platform x',
        ),
        isFalse,
      );
    });
  });

  group('real interstitials are caught', () {
    test('the challenge options object', () {
      expect(
        ChallengeDetector.isChallenge(
          body: '<script>window._cf_chl_opt={cvId:"3"};</script>',
        ),
        isTrue,
      );
    });

    test('the interstitial title', () {
      expect(
        ChallengeDetector.isChallenge(
          body: '<html><head><title>Just a moment...</title></head></html>',
        ),
        isTrue,
      );
    });

    test('the legacy verification container', () {
      expect(
        ChallengeDetector.isChallenge(
          body: '<div class="cf-browser-verification"></div>',
        ),
        isTrue,
      );
    });

    test('the JavaScript-required notice', () {
      expect(
        ChallengeDetector.isChallenge(
          body: '<p>Enable JavaScript and cookies to continue</p>',
        ),
        isTrue,
      );
    });

    test('an empty 403 is an outright block', () {
      expect(ChallengeDetector.isChallenge(body: '', status: 403), isTrue);
    });

    test('an empty 503 is an outright block', () {
      expect(ChallengeDetector.isChallenge(body: '', status: 503), isTrue);
    });
  });
}
