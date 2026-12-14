/// Small choices remembered on this phone.
abstract class SettingsRepository {
  Future<bool> read(String key, {required bool fallback});

  Future<void> write(String key, bool value);

  Future<Set<String>> readSet(String key);

  Future<void> writeSet(String key, Set<String> values);
}
