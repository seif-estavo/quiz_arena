import 'package:shared_preferences/shared_preferences.dart';

import '../repositories/settings_repository.dart';

class PreferencesSettings implements SettingsRepository {
  final _preferences = SharedPreferencesAsync();

  @override
  Future<bool> read(String key, {required bool fallback}) async =>
      await _preferences.getBool(key) ?? fallback;

  @override
  Future<void> write(String key, bool value) =>
      _preferences.setBool(key, value);

  @override
  Future<Set<String>> readSet(String key) async => {
    ...?await _preferences.getStringList(key),
  };

  @override
  Future<void> writeSet(String key, Set<String> values) =>
      _preferences.setStringList(key, values.toList());
}
