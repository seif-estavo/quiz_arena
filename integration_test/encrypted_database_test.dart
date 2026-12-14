import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart';
import 'package:quiz_arena/data/local/app_database.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';

// Needs an Android emulator or phone:
// flutter test integration_test -d <device-id>
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const fileName = 'encryption_check.db';
  late String path;

  setUp(() async {
    path = join(await getDatabasesPath(), fileName);
    await deleteDatabase(path);

    final db = await AppDatabase.open(fileName: fileName);
    await db.insert('players', {
      'id': 'p1',
      'nickname': 'SecretName',
      'created_at': 0,
    });
    await db.close();
  });

  tearDown(() => deleteDatabase(path));

  Future<List<Object?>> readNicknames() async {
    final db = await AppDatabase.open(fileName: fileName);
    final rows = await db.query('players');
    await db.close();
    return [for (final row in rows) row['nickname']];
  }

  testWidgets('the file on disk is not readable', (tester) async {
    final content = latin1.decode(await File(path).readAsBytes());

    // A normal SQLite file starts with this text and shows its values.
    expect(content, isNot(startsWith('SQLite format 3')));
    expect(content, isNot(contains('SecretName')));
  });

  testWidgets('the saved key opens it again', (tester) async {
    expect(await readNicknames(), ['SecretName']);
  });

  testWidgets('a wrong password cannot open it or damage it', (tester) async {
    Future<void> openWithWrongPassword() async {
      final db = await openDatabase(path, password: 'wrong');
      await db.query('players');
    }

    await expectLater(openWithWrongPassword(), throwsA(isA<Exception>()));
    expect(await readNicknames(), ['SecretName']);
  });
}
