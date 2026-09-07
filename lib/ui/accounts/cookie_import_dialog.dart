import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/log.dart';
import '../../net/http_service.dart';
import '../../sources/novel_source.dart';

/// Manual session import, for platforms with no embedded WebView.
///
/// Linux is the case that matters: `flutter_inappwebview` has no Linux
/// implementation, and the WebKitGTK-based alternatives expose no way to read
/// HttpOnly cookies — which is exactly where the session and `cf_clearance`
/// live. Rather than ship a login screen that silently fails there, the user
/// signs in with their own browser and pastes the cookie header across.
class CookieImportDialog extends StatefulWidget {
  const CookieImportDialog({super.key, required this.source});

  final NovelSource source;

  @override
  State<CookieImportDialog> createState() => _CookieImportDialogState();
}

class _CookieImportDialogState extends State<CookieImportDialog> {
  final _controller = TextEditingController();
  final _userAgentController = TextEditingController(
    text: HttpService.desktopUserAgent,
  );
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    _userAgentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text('Import ${widget.source.displayName} session'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'This build has no embedded browser, so sign in with your own '
                'browser and copy the session across.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              _step(theme, 1, 'Sign in to ${widget.source.homeUrl.host}.'),
              _step(
                theme,
                2,
                'Open DevTools (F12) → Network → click any request → copy the '
                'whole "cookie" request header.',
              ),
              _step(theme, 3, 'Paste it below, along with your browser\'s user '
                  'agent (Console → navigator.userAgent).'),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _openSite,
                icon: const Icon(Icons.open_in_new, size: 18),
                label: Text('Open ${widget.source.homeUrl.host}'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                maxLines: 4,
                minLines: 3,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Cookie header',
                  hintText: 'name=value; other=value; …',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _userAgentController,
                maxLines: 2,
                minLines: 1,
                decoration: const InputDecoration(
                  labelText: 'User agent',
                  helperText:
                      'Must match the browser you signed in with, or the '
                      'anti-bot cookie will be rejected.',
                  helperMaxLines: 3,
                  border: OutlineInputBorder(),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _busy ? null : _import,
          child: Text(_busy ? 'Checking…' : 'Import'),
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

  Future<void> _openSite() async {
    try {
      await launchUrl(
        widget.source.loginPageUrl,
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      Log.warn('accounts', 'Could not open the browser', e);
    }
  }

  Future<void> _import() async {
    final raw = _controller.text.trim();
    if (raw.isEmpty) {
      setState(() => _error = 'Paste the cookie header first.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final cookies = _parse(raw, widget.source.homeUrl.host);
      if (cookies.isEmpty) {
        setState(() => _error = 'No name=value pairs found in that text.');
        return;
      }

      final ua = _userAgentController.text.trim();
      if (ua.isNotEmpty) HttpService.adoptUserAgent(ua);

      await HttpService.instance.saveCookies(widget.source.homeUrl, cookies);

      // Prove it worked rather than claiming success on a paste.
      final account = await widget.source.currentAccount();
      if (account == null) {
        setState(() => _error =
            'Those cookies did not produce a signed-in session. Check you '
            'copied the whole header from a logged-in tab.');
        return;
      }

      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Accepts a raw `cookie:` header, with or without the leading field name.
  static List<Cookie> _parse(String raw, String domain) {
    var text = raw.trim();
    if (text.toLowerCase().startsWith('cookie:')) {
      text = text.substring('cookie:'.length).trim();
    }

    final cookies = <Cookie>[];
    for (final part in text.split(';')) {
      final trimmed = part.trim();
      if (trimmed.isEmpty) continue;
      final split = trimmed.indexOf('=');
      if (split <= 0) continue;

      final name = trimmed.substring(0, split).trim();
      final value = trimmed.substring(split + 1).trim();
      if (name.isEmpty || value.isEmpty) continue;

      try {
        cookies.add(
          Cookie(name, value)
            ..domain = domain
            ..path = '/',
        );
      } on FormatException {
        // Skip anything that is not a valid cookie rather than failing the
        // whole paste over one malformed pair.
        continue;
      }
    }
    return cookies;
  }
}

Future<bool> showCookieImport(
  BuildContext context, {
  required NovelSource source,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => CookieImportDialog(source: source),
  );
  return result ?? false;
}
