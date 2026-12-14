import 'package:sqflite_sqlcipher/sqflite.dart';

import '../../logic/game_rules.dart';
import '../../models/game_mode.dart';
import '../../models/match_answer.dart';
import '../../models/match_record.dart';
import '../repositories/match_repository.dart';

class MatchLocalSource implements MatchRepository {
  MatchLocalSource(this._db);

  final Database _db;

  @override
  Future<void> saveFinishedMatch(
    MatchRecord match, {
    required String playerId,
  }) {
    // Everything inside a transaction is saved together or not at all.
    return _db.transaction((txn) async {
      final saved = await txn.query(
        'matches',
        where: 'id = ?',
        whereArgs: [match.id],
      );
      // Already saved: do not add it or queue its score a second time.
      if (saved.isNotEmpty) return;

      await txn.insert('matches', {
        'id': match.id,
        'player_id': playerId,
        'mode': match.mode.name,
        'category': match.category,
        'difficulty': match.difficulty,
        'score': match.score,
        'completed_at': match.completedAt.millisecondsSinceEpoch,
      });
      for (var index = 0; index < match.answers.length; index++) {
        final answer = match.answers[index];
        await txn.insert('match_answers', {
          'match_id': match.id,
          'question_index': index,
          'question': answer.question,
          'chosen_answer': answer.chosenAnswer,
          'correct_answer': answer.correctAnswer,
          'is_correct': answer.isCorrect ? 1 : 0,
          'time_taken_seconds': answer.timeTakenSeconds,
        });
      }
      if (GameRules.needsUpload(match.mode)) {
        await txn.insert('pending_scores', {'match_id': match.id});
      }
    });
  }

  @override
  Future<List<MatchRecord>> getHistory(String playerId) async {
    // Two queries in total, however many matches the player has.
    final answerRows = await _db.rawQuery(
      '''
      SELECT a.* FROM match_answers a
      JOIN matches m ON m.id = a.match_id
      WHERE m.player_id = ?
      ORDER BY a.match_id, a.question_index''',
      [playerId],
    );
    final answers = <String, List<MatchAnswer>>{};
    for (final row in answerRows) {
      answers
          .putIfAbsent(row['match_id'] as String, () => [])
          .add(
            MatchAnswer(
              question: row['question'] as String,
              chosenAnswer: row['chosen_answer'] as String?,
              correctAnswer: row['correct_answer'] as String,
              timeTakenSeconds: row['time_taken_seconds'] as int,
            ),
          );
    }

    final matchRows = await _db.query(
      'matches',
      where: 'player_id = ?',
      whereArgs: [playerId],
      orderBy: 'completed_at DESC',
    );
    return [
      for (final row in matchRows)
        MatchRecord(
          id: row['id'] as String,
          category: row['category'] as String,
          difficulty: row['difficulty'] as String,
          mode: GameMode.values.byName(row['mode'] as String),
          completedAt: DateTime.fromMillisecondsSinceEpoch(
            row['completed_at'] as int,
          ),
          score: row['score'] as int,
          answers: answers[row['id']] ?? [],
        ),
    ];
  }
}
