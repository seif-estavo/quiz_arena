import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/repositories/challenge_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../logic/challenge_events.dart';
import '../models/friend_challenge.dart';
import 'notification_router.dart';
import 'notification_service.dart';

/// Notifies about new challenges and results while the app is running.
/// Without a paid server, nothing can reach a phone whose app is closed.
class ChallengeWatcher {
  ChallengeWatcher({
    required this._challenges,
    required this._notifications,
    required this._settings,
    required this._router,
  });

  final ChallengeRepository _challenges;
  final NotificationService _notifications;
  final SettingsRepository _settings;
  final NotificationRouter _router;

  StreamSubscription<List<FriendChallenge>>? _subscription;
  String? _uid;
  Future<void> _work = Future.value();

  /// Call whenever the signed-in account changes. Null stops watching.
  void follow(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _subscription?.cancel();
    _subscription = null;
    _router.challenges = const [];
    if (uid == null) return;
    _subscription = _challenges
        .watch(uid)
        .listen(
          // One update at a time, so nothing is announced twice.
          (list) => _work = _work.then((_) => _announce(uid, list)),
          onError: (Object error) => debugPrint('Challenges: $error'),
        );
  }

  Future<void> _announce(String uid, List<FriendChallenge> list) async {
    _router.challenges = list;
    final key = 'notified_$uid';
    final shown = await _settings.readSet(key);
    for (final event in newChallengeEvents(list, shown)) {
      await _notifications.show(
        // Ids below 100 are kept for reminders.
        id: 100 + (event.key.hashCode & 0x3fffffff),
        title: event.title,
        body: event.body,
        payload: 'challenge:${event.challengeId}',
      );
      shown.add(event.key);
    }
    await _settings.writeSet(key, shown);
  }
}
