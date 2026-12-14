import 'package:flutter/foundation.dart';

import '../data/repositories/auth_repository.dart';
import '../data/repositories/player_repository.dart';
import '../models/player.dart';

/// Who is playing, and the state of the sign-in forms.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel({required this._auth, required this._players});

  final AuthRepository _auth;
  final PlayerRepository _players;

  Player? _player;
  bool _isBusy = false;
  String? _errorMessage;

  Player? get player => _player;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  /// True when an account is still signed in from an earlier launch.
  Future<bool> restoreSession() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    return _run(() async {
      _player = await _players.forAccount(
        uid: user.uid,
        nickname: user.nickname,
      );
    });
  }

  Future<bool> register({
    required String nickname,
    required String email,
    required String password,
  }) {
    return _run(() async {
      final user = await _auth.register(
        email: email.trim(),
        password: password,
        nickname: nickname.trim(),
      );
      _player = await _players.claimGuest(
        uid: user.uid,
        nickname: nickname.trim(),
      );
    });
  }

  Future<bool> signIn({required String email, required String password}) {
    return _run(() async {
      final user = await _auth.signIn(email: email.trim(), password: password);
      _player = await _players.forAccount(
        uid: user.uid,
        nickname: user.nickname,
      );
    });
  }

  Future<bool> sendPasswordReset(String email) {
    return _run(() => _auth.sendPasswordReset(email.trim()));
  }

  Future<bool> continueAsGuest() {
    return _run(() async {
      _player = await _players.guest();
    });
  }

  Future<bool> signOut() {
    return _run(() async {
      await _auth.signOut();
      _player = null;
    });
  }

  /// Runs one action at a time and turns failures into a message.
  Future<bool> _run(Future<void> Function() action) async {
    if (_isBusy) return false;
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AuthFailure catch (failure) {
      _errorMessage = failure.message;
      return false;
    } catch (error) {
      debugPrint('Account action failed: $error');
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }
}
