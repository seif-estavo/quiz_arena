import 'package:flutter/material.dart';

import '../views/challenges/challenge_details_screen.dart';
import '../views/challenges/challenges_screen.dart';
import '../views/home/daily_challenge_screen.dart';
import '../models/friend_challenge.dart';

/// Opens the screen a tapped notification is about. A tap that arrives before
/// Home is showing waits for it.
class NotificationRouter {
  final navigatorKey = GlobalKey<NavigatorState>();

  /// The latest challenges, to open one by its id.
  List<FriendChallenge> challenges = const [];

  String? _waiting;
  bool _isHomeReady = false;

  void open(String payload) {
    final navigator = navigatorKey.currentState;
    if (!_isHomeReady || navigator == null) {
      _waiting = payload;
      return;
    }
    navigator.push(
      MaterialPageRoute<void>(builder: (context) => _screenFor(payload)),
    );
  }

  void homeReady() {
    _isHomeReady = true;
    final payload = _waiting;
    _waiting = null;
    if (payload != null) open(payload);
  }

  Widget _screenFor(String payload) {
    if (payload == 'daily') return const DailyChallengeScreen();
    final id = payload.replaceFirst('challenge:', '');
    final challenge = challenges.where((item) => item.id == id).firstOrNull;
    return challenge == null
        ? const ChallengesScreen()
        : ChallengeDetailsScreen(challenge: challenge);
  }
}
