import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:quiz_arena/data/repositories/auth_repository.dart';
import 'package:quiz_arena/data/repositories/challenge_repository.dart';
import 'package:quiz_arena/data/repositories/leaderboard_repository.dart';
import 'package:quiz_arena/data/repositories/pack_repository.dart';
import 'package:quiz_arena/data/repositories/player_repository.dart';
import 'package:quiz_arena/data/repositories/profile_repository.dart';
import 'package:quiz_arena/data/repositories/trivia_repository.dart';
import 'package:quiz_arena/services/notification_router.dart';
import 'package:quiz_arena/services/notification_service.dart';
import 'package:quiz_arena/services/voice_service.dart';
import 'package:quiz_arena/view_models/settings_view_model.dart';
import 'package:quiz_arena/models/player.dart';
import 'package:quiz_arena/view_models/auth_view_model.dart';
import 'package:quiz_arena/view_models/progress_view_model.dart';

import 'fake_cloud.dart';
import 'fake_device.dart';
import 'fake_trivia.dart';

/// Accounts kept in memory, standing in for Firebase Auth.
class FakeAuthRepository implements AuthRepository {
  final _passwords = <String, String>{};
  final _users = <String, AuthUser>{};
  final resetRequests = <String>[];
  int _created = 1;

  /// When set, sign-in waits for it, so a test can look at the busy state.
  Completer<void>? hold;

  @override
  AuthUser? currentUser;

  @override
  Future<AuthUser> register({
    required String email,
    required String password,
  }) async {
    if (_users.containsKey(email)) {
      throw const AuthFailure('An account with this email already exists.');
    }
    _passwords[email] = password;
    return currentUser = _users[email] = AuthUser(uid: 'account-${_created++}');
  }

  @override
  Future<void> saveNickname(String nickname) async {
    final email = _emailOf(currentUser!);
    currentUser = _users[email] = AuthUser(
      uid: currentUser!.uid,
      nickname: nickname,
    );
  }

  @override
  Future<void> deleteAccount() async {
    final email = _emailOf(currentUser!);
    _users.remove(email);
    _passwords.remove(email);
    currentUser = null;
  }

  String _emailOf(AuthUser user) =>
      _users.entries.firstWhere((entry) => entry.value.uid == user.uid).key;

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

/// Reserved nicknames kept in memory, standing in for Firestore.
class FakeProfileRepository implements ProfileRepository {
  final _owners = <String, String>{};
  final _names = <String, String>{};

  @override
  Future<void> claimNickname({
    required String uid,
    required String nickname,
  }) async {
    final key = nickname.toLowerCase();
    if (_owners.containsKey(key) && _owners[key] != uid) {
      throw const AuthFailure('That nickname is taken.');
    }
    _owners[key] = uid;
    _names[uid] = nickname;
  }

  @override
  Future<String?> nicknameOf(String uid) async => _names[uid];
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

AuthViewModel fakeAccount([
  FakeAuthRepository? auth,
  FakeProfileRepository? profiles,
]) => AuthViewModel(
  auth: auth ?? FakeAuthRepository(),
  players: FakePlayerRepository(),
  profiles: profiles ?? FakeProfileRepository(),
);

/// Puts the shared objects above [child], as main.dart does.
Widget withFakes(
  Widget child, {
  FakeAuthRepository? auth,
  FakeTriviaRepository? trivia,
  FakeMatchRepository? matches,
  FakeChallengeRepository? challenges,
  FakePackRepository? packs,
  bool signedIn = false,
  FakeVoiceService? voice,
  FakeSettingsRepository? settings,
}) {
  return MultiProvider(
    providers: [
      Provider<TriviaRepository>.value(value: trivia ?? FakeTriviaRepository()),
      Provider<LeaderboardRepository>.value(value: FakeLeaderboardRepository()),
      Provider<ChallengeRepository>.value(
        value: challenges ?? FakeChallengeRepository(),
      ),
      Provider<PackRepository>.value(value: packs ?? FakePackRepository()),
      Provider<VoiceService>.value(value: voice ?? FakeVoiceService()),
      Provider<NotificationService>.value(value: FakeNotificationService()),
      Provider<NotificationRouter>(create: (_) => NotificationRouter()),
      ChangeNotifierProvider(
        create: (_) => SettingsViewModel(settings ?? FakeSettingsRepository()),
      ),
      ChangeNotifierProvider(
        lazy: !signedIn,
        create: (_) {
          if (!signedIn) return fakeAccount(auth);
          final account = auth ?? FakeAuthRepository();
          account.currentUser = const AuthUser(
            uid: 'account-1',
            nickname: 'Yousif',
          );
          return fakeAccount(account)..restoreSession();
        },
      ),
      ChangeNotifierProvider(
        create: (_) => ProgressViewModel(matches ?? FakeMatchRepository()),
      ),
    ],
    child: child,
  );
}
