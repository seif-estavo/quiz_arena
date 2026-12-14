import 'package:quiz_arena/data/local/database_schema.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// An empty database in memory, with the real tables but no encryption.
Future<Database> openTestDatabase() {
  sqfliteFfiInit();
  return databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(
      version: DatabaseSchema.version,
      onConfigure: DatabaseSchema.configure,
      onCreate: DatabaseSchema.create,
    ),
  );
}
