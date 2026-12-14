import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/data/local/database_key.dart';

void main() {
  // Replaces the phone's secure storage with an empty one in memory.
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('makes a 32-byte key once and then reuses it', () async {
    final first = await DatabaseKey.loadOrCreate();
    final second = await DatabaseKey.loadOrCreate();

    expect(base64Decode(first), hasLength(32));
    expect(second, first);
  });

  test('a fresh install gets a different key', () async {
    final first = await DatabaseKey.loadOrCreate();
    FlutterSecureStorage.setMockInitialValues({});

    expect(await DatabaseKey.loadOrCreate(), isNot(first));
  });
}
