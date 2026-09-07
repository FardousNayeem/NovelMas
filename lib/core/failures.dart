/// Typed failures the download pipeline can raise.
///
/// The queue reacts differently to each one: some are worth retrying after a
/// backoff, some should skip the chapter and carry on, and some must stop the
/// whole job and ask the user for something.
library;

sealed class SourceFailure implements Exception {
  const SourceFailure(this.message);

  final String message;

  /// Whether the queue should wait and try this same chapter again.
  bool get retryable => false;

  /// Whether the job must halt until the user intervenes.
  bool get needsUser => false;

  @override
  String toString() => '$runtimeType: $message';
}

/// Transport-level problem: timeout, DNS, socket, 5xx.
class NetworkFailure extends SourceFailure {
  const NetworkFailure(super.message, {this.statusCode});

  final int? statusCode;

  @override
  bool get retryable => true;
}

/// The site asked us to slow down. [retryAfter] comes from the `Retry-After`
/// header when the server sent one.
class RateLimitedFailure extends SourceFailure {
  const RateLimitedFailure(super.message, {this.retryAfter});

  final Duration? retryAfter;

  @override
  bool get retryable => true;
}

/// A bot check (Cloudflare Turnstile, JS challenge) stands between us and the
/// content. Only a real browser session can clear it.
class ChallengeRequiredFailure extends SourceFailure {
  const ChallengeRequiredFailure(super.message, {required this.challengeUrl});

  /// Page to open in the WebView so the user can satisfy the challenge.
  final String challengeUrl;

  @override
  bool get needsUser => true;
}

/// We are not logged in, or the stored session expired.
class AuthRequiredFailure extends SourceFailure {
  const AuthRequiredFailure(super.message, {required this.sourceId});

  final String sourceId;

  @override
  bool get needsUser => true;
}

/// The chapter exists but this account cannot read it — paywalled, gem-locked,
/// or a Patreon tier. Skippable: the rest of the novel is still downloadable.
class ChapterUnavailableFailure extends SourceFailure {
  const ChapterUnavailableFailure(super.message, {required this.reason});

  final ChapterUnavailableReason reason;
}

enum ChapterUnavailableReason { locked, notReleased, removed }

/// The page loaded but did not look the way we expect. Usually means the site
/// changed its markup and the selectors need revisiting.
class ParseFailure extends SourceFailure {
  const ParseFailure(super.message);
}

/// Login was rejected — wrong password, or the site wants something more.
class LoginFailure extends SourceFailure {
  const LoginFailure(super.message, {this.challengeUrl});

  /// Set when the rejection was actually a bot check rather than bad
  /// credentials, so the UI can offer the WebView instead of "try again".
  final String? challengeUrl;
}
