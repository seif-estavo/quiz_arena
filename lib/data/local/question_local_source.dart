import 'dart:convert';
import 'dart:math';

import 'package:sqflite_sqlcipher/sqflite.dart';

import '../../models/trivia_category.dart';
import '../../models/trivia_question.dart';

/// Thrown when the cache cannot fill a game without repeating a question.
class NotEnoughQuestions implements Exception {
  const NotEnoughQuestions(this.available);

  /// How many unused questions of that difficulty are left.
  final int available;
}

/// The questions saved for offline play. Everyone on the phone shares them.
class QuestionLocalSource {
  QuestionLocalSource(this._db);

  final Database _db;

  Future<void> saveCategories(List<TriviaCategory> categories) {
    return _db.transaction((txn) async {
      for (final category in categories) {
        // Insert, then rename: replacing the row would lose its cycle.
        await txn.insert('categories', {
          'id': category.id,
          'name': category.name,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
        await txn.update(
          'categories',
          {'name': category.name},
          where: 'id = ?',
          whereArgs: [category.id],
        );
      }
    });
  }

  Future<List<TriviaCategory>> getCategories() async {
    final rows = await _db.query('categories', orderBy: 'name');
    return [
      for (final row in rows)
        TriviaCategory(id: row['id'] as int, name: row['name'] as String),
    ];
  }

  Future<void> saveQuestions(int categoryId, List<TriviaQuestion> questions) {
    return _db.transaction((txn) async {
      for (final question in questions) {
        // A question we already have keeps its "used" mark.
        await txn.insert('cached_questions', {
          'category_id': categoryId,
          'difficulty': question.difficulty,
          'question_text': question.text,
          'options': jsonEncode(question.options),
          'correct_option': question.correctOption,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
    });
  }

  /// Marks questions that were played straight from the service.
  Future<void> markUsed(int categoryId, List<TriviaQuestion> questions) {
    return _db.transaction((txn) async {
      final category = await txn.query(
        'categories',
        where: 'id = ?',
        whereArgs: [categoryId],
      );
      if (category.isEmpty) return;
      for (final question in questions) {
        await txn.update(
          'cached_questions',
          {'last_used_cycle': category.single['offline_cycle']},
          where: 'category_id = ? AND question_text = ?',
          whereArgs: [categoryId, question.text],
        );
      }
    });
  }

  /// Returns [count] questions and marks them as used.
  ///
  /// No question comes back until every cached question of its category has
  /// been used. Throws [NotEnoughQuestions], and marks nothing, when that rule
  /// leaves too few.
  Future<List<TriviaQuestion>> takeQuestions({
    required int categoryId,
    required String difficulty,
    required int count,
    Random? random,
  }) {
    return _db.transaction((txn) async {
      final categories = await txn.query(
        'categories',
        where: 'id = ?',
        whereArgs: [categoryId],
      );
      if (categories.isEmpty) throw const NotEnoughQuestions(0);
      final category = categories.single;
      var cycle = category['offline_cycle'] as int;

      final pool = await txn.query(
        'cached_questions',
        where: 'category_id = ? AND difficulty = ?',
        whereArgs: [categoryId, difficulty],
      );
      final unused = [
        for (final row in pool)
          if ((row['last_used_cycle'] as int) < cycle) row,
      ]..shuffle(random);
      final chosen = unused.take(count).toList();

      Future<void> markUsed(List<Map<String, Object?>> rows) async {
        for (final row in rows) {
          await txn.update(
            'cached_questions',
            {'last_used_cycle': cycle},
            where: 'id = ?',
            whereArgs: [row['id']],
          );
        }
      }

      if (chosen.length == count) {
        await markUsed(chosen);
      } else {
        // A new cycle may start only if no other difficulty is still waiting.
        final waiting = await txn.query(
          'cached_questions',
          where: 'category_id = ? AND difficulty != ? AND last_used_cycle < ?',
          whereArgs: [categoryId, difficulty, cycle],
          limit: 1,
        );
        if (waiting.isNotEmpty || pool.length < count) {
          throw NotEnoughQuestions(unused.length);
        }

        // Finish the old cycle, then fill the rest from the new one.
        await markUsed(chosen);
        final ids = {for (final row in chosen) row['id']};
        final others = [
          for (final row in pool)
            if (!ids.contains(row['id'])) row,
        ]..shuffle(random);
        final rest = others.take(count - chosen.length).toList();

        cycle++;
        await txn.update(
          'categories',
          {'offline_cycle': cycle},
          where: 'id = ?',
          whereArgs: [categoryId],
        );
        await markUsed(rest);
        chosen.addAll(rest);
      }

      return [
        for (final row in chosen)
          TriviaQuestion(
            text: row['question_text'] as String,
            category: category['name'] as String,
            difficulty: row['difficulty'] as String,
            options: List<String>.from(
              jsonDecode(row['options'] as String) as List,
            ),
            correctOption: row['correct_option'] as int,
          ),
      ];
    });
  }
}
