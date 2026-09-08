import 'package:drift/drift.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/log.dart';
import '../db/app_database.dart';

/// Account rows plus the passwords that back them.
///
/// The password never touches the database. It goes to the OS keychain
/// (Keystore on Android, libsecret on Linux) and the row only records that one
/// exists, so a leaked database file gives up nothing but usernames.
class AccountRepo {
  AccountRepo(this._db, {FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final AppDatabase _db;
  final FlutterSecureStorage _storage;

  /// Set once a keychain call has thrown. On a headless Linux box there is no
  /// Secret Service running and every call fails; the app stays usable, it
  /// just cannot remember passwords.
  bool _keychainBroken = false;

  bool get keychainAvailable => !_keychainBroken;

  Stream<List<AccountRow>> watchAccounts() => _db.select(_db.accounts).watch();

  Future<AccountRow?> forSource(String sourceId) =>
      (_db.select(_db.accounts)..where((a) => a.sourceId.equals(sourceId)))
          .getSingleOrNull();

  Stream<AccountRow?> watchSource(String sourceId) =>
      (_db.select(_db.accounts)..where((a) => a.sourceId.equals(sourceId)))
          .watchSingleOrNull();

  Future<void> recordLogin(
    String sourceId, {
    required String username,
    String? displayName,
    required bool rememberPassword,
    String? password,
  }) async {
    var stored = false;
    if (rememberPassword && password != null && password.isNotEmpty) {
      stored = await _writePassword(sourceId, password);
    } else {
      await _deletePassword(sourceId);
    }

    await _db.into(_db.accounts).insertOnConflictUpdate(
          AccountsCompanion.insert(
            sourceId: sourceId,
            username: Value(username),
            displayName: Value(displayName),
            status: const Value(AccountStatus.loggedIn),
            hasStoredPassword: Value(stored),
            lastVerifiedAt: Value(DateTime.now()),
            lastError: const Value(null),
          ),
        );
  }

  Future<void> recordStatus(
    String sourceId,
    AccountStatus status, {
    String? error,
  }) async {
    final existing = await forSource(sourceId);
    if (existing == null) {
      await _db.into(_db.accounts).insert(
            AccountsCompanion.insert(
              sourceId: sourceId,
              status: Value(status),
              lastError: Value(error),
            ),
          );
      return;
    }
    await (_db.update(_db.accounts)..where((a) => a.id.equals(existing.id)))
        .write(
      AccountsCompanion(
        status: Value(status),
        lastError: Value(error),
        lastVerifiedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> forget(String sourceId) async {
    await _deletePassword(sourceId);
    await (_db.delete(_db.accounts)..where((a) => a.sourceId.equals(sourceId)))
        .go();
  }

  /// Returns the remembered password, or null when there is none or the
  /// keychain is unavailable.
  Future<String?> storedPassword(String sourceId) async {
    if (_keychainBroken) return null;
    try {
      return await _storage.read(key: _key(sourceId));
    } catch (e) {
      _markBroken(e);
      return null;
    }
  }

  Future<bool> _writePassword(String sourceId, String password) async {
    if (_keychainBroken) return false;
    try {
      await _storage.write(key: _key(sourceId), value: password);
      return true;
    } catch (e) {
      _markBroken(e);
      return false;
    }
  }

  Future<void> _deletePassword(String sourceId) async {
    if (_keychainBroken) return;
    try {
      await _storage.delete(key: _key(sourceId));
    } catch (e) {
      _markBroken(e);
    }
  }

  void _markBroken(Object error) {
    if (_keychainBroken) return;
    _keychainBroken = true;
    Log.warn(
      'accounts',
      'OS keychain unavailable — passwords will not be remembered. '
          'On Linux this usually means libsecret or a keyring daemon is missing.',
      error,
    );
  }

  static String _key(String sourceId) => 'novelmas.password.$sourceId';
}
