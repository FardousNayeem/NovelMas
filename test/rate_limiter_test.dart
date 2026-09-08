import 'package:novelmas/net/rate_limiter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HostRateLimiter', () {
    test('lets the first request through immediately', () async {
      final limiter = HostRateLimiter(
        minInterval: const Duration(milliseconds: 200),
        jitterFraction: 0,
      );

      final watch = Stopwatch()..start();
      await limiter.schedule(() async => 'ok');
      watch.stop();

      expect(watch.elapsedMilliseconds, lessThan(150));
    });

    test('waits the gap measured from when the previous call finished',
        () async {
      // The gap must be idle time *after* a response, not a window the request
      // itself can be spent inside — otherwise a slow fetch means no pause.
      final limiter = HostRateLimiter(
        minInterval: const Duration(milliseconds: 300),
        jitterFraction: 0,
      );

      await limiter.schedule(() async {
        await Future<void>.delayed(const Duration(milliseconds: 300));
        return 'slow';
      });

      final watch = Stopwatch()..start();
      await limiter.schedule(() async => 'next');
      watch.stop();

      expect(watch.elapsedMilliseconds, greaterThanOrEqualTo(250));
    });

    test('serialises overlapping callers instead of running them together',
        () async {
      final limiter = HostRateLimiter(
        minInterval: Duration.zero,
        jitterFraction: 0,
      );

      var active = 0;
      var maxActive = 0;

      await Future.wait([
        for (var i = 0; i < 5; i++)
          limiter.schedule(() async {
            active++;
            maxActive = active > maxActive ? active : maxActive;
            await Future<void>.delayed(const Duration(milliseconds: 10));
            active--;
            return i;
          }),
      ]);

      expect(maxActive, 1);
    });

    test('penalty grows on repeated pushback and is capped', () {
      final limiter = HostRateLimiter(minInterval: Duration.zero);

      limiter.penalise();
      final first = limiter.currentPenalty;
      expect(first, greaterThan(Duration.zero));

      limiter.penalise();
      expect(limiter.currentPenalty, greaterThan(first));

      for (var i = 0; i < 20; i++) {
        limiter.penalise();
      }
      expect(limiter.currentPenalty, lessThanOrEqualTo(const Duration(minutes: 5)));
    });

    test('adopts a longer Retry-After over its own backoff', () {
      final limiter = HostRateLimiter(minInterval: Duration.zero);
      limiter.penalise(retryAfter: const Duration(seconds: 90));
      expect(limiter.currentPenalty, const Duration(seconds: 90));
    });

    test('relaxing halves the penalty rather than clearing it', () {
      // One lucky response is not evidence the rate limit has lifted.
      final limiter = HostRateLimiter(minInterval: Duration.zero);
      limiter.penalise(retryAfter: const Duration(seconds: 40));

      limiter.relax();
      expect(limiter.currentPenalty, const Duration(seconds: 20));

      limiter.relax();
      expect(limiter.currentPenalty, const Duration(seconds: 10));
    });

    test('errors propagate and do not wedge the queue', () async {
      final limiter = HostRateLimiter(
        minInterval: Duration.zero,
        jitterFraction: 0,
      );

      await expectLater(
        limiter.schedule<void>(() async => throw StateError('boom')),
        throwsStateError,
      );

      // The next caller must still be served.
      expect(await limiter.schedule(() async => 'fine'), 'fine');
    });

    test('a negative interval is clamped to zero', () {
      final limiter = HostRateLimiter(minInterval: Duration.zero)
        ..minInterval = const Duration(seconds: -5);
      expect(limiter.minInterval, Duration.zero);
    });
  });

  group('RateLimiterRegistry', () {
    test('gives each host its own limiter but reuses it per host', () {
      final registry = RateLimiterRegistry();
      final a = registry.forHost('royalroad.com');
      final b = registry.forHost('wtr-lab.com');

      expect(identical(a, b), isFalse);
      expect(identical(a, registry.forHost('royalroad.com')), isTrue);
    });

    test('resolves by URI host', () {
      final registry = RateLimiterRegistry();
      expect(
        identical(
          registry.forUri(Uri.parse('https://wtr-lab.com/en/novel/1/x')),
          registry.forHost('wtr-lab.com'),
        ),
        isTrue,
      );
    });
  });
}
