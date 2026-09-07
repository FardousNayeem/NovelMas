/// Decides whether a response is a real Cloudflare interstitial.
///
/// This is easy to get catastrophically wrong. Cloudflare injects a
/// `/cdn-cgi/challenge-platform/` beacon script into **ordinary, successful**
/// pages as part of its passive bot scoring — it is present on a healthy
/// HTTP 200 from both Royal Road and wtr-lab. Treating that string as proof of
/// a challenge marks every page as blocked and the downloader never fetches
/// anything.
///
/// So the markers here are only ones that appear on genuine interstitials:
/// the challenge options object, the interstitial's own title, and the legacy
/// verification container. Status alone is not enough either — both sites use
/// 403 for "forbidden" in ways unrelated to bot checks.
abstract final class ChallengeDetector {
  /// Substrings that only occur on an actual challenge page.
  static const _markers = [
    'cf_chl_opt', // challenge options object, injected only by interstitials
    'cf-browser-verification', // legacy "checking your browser" container
    'Just a moment...', // the interstitial's <title>
    '/cdn-cgi/challenge-platform/h/b/orchestrate/chl_page', // full challenge orchestrator
    'Enable JavaScript and cookies to continue',
  ];

  /// Deliberately NOT a marker. Present on healthy pages.
  static const beaconThatIsNotAChallenge = 'challenge-platform';

  /// True when [body] is a challenge interstitial rather than real content.
  ///
  /// [status] is consulted only to catch a challenge served with an empty or
  /// unrecognised body; a 403 carrying real content is not a challenge.
  static bool isChallenge({required String body, int status = 200}) {
    for (final marker in _markers) {
      if (body.contains(marker)) return true;
    }

    // A 403 or 503 with essentially no body is Cloudflare blocking us outright.
    if ((status == 403 || status == 503) && body.trim().length < 1000) {
      return true;
    }
    return false;
  }
}
