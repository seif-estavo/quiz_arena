import 'package:cloud_firestore/cloud_firestore.dart';

import '../../logic/leaderboard_boards.dart';
import '../../models/leaderboard_entry.dart';
import '../repositories/leaderboard_repository.dart';
import 'cloud_errors.dart';

class LeaderboardCloudSource implements LeaderboardRepository {
  LeaderboardCloudSource(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _entries(String board) =>
      _db.collection('leaderboards').doc(board).collection('entries');

  @override
  Future<void> submit({
    required String uid,
    required String matchId,
    required int score,
    required DateTime completedAt,
  }) {
    return guardCloud(() async {
      for (final board in [globalBoard, weeklyBoard(completedAt)]) {
        final entry = _entries(board).doc(uid);
        // Read and write together, so a lower score arriving late from
        // another phone cannot replace a higher one.
        await _db.runTransaction<void>((transaction) async {
          final saved = await transaction.get(entry);
          if (saved.exists && (saved.data()!['score'] as int) >= score) return;
          final profile = await transaction.get(
            _db.collection('users').doc(uid),
          );
          transaction.set(entry, {
            'nickname': profile.data()!['nickname'],
            'score': score,
            'matchId': matchId,
          });
        });
      }
    });
  }

  @override
  Future<List<LeaderboardEntry>> top(String board) {
    return guardCloud(() async {
      final result = await _entries(board)
          .orderBy('score', descending: true)
          .limit(20)
          .get();
      return [
        for (final document in result.docs)
          LeaderboardEntry(
            nickname: document.data()['nickname'] as String,
            score: document.data()['score'] as int,
          ),
      ];
    });
  }
}
