import 'dart:math';

import '../models/game_mode.dart';

/// The rules the task sheet leaves to the team, all in one place.
class GameRules {
  static const difficulties = ['Easy', 'Medium', 'Hard'];
  static const secondsPerQuestion = 30;
  static const basePoints = 100;
  static const maxTimeBonus = 100;

  /// Each correct answer in a row adds 10%, up to 50%.
  static const streakStep = 0.1;
  static const maxStreakSteps = 5;

  static const dailyQuestionCount = 10;
  static const dailyDifficulty = 'Medium';

  /// Points for a correct answer. [streak] counts the correct answers given
  /// in a row before this one.
  static int points({required int secondsLeft, required int streak}) {
    final timeBonus = maxTimeBonus * secondsLeft / secondsPerQuestion;
    final multiplier = 1 + streakStep * min(streak, maxStreakSteps);
    return ((basePoints + timeBonus) * multiplier).round();
  }

  /// Custom packs and pass-and-play stay off the leaderboards.
  static bool countsForLeaderboard(GameMode mode) =>
      mode == GameMode.solo || mode == GameMode.daily;

  /// Results that have to reach the cloud.
  static bool needsUpload(GameMode mode) =>
      countsForLeaderboard(mode) || mode == GameMode.challenge;
}
