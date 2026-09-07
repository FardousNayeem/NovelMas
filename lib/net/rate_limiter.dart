import 'dart:async';
import 'dart:math';

/// Serialises every request to one host and keeps a minimum gap between them.
///
/// This is the core politeness mechanism. Both target sites sit behind
/// Cloudflare and will start returning challenges — or bans — if you fan out.
/// So requests to a given host go through one at a time, never concurrently,
/// with a gap that the caller can widen at runtime when the site pushes back.
///
/// The gap is jittered so a long job does not hammer the origin on a perfectly
/// regular cadence, which is itself a bot signal.
class HostRateLimiter {
  HostRateLimiter({
    this._minInterval = const Duration(seconds: 4),
    this.jitterFraction = 0.3,
    Random? random,
  })  : _random = random ?? Random();

  Duration _minInterval;
  final double jitterFraction;
  final Random _random;

  DateTime? _lastFinishedAt;

  /// Serialises callers: each waits for the previous one to finish *and* for
  /// the gap to elapse.
  Future<void> _tail = Future<void>.value();

  /// Additional wait imposed by a 429 or a `Retry-After`. Decays back to zero
  /// once the site starts cooperating again.
  Duration _penalty = Duration.zero;

  Duration get minInterval => _minInterval;

  set minInterval(Duration value) {
    _minInterval = value < Duration.zero ? Duration.zero : value;
  }

  Duration get currentPenalty => _penalty;

  /// Called after a 429 or 503. Doubles the standing penalty (or adopts the
  /// server's `Retry-After`, whichever is longer) up to a five-minute ceiling.
  void penalise({Duration? retryAfter}) {
    final doubled = _penalty == Duration.zero
        ? const Duration(seconds: 15)
        : _penalty * 2;
    var next = doubled;
    if (retryAfter != null && retryAfter > next) next = retryAfter;
    const ceiling = Duration(minutes: 5);
    _penalty = next > ceiling ? ceiling : next;
  }

  /// Called after a clean response. Halves the penalty rather than clearing it,
  /// so one lucky request does not undo a genuine rate limit.
  void relax() {
    if (_penalty == Duration.zero) return;
    final halved = Duration(microseconds: _penalty.inMicroseconds ~/ 2);
    _penalty = halved < const Duration(seconds: 1) ? Duration.zero : halved;
  }

  /// Runs [action] once it is this caller's turn and the gap has elapsed.
  Future<T> schedule<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _tail = _tail.then((_) async {
      try {
        await _waitForSlot();
        completer.complete(await action());
      } catch (e, st) {
        completer.completeError(e, st);
      } finally {
        // Stamped when the request *finishes*, not when it starts, so the
        // configured gap is genuine idle time between one response and the
        // next request rather than being partly eaten by transfer time.
        _lastFinishedAt = DateTime.now();
      }
    });
    return completer.future;
  }

  Future<void> _waitForSlot() async {
    final last = _lastFinishedAt;
    if (last == null) {
      // First request of the session goes straight through; only the penalty
      // (which is zero here) could hold it up.
      return;
    }
    final gap = _nextGap();
    final elapsed = DateTime.now().difference(last);
    final remaining = gap - elapsed;
    if (remaining > Duration.zero) {
      await Future<void>.delayed(remaining);
    }
  }

  Duration _nextGap() {
    final base = _minInterval + _penalty;
    if (base == Duration.zero) return Duration.zero;
    // Jitter only upward. Going below the configured minimum would defeat the
    // point of setting it.
    final spread = (base.inMilliseconds * jitterFraction).round();
    final extra = spread <= 0 ? 0 : _random.nextInt(spread + 1);
    return base + Duration(milliseconds: extra);
  }
}

/// One limiter per host, so a RoyalRoad job and a wtr-lab job do not throttle
/// each other while still each being polite to their own origin.
class RateLimiterRegistry {
  RateLimiterRegistry({this._defaultInterval = const Duration(seconds: 4)});

  final Duration _defaultInterval;
  final Map<String, HostRateLimiter> _byHost = {};

  HostRateLimiter forHost(String host) => _byHost.putIfAbsent(
        host,
        () => HostRateLimiter(minInterval: _defaultInterval),
      );

  HostRateLimiter forUri(Uri uri) => forHost(uri.host);
}
