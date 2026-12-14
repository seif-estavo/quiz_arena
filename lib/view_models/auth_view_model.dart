import 'package:flutter/foundation.dart';

import '../data/repositories/auth_repository.dart';
import '../data/repositories/player_repository.dart';
import '../data/repositories/profile_repository.dart';
import '../models/player.dart';

/// Who is playing, and the state of the sign-in forms.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel({
    required this._auth,
    required this._players,
    required this._profiles,
  });

  final AuthRepository _auth;
  final PlayerRepository _players;
  final ProfileRepository _profiles;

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
        nickname: await _nicknameFor(user),
      );
    });
  }

  Future<bool> register({
    required String nickname,
    required String email,
    required String password,
  }) {
    final name = nickname.trim();
    return _run(() async {
      final user = await _auth.register(
        email: email.trim(),
        password: password,
      );
      try {
        await _profiles.claimNickname(uid: user.uid, nickname: name);
      } on AuthFailure {
        // Free the email again, so the player can retry with another name.
        await _auth.deleteAccount();
        rethrow;
      }
      await _auth.saveNickname(name);
      _player = await _players.claimGuest(uid: user.uid, nickname: name);
    });
  }

  Future<bool> signIn({required String email, required String password}) {
    return _run(() async {
      final user = await _auth.signIn(email: email.trim(), password: password);
      _player = await _players.forAccount(
        uid: user.uid,
        nickname: await _nicknameFor(user),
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

  Future<String> _nicknameFor(AuthUser user) async {
    if (user.nickname != null) return user.nickname!;
    // Registration was cut off, for example by the app closing.
    var name = await _profiles.nicknameOf(user.uid);
    if (name == null) {
      name = 'Player ${user.uid.substring(0, 6)}';
      await _profiles.claimNickname(uid: user.uid, nickname: name);
    }
    await _auth.saveNickname(name);
    return name;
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
