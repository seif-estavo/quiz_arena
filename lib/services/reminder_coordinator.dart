import 'package:clock/clock.dart';

import '../logic/reminders.dart';
import '../view_models/progress_view_model.dart';
import '../view_models/settings_view_model.dart';
import 'notification_service.dart';

/// Keeps the scheduled reminders in step with the settings and the games
/// played.
class ReminderCoordinator {
  ReminderCoordinator(this._notifications, this._settings, this._progress) {
    _settings.addListener(update);
    _progress.addListener(update);
  }

  static const dailyId = 1;
  static const streakId = 2;

  final NotificationService _notifications;
  final SettingsViewModel _settings;
  final ProgressViewModel _progress;

  Future<void> update() async {
    final now = clock.now();

    if (_settings.dailyReminder) {
      await _notifications.schedule(
        id: dailyId,
        title: 'Today’s challenge is ready',
        body: 'Ten fresh questions are waiting.',
        payload: 'daily',
        at: nextAt(now, dailyReminderHour),
        everyDay: true,
      );
    } else {
      await _notifications.cancel(dailyId);
    }

    final warning = _settings.streakReminder
        ? streakWarningTime(
            now,
            _progress.history.map((match) => match.completedAt),
          )
        : null;
    if (warning == null) {
      await _notifications.cancel(streakId);
    } else {
      await _notifications.schedule(
        id: streakId,
        title: 'Your streak is about to end',
        body: 'Play one game tonight to keep it.',
        payload: 'daily',
        at: warning,
      );
    }
  }
}
