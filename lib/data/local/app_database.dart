import 'package:path/path.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';

import 'database_key.dart';
import 'database_schema.dart';

class AppDatabase {
  /// SQLCipher encrypts the whole file, so the data stays protected at all
  /// times, including while the app is inactive or closed.
  static Future<Database> open({String fileName = 'quiz_arena.db'}) async {
    return openDatabase(
      join(await getDatabasesPath(), fileName),
      password: await DatabaseKey.loadOrCreate(),
      version: DatabaseSchema.version,
      onConfigure: DatabaseSchema.configure,
      onCreate: DatabaseSchema.create,
      onUpgrade: DatabaseSchema.upgrade,
    );
  }
}
