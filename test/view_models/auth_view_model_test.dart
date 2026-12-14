import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_arena/data/cloud/firebase_auth_repository.dart';
import 'package:quiz_arena/logic/input_validators.dart';
import 'package:quiz_arena/view_models/auth_view_model.dart';

import '../fakes/fake_account.dart';

void main() {
  late FakeAuthRepository auth;
  late FakeProfileRepository profiles;
  late AuthViewModel account;

  setUp(() {
    auth = FakeAuthRepository();
    profiles = FakeProfileRepository();
    account = fakeAccount(auth, profiles);
  });

  Future<bool> register() => account.register(
    nickname: ' Yousif ',
    email: ' a@example.com ',
    password: 'secret1',
  );

  test('registering signs the player in with trimmed values', () async {
    expect(await register(), isTrue);

    expect(account.player!.nickname, 'Yousif');
    expect(account.player!.isGuest, isFalse);
  });

  test('a wrong password gives a message and signs nobody in', () async {
    await register();
    await account.signOut();

    final signedIn = await account.signIn(
      email: 'a@example.com',
      password: 'wrong-password',
    );

    expect(signedIn, isFalse);
    expect(account.errorMessage, 'Wrong email or password.');
    expect(account.player, isNull);
    expect(account.isBusy, isFalse);
  });

  test('a second request is ignored while one is running', () async {
    await register();
    await account.signOut();
    auth.hold = Completer<void>();

    final first = account.signIn(email: 'a@example.com', password: 'secret1');
    expect(account.isBusy, isTrue);
    expect(await account.continueAsGuest(), isFalse);

    auth.hold!.complete();
    expect(await first, isTrue);
    expect(account.player!.isGuest, isFalse);
  });

  test('a signed-in account is restored on the next launch', () async {
    await register();

    final restarted = fakeAccount(auth);

    expect(await restarted.restoreSession(), isTrue);
    expect(restarted.player!.nickname, 'Yousif');
  });

  test('there is no session to restore after signing out', () async {
    await register();
    await account.signOut();

    expect(await fakeAccount(auth).restoreSession(), isFalse);
  });

  test('a taken nickname is refused and the email stays free', () async {
    await register();
    await account.signOut();

    final second = await account.register(
      nickname: 'YOUSIF',
      email: 'b@example.com',
      password: 'secret1',
    );

    expect(second, isFalse);
    expect(account.errorMessage, 'That nickname is taken.');
    expect(auth.currentUser, isNull);
    expect(
      await account.register(
        nickname: 'Other',
        email: 'b@example.com',
        password: 'secret1',
      ),
      isTrue,
    );
  });

  test('an interrupted registration gets a nickname at sign-in', () async {
    await auth.register(email: 'a@example.com', password: 'secret1');
    await auth.signOut();

    expect(
      await account.signIn(email: 'a@example.com', password: 'secret1'),
      isTrue,
    );
    expect(account.player!.nickname, 'Player accoun');
    expect(await profiles.nicknameOf('account-1'), 'Player accoun');
  });

  test('nicknames allow other alphabets but not symbols', () {
    for (final name in ['Yousif', 'يوسف', 'Quiz Fan_2']) {
      expect(InputValidators.validateNickname(name), isNull, reason: name);
    }
    for (final name in ['a/b', 'two  spaces', '!!!', '..']) {
      expect(InputValidators.validateNickname(name), isNotNull, reason: name);
    }
  });

  test('Firebase codes do not reveal whether an email is registered', () {
    final unknown = FirebaseAuthRepository.messageFor('user-not-found');

    expect(FirebaseAuthRepository.messageFor('wrong-password'), unknown);
    expect(FirebaseAuthRepository.messageFor('invalid-credential'), unknown);
  });
}
