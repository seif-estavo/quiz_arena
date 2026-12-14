import 'dart:math';

import 'package:sqflite_sqlcipher/sqflite.dart';

import '../../models/player.dart';
import '../repositories/player_repository.dart';

class PlayerLocalSource implements PlayerRepository {
  PlayerLocalSource(this._db);

  final Database _db;

  @override
  Future<Player> guest() {
    return _db.transaction((txn) async {
      final guest = await _findGuest(txn);
      return guest ?? await _insert(txn, nickname: 'Guest');
    });
  }

  @override
  Future<Player> forAccount({required String uid, String? nickname}) {
    return _db.transaction((txn) async {
      final player = await _findAccount(txn, uid);
      if (player == null) {
        return _insert(txn, nickname: nickname ?? 'Player', uid: uid);
      }
      if (nickname == null || nickname == player.nickname) return player;
      return _update(txn, id: player.id, uid: uid, nickname: nickname);
    });
  }

  @override
  Future<Player> claimGuest({required String uid, required String nickname}) {
    return _db.transaction((txn) async {
      final player = await _findAccount(txn, uid) ?? await _findGuest(txn);
      if (player == null) return _insert(txn, nickname: nickname, uid: uid);
      // The id stays the same, so saved matches still point to this player.
      return _update(txn, id: player.id, uid: uid, nickname: nickname);
    });
  }

  Future<Player?> _findGuest(Transaction txn) async {
    final rows = await txn.query(
      'players',
      where: 'firebase_uid IS NULL',
      limit: 1,
    );
    return rows.isEmpty ? null : _fromRow(rows.first);
  }

  Future<Player?> _findAccount(Transaction txn, String uid) async {
    final rows = await txn.query(
      'players',
      where: 'firebase_uid = ?',
      whereArgs: [uid],
    );
    return rows.isEmpty ? null : _fromRow(rows.first);
  }

  Future<Player> _insert(
    Transaction txn, {
    required String nickname,
    String? uid,
  }) async {
    final player = Player(id: _newId(), nickname: nickname, firebaseUid: uid);
    await txn.insert('players', {
      'id': player.id,
      'firebase_uid': uid,
      'nickname': nickname,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
    return player;
  }

  Future<Player> _update(
    Transaction txn, {
    required String id,
    required String uid,
    required String nickname,
  }) async {
    await txn.update(
      'players',
      {'firebase_uid': uid, 'nickname': nickname},
      where: 'id = ?',
      whereArgs: [id],
    );
    return Player(id: id, nickname: nickname, firebaseUid: uid);
  }

  Player _fromRow(Map<String, Object?> row) {
    return Player(
      id: row['id'] as String,
      nickname: row['nickname'] as String,
      firebaseUid: row['firebase_uid'] as String?,
    );
  }

  String _newId() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }
}
