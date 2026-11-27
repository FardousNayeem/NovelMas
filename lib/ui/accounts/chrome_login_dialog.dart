import 'package:flutter/material.dart';

import '../../core/log.dart';
import '../../net/chrome_session.dart';
import '../../sources/generic/process_page_renderer.dart';
import '../../sources/novel_source.dart';
import 'cookie_import_dialog.dart';

/// Signs in through a real Chrome window on platforms with no embedded
/// WebView.
///
/// The user does exactly what the embedded browser would have them do (type a
/// password, press a Google button, satisfy a Turnstile), just in a Chrome
/// window rather than inside the app. Pressing Done then copies the session
/// across, HttpOnly cookies and all, so the download queue fetches as the
/// signed-in user.
///
/// It runs in the page renderer's own profile, so signing in here also signs in
/// every later page render.
class ChromeLoginDialog extends StatefulWidget {
  const ChromeLoginDialog({
    super.key,
    required this.source,
    required this.renderer,
    this.startUrl,
  });

  final NovelSource source;
  final ProcessPageRenderer renderer;
  final String? startUrl;

  @override
  State<ChromeLoginDialog> createState() => _ChromeLoginDialogState();
}

enum _Stage { launching, waiting, importing, failed }

class _ChromeLoginDialogState extends State<ChromeLoginDialog> {
  _Stage _stage = _Stage.launching;
  String? _error;
  ChromeSession? _session;

  Uri get _startUrl =>
      Uri.tryParse(widget.startUrl ?? '') ?? widget.source.loginPageUrl;

  @override
  void initState() {
    super.initState();
    _launch();
  }

  @override
  void dispose() {
    // Closing the dialog must not leave a browser running against a profile
    // the renderer wants to use.
    _session?.close();
    super.dispose();
  }

  Future<void> _launch() async {
    final session = await ChromeSession.launch(
      executable: widget.renderer.executable,
      profileDir: widget.renderer.profileDir,
      startUrl: _startUrl,
    );
    if (!mounted) {
      await session?.close();
      return;
    }
    if (session == null) {
      setState(() {
        _stage = _Stage.failed;
        _error =
            'Could not start the browser. If a window is already open on '
            'this profile, close it and try again.';
      });
      return;
    }
    setState(() {
      _session = session;
      _stage = _Stage.waiting;
    });
  }

  Future<void> _import() async {
    final session = _session;
    if (session == null) return;

    setState(() {
      _stage = _Stage.importing;
      _error = null;
    });

    try {
      final count = await session.harvest(widget.source.homeUrl);
      if (count == 0) {
        _fail(
          'No cookies came back from the browser. Make sure you are '
          'signed in to ${widget.source.homeUrl.host} in that window.',
        );
        return;
      }

      // Prove it rather than trusting a cookie count.
      final account = await widget.source.currentAccount();
      if (account == null) {
        _fail(
          'Those cookies did not amount to a signed-in session. Finish '
          'signing in on the site, then press Done again.',
        );
        return;
      }

      await session.close();
      _session = null;
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      Log.error('chrome', 'Session import failed', e);
      _fail('$e');
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _stage = _Stage.failed;
      _error = message;
    });
  }

  Future<void> _manualInstead() async {
    await _session?.close();
    _session = null;
    if (!mounted) return;
    final navigator = Navigator.of(context);
    final imported = await showCookieImport(context, source: widget.source);
    navigator.pop(imported);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final busy = _stage == _Stage.launching || _stage == _Stage.importing;

    return AlertDialog(
      title: Text('Sign in to ${widget.source.displayName}'),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This build has no browser it can embed, so it drives a real '
              'Chrome instead. The session it produces, including the '
              'Cloudflare cookie, is copied straight into the downloader.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            _step(
              theme,
              1,
              'A Chrome window is opening at '
              '${_startUrl.host}.',
            ),
            _step(theme, 2, 'Sign in there, or clear the check it shows you.'),
            _step(theme, 3, 'Come back here and press Done.'),
            if (_stage == _Stage.launching) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 10),
                  Text('Starting Chrome…', style: theme.textTheme.bodySmall),
                ],
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 14),
              Text(
                _error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: busy ? null : _manualInstead,
          child: const Text('Paste cookies instead'),
        ),
        TextButton(
          onPressed: busy ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: busy || _session == null ? null : _import,
          child: Text(_stage == _Stage.importing ? 'Checking…' : 'Done'),
        ),
      ],
    );
  }

  Widget _step(ThemeData theme, int number, String text) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 20,
          child: Text('$number.', style: theme.textTheme.bodySmall),
        ),
        Expanded(child: Text(text, style: theme.textTheme.bodySmall)),
      ],
    ),
  );
}

/// Whether a Chrome-family browser was found to drive.
bool get chromeLoginAvailable => ProcessPageRenderer.detected != null;

/// Opens the Chrome-driven login, or null when no browser was detected, in
/// which case the caller should fall back to the manual cookie import.
Future<bool>? showChromeLogin(
  BuildContext context, {
  required NovelSource source,
  String? startUrl,
}) {
  final renderer = ProcessPageRenderer.detected;
  if (renderer == null) return null;

  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => ChromeLoginDialog(
      source: source,
      renderer: renderer,
      startUrl: startUrl,
    ),
  ).then((value) => value ?? false);
}
