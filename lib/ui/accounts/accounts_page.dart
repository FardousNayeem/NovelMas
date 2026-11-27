import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/platform_caps.dart';
import '../../data/db/app_database.dart';
import '../../sources/novel_source.dart';
import '../controllers/accounts_controller.dart';
import '../theme/tokens.dart';
import 'chrome_login_dialog.dart';
import 'cookie_import_dialog.dart';
import 'webview_login_page.dart';

/// One tile per supported site: sign in, check the session, sign out.
class AccountsPage extends StatelessWidget {
  const AccountsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AccountsController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Accounts')),
      body: Obx(
        () => ListView(
          padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.sm, Gap.lg, Gap.xl),
          children: [
            if (!controller.keychainAvailable)
              const _Notice(
                icon: Icons.key_off,
                text:
                    'The system keychain is unavailable, so passwords will not '
                    'be remembered between launches. On Linux this usually '
                    'means libsecret or a keyring daemon is missing.',
              ),
            if (PlatformCaps.embeddedWebViewProblem != null)
              _Notice(
                icon: Icons.public_off,
                // Says what is missing *and* what to do instead. A hidden
                // browse tab with no explanation just reads as a broken build.
                text:
                    'There is no browse tab because '
                    '${PlatformCaps.embeddedWebViewProblem} '
                    '${chromeLoginAvailable ? 'Sign in with browser opens a real Chrome instead and copies the session across, so nothing is lost.' : 'Install Chrome to sign in through it, or use Import session to paste the cookie header by hand.'}',
              ),
            for (final source in controller.sources)
              _SourceCard(
                source: source,
                account: controller.accountFor(source.id),
                busy: controller.busySourceId.value == source.id,
              ),
          ],
        ),
      ),
    );
  }
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({
    required this.source,
    required this.account,
    required this.busy,
  });

  final NovelSource source;
  final AccountRow? account;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = StatusColors.of(context);
    final signedIn = account?.status == AccountStatus.loggedIn;
    final expired = account?.status == AccountStatus.expired;
    final statusColor = signedIn
        ? status.success
        : expired
        ? status.warning
        : status.idle;

    return Card(
      margin: const EdgeInsets.only(bottom: Gap.md),
      child: Padding(
        padding: const EdgeInsets.all(Gap.lg + 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    signedIn ? Icons.verified_user : Icons.person_outline,
                    size: 20,
                    color: statusColor,
                  ),
                ),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        source.displayName,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _statusLine(),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: signedIn ? status.success : null,
                        ),
                      ),
                    ],
                  ),
                ),
                if (busy)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            if (source.requiresLogin && !signedIn) ...[
              const SizedBox(height: Gap.md),
              Text(
                'This site needs an account before most chapters can be read.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            if (account?.lastError != null) ...[
              const SizedBox(height: Gap.sm),
              Text(
                account!.lastError!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: Gap.lg),
            Wrap(
              spacing: Gap.sm,
              runSpacing: Gap.sm,
              children: [
                if (!signedIn)
                  FilledButton.icon(
                    onPressed: busy ? null : () => _signIn(context),
                    icon: const Icon(Icons.login, size: 18),
                    label: const Text('Sign in'),
                  ),
                if (!signedIn)
                  OutlinedButton.icon(
                    onPressed: busy ? null : () => _browserSignIn(context),
                    icon: const Icon(Icons.open_in_browser, size: 18),
                    label: Text(
                      PlatformCaps.hasEmbeddedWebView || chromeLoginAvailable
                          ? 'Sign in with browser'
                          : 'Import session',
                    ),
                  ),
                if (signedIn)
                  OutlinedButton.icon(
                    onPressed: busy ? null : () => _refresh(context),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Check session'),
                  ),
                if (signedIn)
                  TextButton.icon(
                    onPressed: busy ? null : () => _signOut(context),
                    icon: const Icon(Icons.logout, size: 18),
                    label: const Text('Sign out'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _statusLine() {
    final row = account;
    if (row == null) return 'Not signed in';
    return switch (row.status) {
      AccountStatus.loggedIn =>
        row.displayName?.isNotEmpty == true
            ? 'Signed in as ${row.displayName}'
            : 'Signed in',
      AccountStatus.expired => 'Session expired, sign in again',
      AccountStatus.loggedOut => 'Not signed in',
    };
  }

  Future<void> _signIn(BuildContext context) async {
    final credentials = await showDialog<_Credentials>(
      context: context,
      builder: (_) => _CredentialsDialog(source: source),
    );
    if (credentials == null || !context.mounted) return;

    final controller = Get.find<AccountsController>();
    final result = await controller.login(
      source,
      username: credentials.username,
      password: credentials.password,
      remember: credentials.remember,
    );
    if (!context.mounted) return;

    switch (result) {
      case LoginSucceeded(:final displayName):
        _toast(
          context,
          displayName == null
              ? 'Signed in to ${source.displayName}'
              : 'Signed in as $displayName',
        );

      case LoginRejected(:final message):
        _toast(context, message);

      case LoginNeedsBrowser(:final message, :final url):
        // The credential post hit a bot check. This is the fallback the whole
        // login design exists for.
        final proceed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Browser check needed'),
            content: Text(
              '$message\n\n'
              '${PlatformCaps.hasEmbeddedWebView || chromeLoginAvailable ? 'Open the site in a browser to clear it?' : 'Sign in with your own browser and import the session?'}',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Not now'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Continue'),
              ),
            ],
          ),
        );
        if (proceed == true && context.mounted) {
          await _browserSignIn(context, startUrl: url);
        }
    }
  }

  Future<void> _browserSignIn(BuildContext context, {String? startUrl}) async {
    final controller = Get.find<AccountsController>();

    // Three ways in, best first: the embedded browser. A real Chrome driven
    // over the DevTools protocol, which can hand back the HttpOnly session
    // cookie the embedded one would have. And pasting the header by hand.
    final imported = PlatformCaps.hasEmbeddedWebView
        ? await showWebViewLogin(context, source: source, startUrl: startUrl)
        : await (showChromeLogin(context, source: source, startUrl: startUrl) ??
              showCookieImport(context, source: source));

    if (!imported || !context.mounted) return;

    final ok = await controller.confirmWebViewSession(source);
    if (!context.mounted) return;
    _toast(
      context,
      ok
          ? 'Signed in to ${source.displayName}'
          : 'No session found, try signing in again',
    );
  }

  Future<void> _refresh(BuildContext context) async {
    final controller = Get.find<AccountsController>();
    final ok = await controller.refreshSession(source);
    if (!context.mounted) return;
    _toast(context, ok ? 'Session is good' : 'Session has expired');
  }

  Future<void> _signOut(BuildContext context) async {
    await Get.find<AccountsController>().signOut(source);
    if (!context.mounted) return;
    _toast(context, 'Signed out of ${source.displayName}');
  }

  static void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _Credentials {
  const _Credentials(this.username, this.password, this.remember);
  final String username;
  final String password;
  final bool remember;
}

class _CredentialsDialog extends StatefulWidget {
  const _CredentialsDialog({required this.source});

  final NovelSource source;

  @override
  State<_CredentialsDialog> createState() => _CredentialsDialogState();
}

class _CredentialsDialogState extends State<_CredentialsDialog> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _remember = true;
  bool _obscure = true;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Sign in to ${widget.source.displayName}'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _username,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(
                labelText: 'Email or username',
                prefixIcon: Icon(Icons.alternate_email),
              ),
            ),
            const SizedBox(height: Gap.md),
            TextField(
              controller: _password,
              obscureText: _obscure,
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  tooltip: _obscure ? 'Show password' : 'Hide password',
                  icon: Icon(
                    _obscure ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            const SizedBox(height: Gap.sm),
            CheckboxListTile(
              value: _remember,
              onChanged: (v) => setState(() => _remember = v ?? false),
              title: const Text('Remember password'),
              subtitle: const Text(
                'Stored in the system keychain, never in the app database.',
              ),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Sign in')),
      ],
    );
  }

  void _submit() {
    if (_username.text.trim().isEmpty || _password.text.isEmpty) return;
    Navigator.of(
      context,
    ).pop(_Credentials(_username.text.trim(), _password.text, _remember));
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.primaryContainer,
      margin: const EdgeInsets.only(bottom: Gap.md),
      child: Padding(
        padding: const EdgeInsets.all(Gap.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: theme.colorScheme.onPrimaryContainer),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
