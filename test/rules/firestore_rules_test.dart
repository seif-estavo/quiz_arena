// Checks firebase/firestore.rules against the local Firebase emulators:
//
//   firebase emulators:exec --only auth,firestore --project demo-quiz-arena \
//     'flutter test test/rules'
//
// Without the emulators these tests are skipped.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _project = 'demo-quiz-arena';
final _firestore = Platform.environment['FIRESTORE_EMULATOR_HOST'];
final _auth = Platform.environment['FIREBASE_AUTH_EMULATOR_HOST'];
const _documents = 'projects/$_project/databases/(default)/documents';

typedef Account = ({String uid, String token});

Future<(int, Map<String, dynamic>)> _send(
  String method,
  String url, {
  Object? body,
  String? token,
}) async {
  final client = HttpClient();
  try {
    final request = await client.openUrl(method, Uri.parse(url));
    request.headers.contentType = ContentType.json;
    if (token != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
    if (body != null) request.write(jsonEncode(body));
    final response = await request.close();
    final text = await response.transform(utf8.decoder).join();
    return (
      response.statusCode,
      text.startsWith('{')
          ? jsonDecode(text) as Map<String, dynamic>
          : <String, dynamic>{},
    );
  } finally {
    client.close();
  }
}

Future<Account> _signUp() async {
  final (_, body) = await _send(
    'POST',
    'http://$_auth/identitytoolkit.googleapis.com/v1/accounts:signUp?key=test',
    body: {'returnSecureToken': true},
  );
  return (uid: body['localId'] as String, token: body['idToken'] as String);
}

/// The REST form of a Dart value.
Map<String, Object> _value(Object? value) => switch (value) {
  null => {'nullValue': 'NULL_VALUE'},
  bool() => {'booleanValue': value},
  int() => {'integerValue': '$value'},
  List() => {
    'arrayValue': {'values': value.map(_value).toList()},
  },
  Map() => {
    'mapValue': {
      'fields': {
        for (final field in value.entries) field.key: _value(field.value),
      },
    },
  },
  _ => {'stringValue': '$value'},
};

Map<String, Object> _write(String path, Map<String, Object?> fields) => {
  'update': {
    'name': '$_documents/$path',
    'fields': {
      for (final field in fields.entries) field.key: _value(field.value),
    },
  },
};

Future<int> _commit(Account? account, List<Map<String, Object>> writes) async {
  final (status, _) = await _send(
    'POST',
    'http://$_firestore/v1/$_documents:commit',
    body: {'writes': writes},
    token: account?.token,
  );
  return status;
}

/// What the app writes when it reserves [name].
Future<int> _claim(Account account, String name, {String? owner}) {
  final key = name.toLowerCase();
  return _commit(account, [
    _write('nicknames/$key', {'uid': owner ?? account.uid, 'nickname': name}),
    _write('users/${account.uid}', {'nickname': name, 'nicknameKey': key}),
  ]);
}

void main() {
  group(
    'Firestore rules',
    skip: _firestore == null || _auth == null ? 'needs the emulators' : null,
    () {
      late Account first;
      late Account second;

      setUp(() async {
        await _send('DELETE', 'http://$_firestore/emulator/v1/$_documents');
        first = await _signUp();
        second = await _signUp();
      });

      test('an account can reserve a free nickname', () async {
        expect(await _claim(first, 'Yousif'), 200);
        expect(await _claim(second, 'يوسف'), 200);
      });

      test('a name differing only by capitals is taken', () async {
        await _claim(first, 'Yousif');

        expect(await _claim(second, 'YOUSIF'), 403);
      });

      test('of two claims at once, only one succeeds', () async {
        final results = await Future.wait([
          _claim(first, 'Racer'),
          _claim(second, 'racer'),
        ]);

        expect(results.where((status) => status == 200), hasLength(1));
      });

      test('one account cannot collect a second name', () async {
        await _claim(first, 'Yousif');

        expect(await _claim(first, 'Another'), 403);
        expect(
          await _commit(first, [
            _write('nicknames/spare', {'uid': first.uid, 'nickname': 'Spare'}),
          ]),
          403,
        );
      });

      test('a name cannot be reserved for someone else', () async {
        expect(await _claim(first, 'Yousif', owner: second.uid), 403);
      });

      test('badly formed names are refused', () async {
        for (final name in ['ab', 'a' * 16, ' padded', 'two  spaces', '!!!']) {
          expect(await _claim(first, name), 403, reason: '"$name"');
        }
      });

      test('nothing can be written without signing in', () async {
        final status = await _commit(null, [
          _write('nicknames/nobody', {'uid': 'x', 'nickname': 'nobody'}),
        ]);

        expect(status, 403);
      });

      test('a profile is private to its owner', () async {
        await _claim(first, 'Yousif');
        final url = 'http://$_firestore/v1/$_documents/users/${first.uid}';

        final (own, _) = await _send('GET', url, token: first.token);
        final (other, _) = await _send('GET', url, token: second.token);

        expect(own, 200);
        expect(other, 403);
      });

      Future<int> score(
        Account account,
        int points, {
        String board = 'global',
        String? entry,
        String name = 'Yousif',
      }) => _commit(account, [
        _write('leaderboards/$board/entries/${entry ?? account.uid}', {
          'nickname': name,
          'score': points,
          'matchId': 'm1',
        }),
      ]);

      test('only a better score replaces the saved one', () async {
        await _claim(first, 'Yousif');

        expect(await score(first, 500), 200);
        expect(await score(first, 400), 403);
        expect(await score(first, 500), 403);
        expect(await score(first, 600), 200);
        expect(await score(first, 100, board: 'week-2026-12-14'), 200);
      });

      test('a score needs your own entry, name and a sane value', () async {
        await _claim(first, 'Yousif');
        await _claim(second, 'Seif');

        expect(await score(second, 9, entry: first.uid), 403);
        expect(await score(first, 9, name: 'Seif'), 403);
        expect(await score(first, 999999), 403);
        expect(await score(first, -1), 403);
        expect(await score(first, 9, board: 'anything'), 403);
      });

      Map<String, Object?> pack(Account owner, {int updatedAt = 1}) => {
        'ownerUid': owner.uid,
        'authorNickname': 'Yousif',
        'title': 'My pack',
        'updatedAt': updatedAt,
        'questions': [
          {
            'text': 'Q?',
            'options': ['a', 'b', 'c', 'd'],
            'correct': 0,
          },
        ],
      };

      test('only the owner changes a pack, and only forwards', () async {
        await _claim(first, 'Yousif');
        await _claim(second, 'Seif');
        Future<int> save(Account account, Map<String, Object?> data) =>
            _commit(account, [_write('packs/p1', data)]);

        expect(await save(first, pack(first, updatedAt: 5)), 200);
        expect(await save(first, pack(first, updatedAt: 4)), 403);
        expect(await save(first, pack(first, updatedAt: 6)), 200);
        expect(await save(second, pack(second, updatedAt: 9)), 403);
      });

      Future<int> challenge(Account from, Account to) => _commit(from, [
        _write('challenges/c1', {
          'fromUid': from.uid,
          'fromName': 'Yousif',
          'toUid': to.uid,
          'toName': 'Seif',
          'participants': [from.uid, to.uid],
          'category': 'Science',
          'difficulty': 'Easy',
          'questions': ['q'],
          'createdAt': 1,
          'results': <String, Object>{},
        }),
      ]);

      /// Adds [account]'s result, leaving the other fields alone.
      Future<int> result(Account account, int score, {String? uid}) =>
          _commit(account, [
            {
              ..._write('challenges/c1', {
                'results': {
                  uid ?? account.uid: {'score': score, 'seconds': 9},
                },
              }),
              'updateMask': {
                'fieldPaths': ['results.`${uid ?? account.uid}`'],
              },
              'currentDocument': {'exists': true},
            },
          ]);

      test('each player answers a challenge only once', () async {
        await _claim(first, 'Yousif');
        await _claim(second, 'Seif');
        expect(await challenge(first, second), 200);

        expect(await result(second, 300), 200);
        expect(await result(second, 900), 403);
        expect(await result(first, 100), 200);
      });

      test('a challenge is closed to outsiders and other names', () async {
        await _claim(first, 'Yousif');
        await _claim(second, 'Seif');
        await challenge(first, second);
        final outsider = await _signUp();

        expect(await result(outsider, 1), 403);
        expect(await result(first, 1, uid: second.uid), 403);
        final (status, _) = await _send(
          'GET',
          'http://$_firestore/v1/$_documents/challenges/c1',
          token: outsider.token,
        );
        expect(status, 403);
      });
    },
  );
}
