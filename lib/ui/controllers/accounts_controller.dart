import 'package:get/get.dart';

import '../../app_services.dart';
import '../../core/failures.dart';
import '../../core/log.dart';
import '../../data/db/app_database.dart';
import '../../sources/novel_source.dart';

/// Outcome of a credential login, so the UI knows whether to show an error or
/// offer the WebView.
sealed class LoginResult {
  const LoginResult();
}

class LoginSucceeded extends LoginResult {
  const LoginSucceeded(this.displayName);
  final String? displayName;
}

class LoginRejected extends LoginResult {
  const LoginRejected(this.message);
  final String message;
}

/// The site wants a browser check. [url] is where to send the WebView.
class LoginNeedsBrowser extends LoginResult {
  const LoginNeedsBrowser(this.message, this.url);
  final String message;
  final String url;
}

class AccountsController extends GetxController {
  final _services = AppServices.instance;

  final accounts = <AccountRow>[].obs;
  final busySourceId = RxnString();

  @override
  void onInit() {
    super.onInit();
    accounts.bindStream(_services.accounts.watchAccounts());
  }

  List<NovelSource> get sources => _services.sources.all;

  bool get keychainAvailable => _services.accounts.keychainAvailable;

  AccountRow? accountFor(String sourceId) {
    for (final account in accounts) {
      if (account.sourceId == sourceId) return account;
    }
    return null;
  }

  /// Tries a direct credential login against the site's own auth endpoint.
  Future<LoginResult> login(
    NovelSource source, {
    required String username,
    required String password,
    required bool remember,
  }) async {
    busySourceId.value = source.id;
    try {
      final account = await source.login(username, password);
      await _services.accounts.recordLogin(
        source.id,
        username: username,
        displayName: account.displayName,
        rememberPassword: remember,
        password: password,
      );
      return LoginSucceeded(account.displayName);
    } on LoginFailure catch (e) {
      final url = e.challengeUrl;
      if (url != null) return LoginNeedsBrowser(e.message, url);
      await _services.accounts.recordStatus(
        source.id,
        AccountStatus.loggedOut,
        error: e.message,
      );
      return LoginRejected(e.message);
    } on ChallengeRequiredFailure catch (e) {
      return LoginNeedsBrowser(e.message, e.challengeUrl);
    } on SourceFailure catch (e) {
      return LoginRejected(e.message);
    } catch (e) {
      Log.error('accounts', 'Login blew up', e);
      return LoginRejected('$e');
    } finally {
      busySourceId.value = null;
    }
  }

  /// Called after the WebView login closes. Checks whether the cookies it left
  /// behind actually amount to a session.
  Future<bool> confirmWebViewSession(
    NovelSource source, {
    String username = '',
  }) async {
    busySourceId.value = source.id;
    try {
      final account = await source.currentAccount();
      if (account == null) {
        await _services.accounts.recordStatus(
          source.id,
          AccountStatus.loggedOut,
          error: 'No session found after the browser login',
        );
        return false;
      }
      await _services.accounts.recordLogin(
        source.id,
        username: username.isEmpty ? (account.displayName ?? '') : username,
        displayName: account.displayName,
        rememberPassword: false,
      );
      return true;
    } catch (e) {
      Log.warn('accounts', 'Could not confirm the browser session', e);
      return false;
    } finally {
      busySourceId.value = null;
    }
  }

  /// Re-checks a stored session, and silently signs back in when the password
  /// was remembered and the cookie has lapsed.
  ///
  /// Not called `refresh` because `GetxController` already has one with a different
  /// signature.
  Future<bool> refreshSession(NovelSource source) async {
    busySourceId.value = source.id;
    try {
      final account = await source.currentAccount();
      if (account != null) {
        await _services.accounts.recordStatus(
          source.id,
          AccountStatus.loggedIn,
        );
        return true;
      }

      final row = accountFor(source.id);
      if (row == null || !row.hasStoredPassword) {
        if (row != null) {
          await _services.accounts.recordStatus(
            source.id,
            AccountStatus.expired,
          );
        }
        return false;
      }

      final password = await _services.accounts.storedPassword(source.id);
      if (password == null) {
        await _services.accounts.recordStatus(source.id, AccountStatus.expired);
        return false;
      }

      final result = await login(
        source,
        username: row.username,
        password: password,
        remember: true,
      );
      return result is LoginSucceeded;
    } finally {
      busySourceId.value = null;
    }
  }

  Future<void> signOut(NovelSource source) async {
    await source.logout();
    await _services.accounts.forget(source.id);
  }
}
