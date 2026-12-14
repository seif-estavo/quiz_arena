import 'package:quiz_arena/data/repositories/settings_repository.dart';
import 'package:quiz_arena/services/notification_service.dart';
import 'package:quiz_arena/services/voice_service.dart';

/// Records what would be spoken, and "hears" whatever [heard] holds.
class FakeVoiceService implements VoiceService {
  final spoken = <String>[];
  String? heard;

  @override
  Future<void> speak(String text) async => spoken.add(text);

  @override
  Future<void> stop() async {}

  @override
  Future<String?> listen() async => heard;
}

class FakeNotificationService implements NotificationService {
  final shown = <String>[];
  final scheduled = <int, DateTime>{};

  @override
  Future<void> requestPermission() async {}

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    required String payload,
  }) async => shown.add(payload);

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required String payload,
    required DateTime at,
    bool everyDay = false,
  }) async => scheduled[id] = at;

  @override
  Future<void> cancel(int id) async => scheduled.remove(id);
}

class FakeSettingsRepository implements SettingsRepository {
  final values = <String, bool>{};
  final sets = <String, Set<String>>{};

  @override
  Future<bool> read(String key, {required bool fallback}) async =>
      values[key] ?? fallback;

  @override
  Future<void> write(String key, bool value) async => values[key] = value;

  @override
  Future<Set<String>> readSet(String key) async => {...?sets[key]};

  @override
  Future<void> writeSet(String key, Set<String> values) async =>
      sets[key] = values;
}
