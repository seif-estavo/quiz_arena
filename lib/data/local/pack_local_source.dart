import 'dart:convert';

import 'package:sqflite_sqlcipher/sqflite.dart';

import '../../models/pack_question.dart';
import '../../models/question_pack.dart';

/// A shared pack with changes that still have to reach the cloud.
class PendingPack {
  const PendingPack({required this.pack, required this.updatedAt});

  final QuestionPack pack;
  final int updatedAt;
}

class PackLocalSource {
  PackLocalSource(this._db);

  final Database _db;

  /// Packs owned by [playerId] and packs downloaded by anyone on the phone.
  Future<List<QuestionPack>> packsFor(String playerId) async {
    final rows = await _db.query(
      'question_packs',
      where: 'owner_id = ? OR owner_id IS NULL',
      whereArgs: [playerId],
      orderBy: 'updated_at DESC',
    );
    return [for (final row in rows) await _read(row, playerId)];
  }

  /// Saves the pack and, in the same transaction, marks it for upload. A pack
  /// that is made private again is marked too, so it gets removed online.
  Future<void> save(QuestionPack pack, {String? ownerId}) {
    return _db.transaction((txn) async {
      final old = await txn.query(
        'question_packs',
        where: 'id = ?',
        whereArgs: [pack.id],
      );
      final wasShared = old.isNotEmpty && old.single['is_shared'] == 1;
      final row = {
        'id': pack.id,
        'owner_id': ownerId,
        'author_nickname': pack.authorNickname,
        'title': pack.title,
        'is_shared': pack.isShared ? 1 : 0,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
        'needs_upload': ownerId != null && (pack.isShared || wasShared) ? 1 : 0,
      };
      if (old.isEmpty) {
        await txn.insert('question_packs', row);
      } else {
        await txn.update(
          'question_packs',
          row,
          where: 'id = ?',
          whereArgs: [pack.id],
        );
      }
      await txn.delete(
        'pack_questions',
        where: 'pack_id = ?',
        whereArgs: [pack.id],
      );
      for (var position = 0; position < pack.questions.length; position++) {
        final question = pack.questions[position];
        await txn.insert('pack_questions', {
          'pack_id': pack.id,
          'position': position,
          'question_text': question.text,
          'options': jsonEncode(question.options),
          'correct_option': question.correctOption,
        });
      }
    });
  }

  Future<List<PendingPack>> pendingFor(String uid) async {
    final rows = await _db.rawQuery(
      '''
      SELECT k.* FROM question_packs k
      JOIN players p ON p.id = k.owner_id
      WHERE k.needs_upload = 1 AND p.firebase_uid = ?''',
      [uid],
    );
    return [
      for (final row in rows)
        PendingPack(
          pack: await _read(row, row['owner_id'] as String),
          updatedAt: row['updated_at'] as int,
        ),
    ];
  }

  /// Leaves the mark in place if the pack changed while it was uploading.
  Future<void> markUploaded(String packId, int updatedAt) => _db.update(
    'question_packs',
    {'needs_upload': 0},
    where: 'id = ? AND updated_at = ?',
    whereArgs: [packId, updatedAt],
  );

  Future<QuestionPack> _read(Map<String, Object?> row, String playerId) async {
    final questions = await _db.query(
      'pack_questions',
      where: 'pack_id = ?',
      whereArgs: [row['id']],
      orderBy: 'position',
    );
    return QuestionPack(
      id: row['id'] as String,
      title: row['title'] as String,
      authorNickname: row['author_nickname'] as String,
      questionCount: questions.length,
      isOwned: row['owner_id'] == playerId,
      isShared: row['is_shared'] == 1,
      questions: [
        for (final question in questions)
          PackQuestion(
            text: question['question_text'] as String,
            options: List<String>.from(
              jsonDecode(question['options'] as String) as List,
            ),
            correctOption: question['correct_option'] as int,
          ),
      ],
    );
  }
}
