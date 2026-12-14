import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:quiz_arena/data/local/player_local_source.dart';

import 'test_database.dart';

void main() {
  late Database db;
  late PlayerLocalSource players;

  setUp(() async {
    db = await openTestDatabase();
    players = PlayerLocalSource(db);
  });
  tearDown(() => db.close());

  test('the same guest is returned every time', () async {
    final first = await players.guest();
    final second = await players.guest();

    expect(second.id, first.id);
    expect(second.isGuest, isTrue);
  });

  test('registering keeps the guest id, so matches stay', () async {
    final guest = await players.guest();

    final account = await players.claimGuest(uid: 'u1', nickname: 'Yousif');

    expect(account.id, guest.id);
    expect(account.isGuest, isFalse);
    // The next guest on this phone starts fresh.
    expect((await players.guest()).id, isNot(guest.id));
  });

  test('signing in to another account does not take the guest data', () async {
    final guest = await players.guest();

    final other = await players.forAccount(uid: 'u2', nickname: 'Seif');

    expect(other.id, isNot(guest.id));
    expect((await players.guest()).id, guest.id);
  });

  test('an account keeps one profile and picks up a new nickname', () async {
    final first = await players.forAccount(uid: 'u1', nickname: 'Old');

    final renamed = await players.forAccount(uid: 'u1', nickname: 'New');
    final unnamed = await players.forAccount(uid: 'u1');

    expect(renamed.id, first.id);
    expect(unnamed.nickname, 'New');
    expect(await db.query('players'), hasLength(1));
  });
}
