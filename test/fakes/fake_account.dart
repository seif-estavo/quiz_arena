import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:quiz_arena/data/repositories/auth_repository.dart';
import 'package:quiz_arena/data/repositories/player_repository.dart';
import 'package:quiz_arena/models/player.dart';
import 'package:quiz_arena/view_models/auth_view_model.dart';

/// Accounts kept in memory, standing in for Firebase Auth.
class FakeAuthRepository implements AuthRepository {
  final _passwords = <String, String>{};
  final _users = <String, AuthUser>{};
  final resetRequests = <String>[];

  /// When set, sign-in waits for it, so a test can look at the busy state.
  Completer<void>? hold;

  @override
  AuthUser? currentUser;

  @override
  Future<AuthUser> register({
    required String email,
    required String password,
    required String nickname,
  }) async {
    if (_users.containsKey(email)) {
      throw const AuthFailure('An account with this email already exists.');
    }
    _passwords[email] = password;
    return currentUser = _users[email] = AuthUser(
      uid: 'uid-${_users.length + 1}',
      nickname: nickname,
    );
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    await hold?.future;
    if (_passwords[email] != password) {
      throw const AuthFailure('Wrong email or password.');
    }
    return currentUser = _users[email]!;
  }

  @override
  Future<void> sendPasswordReset(String email) async =>
      resetRequests.add(email);

  @override
  Future<void> signOut() async => currentUser = null;
}

class FakePlayerRepository implements PlayerRepository {
  @override
  Future<Player> guest() async =>
      const Player(id: 'guest-1', nickname: 'Guest');

  @override
  Future<Player> forAccount({required String uid, String? nickname}) async =>
      Player(id: 'p-$uid', nickname: nickname ?? 'Player', firebaseUid: uid);

  @override
  Future<Player> claimGuest({
    required String uid,
    required String nickname,
  }) async => Player(id: 'guest-1', nickname: nickname, firebaseUid: uid);
}

AuthViewModel fakeAccount([FakeAuthRepository? auth]) => AuthViewModel(
  auth: auth ?? FakeAuthRepository(),
  players: FakePlayerRepository(),
);

/// Puts the account state above [child], as main.dart does.
Widget withAccount(Widget child, [FakeAuthRepository? auth]) {
  return ChangeNotifierProvider(create: (_) => fakeAccount(auth), child: child);
}
