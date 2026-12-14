import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/repositories/challenge_repository.dart';
import '../models/friend_challenge.dart';

/// The player's sent and received challenges, kept up to date.
class ChallengesViewModel extends ChangeNotifier {
  ChallengesViewModel(ChallengeRepository challenges, String uid) {
    _subscription = challenges
        .watch(uid)
        .listen(
          (list) {
            _all = list;
            _isLoading = false;
            _errorMessage = null;
            notifyListeners();
          },
          onError: (Object error) {
            debugPrint('Loading challenges failed: $error');
            _isLoading = false;
            _errorMessage = 'Could not load your challenges.';
            notifyListeners();
          },
        );
  }

  late final StreamSubscription<List<FriendChallenge>> _subscription;
  List<FriendChallenge> _all = const [];
  bool _showReceived = true;
  bool _isLoading = true;
  String? _errorMessage;

  bool get showReceived => _showReceived;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<FriendChallenge> get challenges =>
      _all.where((item) => item.isReceived == _showReceived).toList();

  void show({required bool received}) {
    _showReceived = received;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
