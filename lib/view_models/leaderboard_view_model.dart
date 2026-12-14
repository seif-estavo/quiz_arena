import 'package:flutter/foundation.dart';

import '../data/repositories/leaderboard_repository.dart';
import '../logic/leaderboard_boards.dart';
import '../models/cloud_failure.dart';
import '../models/leaderboard_entry.dart';

class LeaderboardViewModel extends ChangeNotifier {
  LeaderboardViewModel(this._leaderboards);

  final LeaderboardRepository _leaderboards;

  List<LeaderboardEntry> _entries = const [];
  bool _showWeekly = false;
  bool _isLoading = false;
  String? _errorMessage;
  int _request = 0;
  bool _isDisposed = false;

  List<LeaderboardEntry> get entries => _entries;
  bool get showWeekly => _showWeekly;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> show({required bool weekly}) async {
    final request = ++_request;
    _showWeekly = weekly;
    _isLoading = true;
    _errorMessage = null;
    _entries = const [];
    notifyListeners();
    try {
      final entries = await _leaderboards.top(
        weekly ? weeklyBoard(DateTime.now()) : globalBoard,
      );
      // The player may have switched boards while this one was loading.
      if (request != _request) return;
      _entries = entries;
    } on CloudFailure catch (failure) {
      if (request != _request) return;
      _errorMessage = failure.message;
    }
    _isLoading = false;
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (!_isDisposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
