import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';

import '../data/repositories/match_repository.dart';
import '../logic/reporting_metrics.dart';
import '../logic/streak.dart';
import '../models/match_record.dart';

/// The history, accuracy and streak of the current player.
class ProgressViewModel extends ChangeNotifier {
  ProgressViewModel(this._matches, {this.afterSave});

  final MatchRepository _matches;

  /// Runs once a result is saved, to upload it.
  final Future<void> Function()? afterSave;

  String? _playerId;
  List<MatchRecord> _history = const [];

  List<MatchRecord> get history => _history;
  int get streak =>
      currentStreak(_history.map((match) => match.completedAt), clock.now());
  double get accuracyPercent =>
      ReportingMetrics.overallAccuracyPercent(_history);

  MatchRecord? find(String matchId) =>
      _history.where((match) => match.id == matchId).firstOrNull;

  Future<void> load(String? playerId) async {
    if (playerId != _playerId) _history = const [];
    _playerId = playerId;
    final history = playerId == null
        ? <MatchRecord>[]
        : await _matches.getHistory(playerId);
    // The player may have changed while the database was being read.
    if (playerId != _playerId) return;
    _history = history;
    notifyListeners();
  }

  Future<void> record(MatchRecord match, String playerId) async {
    await _matches.saveFinishedMatch(match, playerId: playerId);
    await load(playerId);
    final upload = afterSave;
    if (upload != null) unawaited(upload());
  }
}
