import 'package:flutter_test/flutter_test.dart';
import 'package:novelmas/data/repos/settings_repo.dart';
import 'package:novelmas/net/settings_adblock_store.dart';

void main() {
  test('reads nothing when unset or damaged, round trips a state', () async {
    final settings = _FakeSettings();
    final store = SettingsAdblockStore(settings);

    expect(await store.read(), isNull);

    settings.value = 'not json';
    expect(await store.read(), isNull);

    await store.write({'enabled': false, 'paused': ['example.com']});
    expect(await store.read(), {
      'enabled': false,
      'paused': ['example.com'],
    });
  });
}

class _FakeSettings implements SettingsRepo {
  String? value;

  @override
  String? get adblockState => value;

  @override
  Future<void> setAdblockState(String json) async => value = json;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
