import 'package:flutter/foundation.dart';

import '../data/repositories/settings_repository.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel(this._settings);

  final SettingsRepository _settings;

  bool _readAloud = true;
  bool _voiceAnswers = true;
  bool _dailyReminder = false;
  bool _streakReminder = true;

  bool get readAloud => _readAloud;
  bool get voiceAnswers => _voiceAnswers;
  bool get dailyReminder => _dailyReminder;
  bool get streakReminder => _streakReminder;

  Future<void> load() async {
    _readAloud = await _settings.read('read_aloud', fallback: true);
    _voiceAnswers = await _settings.read('voice_answers', fallback: true);
    _dailyReminder = await _settings.read('daily_reminder', fallback: false);
    _streakReminder = await _settings.read('streak_reminder', fallback: true);
    notifyListeners();
  }

  Future<void> setReadAloud(bool value) {
    _readAloud = value;
    return _save('read_aloud', value);
  }

  Future<void> setVoiceAnswers(bool value) {
    _voiceAnswers = value;
    return _save('voice_answers', value);
  }

  Future<void> setDailyReminder(bool value) {
    _dailyReminder = value;
    return _save('daily_reminder', value);
  }

  Future<void> setStreakReminder(bool value) {
    _streakReminder = value;
    return _save('streak_reminder', value);
  }

  Future<void> _save(String key, bool value) {
    notifyListeners();
    return _settings.write(key, value);
  }
}
