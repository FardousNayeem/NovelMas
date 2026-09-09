import 'dart:io';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:path/path.dart' as p;

import '../core/app_paths.dart';
import '../core/failures.dart';
import '../core/log.dart';
import 'rate_limiter.dart';

/// Shared HTTP stack: one Dio, one persistent cookie jar, one rate limiter
/// registry.
///
/// Everything that talks to a novel site goes through here so that the
/// politeness rules cannot be bypassed by accident, and so a session picked up
/// in the login WebView is visible to the download queue.
class HttpService {
  HttpService._(this.dio, this.cookieJar, this.rateLimiters);

  final Dio dio;
  final PersistCookieJar cookieJar;
  final RateLimiterRegistry rateLimiters;

  /// Must match the WebView's UA exactly. Cloudflare binds `cf_clearance` to
  /// the user agent that solved the challenge, so a mismatch silently
  /// invalidates the very cookie the WebView login went to get.
  ///
  /// The platform token has to match too, and it is the one part the user
  /// cannot correct by pasting: a Windows user handed an `X11; Linux` default
  /// would import a perfectly good session and watch every request fail. So
  /// the default is built from the platform actually running, and the manual
  /// import offers it as a starting point rather than a fact.
  static String get desktopUserAgent =>
      'Mozilla/5.0 ($_platformToken) AppleWebKit/537.36 (KHTML, like Gecko) '
      'Chrome/128.0.0.0 Safari/537.36';

  static String get _platformToken {
    if (Platform.isWindows) return 'Windows NT 10.0; Win64; x64';
    if (Platform.isMacOS) return 'Macintosh; Intel Mac OS X 10_15_7';
    if (Platform.isAndroid) return 'Linux; Android 14';
    return 'X11; Linux x86_64';
  }

  static String _userAgent = desktopUserAgent;

  static String get userAgent => _userAgent;

  /// Called by the WebView login once it knows the real UA of the embedded
  /// browser, so subsequent HTTP requests present the same identity.
  static void adoptUserAgent(String ua) {
    final trimmed = ua.trim();
    if (trimmed.isEmpty || trimmed == _userAgent) return;
    _userAgent = trimmed;
    Log.info('http', 'Adopted browser user agent');
  }

  static HttpService? _instance;
  static HttpService get instance {
    final i = _instance;
    if (i == null) throw StateError('HttpService.init() must run before use');
    return i;
  }

  static Future<HttpService> init({
    Duration defaultInterval = const Duration(seconds: 4),
  }) async {
    final jar = PersistCookieJar(
      storage: FileStorage(p.join(AppPaths.instance.cookies.path, 'jar')),
      ignoreExpires: false,
    );

    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 40),
        sendTimeout: const Duration(seconds: 20),
        followRedirects: true,
        maxRedirects: 5,
        // Let 4xx through as responses; the sources decide what a 403 means,
        // which differs per site (challenge vs. paywall vs. genuinely gone).
        validateStatus: (status) => status != null && status < 500,
        headers: {
          'Accept-Language': 'en-US,en;q=0.9',
          'Accept':
              'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
        },
      ),
    );

    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () => HttpClient()
        ..idleTimeout = const Duration(seconds: 15)
        ..userAgent = null,
    );

    dio.interceptors.add(CookieManager(jar));
    dio.interceptors.add(_UserAgentInterceptor());

    final service = HttpService._(
      dio,
      jar,
      RateLimiterRegistry(defaultInterval: defaultInterval),
    );
    return _instance = service;
  }

  /// A rate-limited request with retry/backoff. Every source fetch uses this.
  ///
  /// [maxAttempts] counts total tries, not extra ones. Non-retryable failures
  /// (a paywall, a challenge) abort immediately rather than burning attempts.
  Future<Response<T>> send<T>(
    RequestOptions Function() build, {
    int maxAttempts = 4,
  }) async {
    final limiter = rateLimiters.forUri(build().uri);
    Object? lastError;

    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final response = await limiter.schedule(() {
          final options = build();
          return dio.fetch<T>(options);
        });

        final status = response.statusCode ?? 0;
        if (status == 429 || status == 503) {
          final retryAfter = _parseRetryAfter(response.headers);
          limiter.penalise(retryAfter: retryAfter);
          lastError = RateLimitedFailure(
            'Site returned $status',
            retryAfter: retryAfter,
          );
          Log.warn(
            'http',
            '$status from ${response.requestOptions.uri.host}; '
                'backing off to ${limiter.currentPenalty.inSeconds}s',
          );
          if (attempt == maxAttempts) break;
          continue;
        }

        limiter.relax();
        return response;
      } on DioException catch (e) {
        // A 5xx slips through validateStatus as an exception; treat it and
        // transport errors alike — both are worth another go.
        lastError = NetworkFailure(
          _describe(e),
          statusCode: e.response?.statusCode,
        );
        Log.warn('http', 'Attempt $attempt/$maxAttempts failed', _describe(e));
        if (attempt == maxAttempts) break;
        await Future<void>.delayed(_backoff(attempt));
      }
    }

    throw lastError is SourceFailure
        ? lastError
        : NetworkFailure('Request failed: $lastError');
  }

  /// Exponential backoff with a hard ceiling: 2s, 4s, 8s, ... capped at 60s.
  static Duration _backoff(int attempt) {
    final seconds = 1 << attempt;
    return Duration(seconds: seconds > 60 ? 60 : seconds);
  }

  static Duration? _parseRetryAfter(Headers headers) {
    final raw = headers.value('retry-after');
    if (raw == null) return null;
    final seconds = int.tryParse(raw.trim());
    if (seconds != null) return Duration(seconds: seconds);
    final date = HttpDate.parse(raw);
    final delta = date.difference(DateTime.now());
    return delta > Duration.zero ? delta : null;
  }

  static String _describe(DioException e) => switch (e.type) {
        DioExceptionType.connectionTimeout => 'Connection timed out',
        DioExceptionType.sendTimeout => 'Send timed out',
        DioExceptionType.receiveTimeout => 'Receive timed out',
        DioExceptionType.connectionError => 'Cannot reach the site',
        DioExceptionType.badCertificate => 'Bad TLS certificate',
        DioExceptionType.badResponse =>
          'Server error ${e.response?.statusCode}',
        DioExceptionType.cancel => 'Cancelled',
        _ => e.message ?? 'Unknown network error',
      };

  Future<List<Cookie>> cookiesFor(Uri uri) => cookieJar.loadForRequest(uri);

  Future<void> saveCookies(Uri uri, List<Cookie> cookies) =>
      cookieJar.saveFromResponse(uri, cookies);

  /// Drops every stored cookie for a host — used by "sign out".
  Future<void> clearHost(Uri uri) => cookieJar.delete(uri, true);

  Future<bool> hasCookieNamed(Uri uri, Set<String> names) async {
    final cookies = await cookiesFor(uri);
    return cookies.any((c) => names.contains(c.name) && c.value.isNotEmpty);
  }
}

class _UserAgentInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['User-Agent'] = HttpService.userAgent;
    handler.next(options);
  }
}
