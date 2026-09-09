import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../core/log.dart';
import 'http_service.dart';

/// Signs in through a real Chrome, and copies the resulting session into the
/// download queue.
///
/// This is the Linux answer to the embedded WebView, and it is a better one
/// than it first sounds. `flutter_inappwebview` has no Linux build, and the
/// WebKitGTK widgets that do exist cannot hand back an HttpOnly cookie — which
/// is exactly where the session and Cloudflare's `cf_clearance` live. But the
/// app already drives Chrome on Linux to render JavaScript sites, and Chrome
/// carries a remote-control interface that has no such gap: the DevTools
/// Protocol's `Storage.getCookies` returns every cookie the browser holds,
/// HttpOnly ones included, plus the user agent that earned them.
///
/// So the user signs in — or clears a Turnstile — in an ordinary Chrome window
/// driven by this class, and the cookies land in the same Dio jar the WebView
/// login fills on Android and Windows. The profile is the renderer's own, so
/// the session is simultaneously available to every later page render.
///
/// It is also the fallback for a Windows machine that has a browser but no
/// WebView2 Runtime.
class ChromeSession {
  ChromeSession._(this._process, this._port);

  final Process _process;
  final int _port;

  /// Where Chrome writes the debugging port it settled on. Asking for port 0
  /// and reading it back avoids colliding with anything already listening.
  static const _portFile = 'DevToolsActivePort';

  /// Opens [startUrl] in a visible Chrome using [profileDir], with the
  /// DevTools endpoint enabled. Returns null if it could not be started.
  static Future<ChromeSession?> launch({
    required String executable,
    required Directory profileDir,
    required Uri startUrl,
  }) async {
    // A stale port file from a previous run would be read as this run's port
    // and every request would go nowhere.
    final portFile = File('${profileDir.path}/$_portFile');
    try {
      if (portFile.existsSync()) portFile.deleteSync();
    } catch (_) {
      // Non-fatal: the poll below rejects a port that does not answer.
    }

    final Process process;
    try {
      process = await Process.start(executable, [
        '--remote-debugging-port=0',
        '--user-data-dir=${profileDir.path}',
        '--no-first-run',
        '--no-default-browser-check',
        startUrl.toString(),
      ]);
    } catch (e) {
      Log.error('chrome', 'Could not start $executable', e);
      return null;
    }

    final port = await _awaitPort(portFile);
    if (port == null) {
      process.kill();
      Log.error(
        'chrome',
        'Chrome started but never published a DevTools port. If a Chrome is '
            'already running on this profile, close it and try again.',
      );
      return null;
    }

    Log.info('chrome', 'Sign-in browser ready on port $port');
    return ChromeSession._(process, port);
  }

  static Future<int?> _awaitPort(File portFile) async {
    for (var attempt = 0; attempt < 60; attempt++) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      try {
        if (!portFile.existsSync()) continue;
        final lines = portFile.readAsLinesSync();
        if (lines.isEmpty) continue;
        final port = int.tryParse(lines.first.trim());
        if (port != null && port > 0) return port;
      } catch (_) {
        // Chrome writes this file non-atomically; a partial read just retries.
      }
    }
    return null;
  }

  /// Copies the browser's cookies for [saveTo] into the app's jar and adopts
  /// its user agent. Returns how many cookies were carried over.
  ///
  /// Cloudflare binds `cf_clearance` to the user agent that solved the
  /// challenge, so taking the cookies without the UA would import a session
  /// that is rejected on first use.
  Future<int> harvest(Uri saveTo) async {
    final Map<String, dynamic> version;
    try {
      version = await _get('/json/version');
    } catch (e) {
      Log.error('chrome', 'DevTools endpoint did not answer', e);
      return 0;
    }

    final userAgent = version['User-Agent'];
    if (userAgent is String && !userAgent.contains('Headless')) {
      HttpService.adoptUserAgent(userAgent);
    }

    final wsUrl = version['webSocketDebuggerUrl'];
    if (wsUrl is! String) {
      Log.error('chrome', 'DevTools gave no WebSocket endpoint');
      return 0;
    }

    final List<dynamic> raw;
    try {
      raw = await _getCookies(wsUrl);
    } catch (e) {
      Log.error('chrome', 'Could not read cookies from the browser', e);
      return 0;
    }

    final collected = <String, Cookie>{};
    for (final entry in raw) {
      if (entry is! Map) continue;
      final domain = entry['domain']?.toString() ?? '';
      if (!matchesHost(domain, saveTo.host)) continue;

      final cookie = _toCookie(entry, fallbackDomain: saveTo.host);
      if (cookie != null) collected[cookie.name] = cookie;
    }

    if (collected.isEmpty) return 0;

    await HttpService.instance
        .saveCookies(saveTo, collected.values.toList(growable: false));
    Log.info(
      'chrome',
      'Imported ${collected.length} cookies for ${saveTo.host}',
    );
    return collected.length;
  }

  Future<Map<String, dynamic>> _get(String path) async {
    final client = HttpClient();
    try {
      final request =
          await client.getUrl(Uri.parse('http://127.0.0.1:$_port$path'));
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      return jsonDecode(body) as Map<String, dynamic>;
    } finally {
      client.close(force: true);
    }
  }

  /// `Storage.getCookies` at the browser target returns every cookie in the
  /// profile, including HttpOnly ones that `document.cookie` cannot see.
  Future<List<dynamic>> _getCookies(String wsUrl) async {
    final socket = await WebSocket.connect(wsUrl);
    final answer = Completer<List<dynamic>>();

    final subscription = socket.listen(
      (raw) {
        if (answer.isCompleted) return;
        try {
          final message = jsonDecode(raw as String) as Map<String, dynamic>;
          if (message['id'] != 1) return;
          final result = message['result'];
          answer.complete(
            result is Map && result['cookies'] is List
                ? result['cookies'] as List<dynamic>
                : const [],
          );
        } catch (e) {
          if (!answer.isCompleted) answer.completeError(e);
        }
      },
      onError: (Object e) {
        if (!answer.isCompleted) answer.completeError(e);
      },
      onDone: () {
        if (!answer.isCompleted) {
          answer.completeError(StateError('DevTools closed the connection'));
        }
      },
    );

    try {
      socket.add(jsonEncode({'id': 1, 'method': 'Storage.getCookies'}));
      return await answer.future.timeout(const Duration(seconds: 20));
    } finally {
      await subscription.cancel();
      await socket.close();
    }
  }

  /// True when a cookie on [cookieDomain] should be sent to [host].
  ///
  /// A leading dot means "this domain and everything under it", which is how
  /// `cf_clearance` arrives: set on `.royalroad.com`, needed for
  /// `www.royalroad.com`. Getting this wrong in either direction is quiet and
  /// expensive — too strict drops the anti-bot cookie the whole flow exists to
  /// obtain, too loose ships an unrelated site's session to the novel host.
  @visibleForTesting
  static bool matchesHost(String cookieDomain, String host) {
    if (cookieDomain.isEmpty || host.isEmpty) return false;
    final bare =
        cookieDomain.startsWith('.') ? cookieDomain.substring(1) : cookieDomain;
    return host == bare || host.endsWith('.$bare');
  }

  static Cookie? _toCookie(
    Map<dynamic, dynamic> entry, {
    required String fallbackDomain,
  }) {
    final name = entry['name']?.toString() ?? '';
    final value = entry['value']?.toString() ?? '';
    if (name.isEmpty || value.isEmpty) return null;

    try {
      final cookie = Cookie(name, value)
        ..domain = entry['domain']?.toString() ?? fallbackDomain
        ..path = entry['path']?.toString() ?? '/'
        ..httpOnly = entry['httpOnly'] == true
        ..secure = entry['secure'] == true;

      // CDP reports expiry as seconds since the epoch, and -1 for a session
      // cookie, which has no expiry to set.
      final expires = entry['expires'];
      if (expires is num && expires > 0) {
        cookie.expires = DateTime.fromMillisecondsSinceEpoch(
          (expires * 1000).round(),
          isUtc: true,
        );
      }
      return cookie;
    } on FormatException catch (e) {
      // `dart:io` rejects values holding characters the RFC does not allow.
      // One such cookie must not cost the whole session.
      Log.warn('chrome', 'Skipped unusable cookie "$name"', e);
      return null;
    }
  }

  /// Closes the browser. Asks politely first so the profile is flushed to disk
  /// — a killed Chrome can lose the very cookies just written.
  Future<void> close() async {
    try {
      final version = await _get('/json/version');
      final wsUrl = version['webSocketDebuggerUrl'];
      if (wsUrl is String) {
        final socket = await WebSocket.connect(wsUrl);
        socket.add(jsonEncode({'id': 99, 'method': 'Browser.close'}));
        await socket.close();
        await _process.exitCode.timeout(
          const Duration(seconds: 10),
          onTimeout: () {
            _process.kill();
            return -1;
          },
        );
        return;
      }
    } catch (e) {
      Log.warn('chrome', 'Graceful close failed; terminating', e);
    }
    _process.kill();
  }
}
