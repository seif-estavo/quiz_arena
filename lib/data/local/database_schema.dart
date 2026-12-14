import 'package:sqflite_sqlcipher/sqflite.dart';

/// The tables of the local database, version 2.
/// Times are stored as milliseconds since 1970.
class DatabaseSchema {
  static const version = 2;

  /// SQLite ignores foreign keys unless each connection turns them on.
  static Future<void> configure(Database db) =>
      db.execute('PRAGMA foreign_keys = ON');

  /// sqflite runs this inside a transaction the first time only, so a failure
  /// cannot leave half of the tables behind.
  static Future<void> create(Database db, int version) async {
    for (final statement in _statements) {
      await db.execute(statement);
    }
  }

  /// Version 2 added the upload mark of shared packs.
  static Future<void> upgrade(Database db, int from, int to) async {
    if (from < 2) {
      await db.execute(
        'ALTER TABLE question_packs '
        'ADD COLUMN needs_upload INTEGER NOT NULL DEFAULT 0',
      );
    }
  }

  static const _statements = [
    '''
    CREATE TABLE players(
      id TEXT PRIMARY KEY,
      firebase_uid TEXT UNIQUE,
      nickname TEXT NOT NULL,
      created_at INTEGER NOT NULL
    )''',
    // offline_cycle goes up once every cached question has been used.
    '''
    CREATE TABLE categories(
      id INTEGER PRIMARY KEY,
      name TEXT NOT NULL,
      offline_cycle INTEGER NOT NULL DEFAULT 1
    )''',
    // A question is unused while last_used_cycle is below the category's cycle.
    '''
    CREATE TABLE cached_questions(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      category_id INTEGER NOT NULL REFERENCES categories(id),
      difficulty TEXT NOT NULL,
      question_text TEXT NOT NULL,
      options TEXT NOT NULL,
      correct_option INTEGER NOT NULL CHECK (correct_option BETWEEN 0 AND 3),
      last_used_cycle INTEGER NOT NULL DEFAULT 0,
      UNIQUE (category_id, question_text)
    )''',
    // owner_id is empty for a pack downloaded from someone else.
    '''
    CREATE TABLE question_packs(
      id TEXT PRIMARY KEY,
      owner_id TEXT REFERENCES players(id),
      author_nickname TEXT NOT NULL,
      title TEXT NOT NULL,
      is_shared INTEGER NOT NULL DEFAULT 0,
      updated_at INTEGER NOT NULL,
      needs_upload INTEGER NOT NULL DEFAULT 0
    )''',
    '''
    CREATE TABLE pack_questions(
      pack_id TEXT NOT NULL REFERENCES question_packs(id) ON DELETE CASCADE,
      position INTEGER NOT NULL,
      question_text TEXT NOT NULL,
      options TEXT NOT NULL,
      correct_option INTEGER NOT NULL CHECK (correct_option BETWEEN 0 AND 3),
      PRIMARY KEY (pack_id, position)
    )''',
    '''
    CREATE TABLE matches(
      id TEXT PRIMARY KEY,
      player_id TEXT NOT NULL REFERENCES players(id),
      mode TEXT NOT NULL,
      category TEXT NOT NULL,
      difficulty TEXT NOT NULL,
      score INTEGER NOT NULL,
      completed_at INTEGER NOT NULL
    )''',
    // chosen_answer is empty when the player skipped or ran out of time.
    '''
    CREATE TABLE match_answers(
      match_id TEXT NOT NULL REFERENCES matches(id) ON DELETE CASCADE,
      question_index INTEGER NOT NULL,
      question TEXT NOT NULL,
      chosen_answer TEXT,
      correct_answer TEXT NOT NULL,
      is_correct INTEGER NOT NULL,
      time_taken_seconds INTEGER NOT NULL,
      PRIMARY KEY (match_id, question_index)
    )''',
    // One row per match, so the same score cannot be queued twice.
    '''
    CREATE TABLE pending_scores(
      match_id TEXT PRIMARY KEY REFERENCES matches(id) ON DELETE CASCADE,
      attempts INTEGER NOT NULL DEFAULT 0,
      last_error TEXT
    )''',
    // For choosing unused questions and for listing a player's history.
    '''
    CREATE INDEX questions_by_pool
    ON cached_questions(category_id, difficulty, last_used_cycle)''',
    '''
    CREATE INDEX matches_by_player
    ON matches(player_id, completed_at)''',
  ];
}
