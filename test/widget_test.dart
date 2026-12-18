import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_arena/app.dart';
import 'package:quiz_arena/models/trivia_category.dart';
import 'package:quiz_arena/models/trivia_exception.dart';

import 'fakes/fake_account.dart';
import 'fakes/fake_device.dart';
import 'fakes/fake_trivia.dart';

Finder _field(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);

Future<void> _tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openSignIn(WidgetTester tester, FakeAuthRepository auth) async {
  await tester.pumpWidget(withFakes(const MyApp(), auth: auth));
  await tester.pumpAndSettle(); // the splash moves on by itself
}

bool _canGoBack(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator)).canPop();

void main() {
  testWidgets('Splash opens Sign in, then guest continues to Home', (
    tester,
  ) async {
    await tester.pumpWidget(withFakes(const MyApp()));

    expect(find.text('Quiz Arena'), findsOneWidget);
    expect(find.text('Welcome to Quiz Arena'), findsNothing);

    // The splash stays for two seconds, then opens Sign in without a tap.
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Sign in'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsNWidgets(2));

    await _tapAndSettle(tester, find.text('Continue as guest'));

    expect(find.text('Welcome to Quiz Arena'), findsOneWidget);
    expect(_canGoBack(tester), isFalse);
  });

  testWidgets('registering opens Home with no way back to the forms', (
    tester,
  ) async {
    await _openSignIn(tester, FakeAuthRepository());
    await _tapAndSettle(tester, find.text('Create an account'));

    await tester.enterText(_field('Nickname'), 'Yousif');
    await tester.enterText(_field('Email'), 'a@example.com');
    await tester.enterText(_field('Password'), 'secret1');
    await tester.enterText(_field('Confirm password'), 'secret1');
    await _tapAndSettle(
      tester,
      find.widgetWithText(ElevatedButton, 'Create account'),
    );

    expect(find.text('Welcome to Quiz Arena'), findsOneWidget);
    expect(_canGoBack(tester), isFalse);
  });

  testWidgets('a wrong password shows why and stays on Sign in', (
    tester,
  ) async {
    await _openSignIn(tester, FakeAuthRepository());

    await tester.enterText(_field('Email'), 'a@example.com');
    await tester.enterText(_field('Password'), 'secret1');
    await _tapAndSettle(tester, find.widgetWithText(ElevatedButton, 'Sign in'));

    expect(find.text('Wrong email or password.'), findsOneWidget);
    expect(find.text('Welcome to Quiz Arena'), findsNothing);
  });

  testWidgets('a signed-in player skips Sign in and can sign out', (
    tester,
  ) async {
    final auth = FakeAuthRepository();
    await auth.register(email: 'a@example.com', password: 'secret1');
    await auth.saveNickname('Yousif');
    await tester.pumpWidget(withFakes(const MyApp(), auth: auth));

    await tester.pumpAndSettle(); // the splash moves on by itself
    expect(find.text('Welcome to Quiz Arena'), findsOneWidget);

    await _tapAndSettle(tester, find.byTooltip('Profile'));
    expect(find.text('Yousif'), findsOneWidget);
    await _tapAndSettle(tester, find.byTooltip('Settings'));
    await _tapAndSettle(tester, find.text('Sign out'));

    expect(find.text('Welcome back to Quiz Arena'), findsOneWidget);
    expect(auth.currentUser, isNull);
    expect(_canGoBack(tester), isFalse);
  });

  testWidgets('a new game shows a loaded question', (tester) async {
    await tester.pumpWidget(withFakes(const MyApp()));
    await tester.pumpAndSettle(); // the splash moves on by itself
    await _tapAndSettle(tester, find.text('Continue as guest'));
    await _tapAndSettle(tester, find.text('Solo'));

    await _tapAndSettle(
      tester,
      find.byType(DropdownButtonFormField<TriviaCategory>),
    );
    await _tapAndSettle(tester, find.text('Science').last);
    await _tapAndSettle(tester, find.byType(DropdownButtonFormField<String>));
    await _tapAndSettle(tester, find.text('Easy').last);
    await _tapAndSettle(tester, find.text('Start game'));

    expect(find.text('Which planet is red?'), findsOneWidget);
    expect(find.text('Mars'), findsOneWidget);
  });

  testWidgets('setup offers another try when loading fails', (tester) async {
    final trivia = FakeTriviaRepository()
      ..failure = const TriviaException(TriviaError.noConnection);
    await tester.pumpWidget(withFakes(const MyApp(), trivia: trivia));
    await tester.pumpAndSettle(); // the splash moves on by itself
    await _tapAndSettle(tester, find.text('Continue as guest'));
    await _tapAndSettle(tester, find.text('Solo'));
    expect(find.text('No internet connection.'), findsOneWidget);

    trivia.failure = null;
    await _tapAndSettle(tester, find.text('Try again'));

    expect(
      find.byType(DropdownButtonFormField<TriviaCategory>),
      findsOneWidget,
    );
  });

  testWidgets('a created pack appears and can be played', (tester) async {
    await tester.pumpWidget(withFakes(const MyApp()));
    await tester.pumpAndSettle(); // the splash moves on by itself
    await _tapAndSettle(tester, find.text('Continue as guest'));
    await _tapAndSettle(tester, find.text('Custom pack'));
    await _tapAndSettle(tester, find.byTooltip('Create pack'));

    await tester.enterText(_field('Pack title'), 'Capitals');
    await tester.enterText(_field('Question text'), 'Capital of Egypt?');
    for (final (letter, city) in [
      ('A', 'Cairo'),
      ('B', 'Giza'),
      ('C', 'Luxor'),
      ('D', 'Aswan'),
    ]) {
      await tester.enterText(_field('Option $letter'), city);
    }
    await _tapAndSettle(tester, find.byType(DropdownButtonFormField<int>));
    await _tapAndSettle(tester, find.text('Option A').last);
    await _tapAndSettle(tester, find.text('Save pack'));

    await _tapAndSettle(tester, find.text('Capitals'));
    await _tapAndSettle(tester, find.text('Play pack'));
    await _tapAndSettle(tester, find.text('Cairo'));
    await _tapAndSettle(tester, find.text('Finish'));

    expect(find.text('Final score'), findsOneWidget);
  });

  testWidgets('the daily challenge can be played once', (tester) async {
    await tester.pumpWidget(withFakes(const MyApp()));
    await tester.pumpAndSettle(); // the splash moves on by itself
    await _tapAndSettle(tester, find.text('Continue as guest'));
    await _tapAndSettle(tester, find.text('Daily challenge'));

    await _tapAndSettle(tester, find.text('Play today’s challenge'));
    await _tapAndSettle(tester, find.text('Mars'));
    await _tapAndSettle(tester, find.text('Finish'));
    await _tapAndSettle(tester, find.text('Back to Home'));

    expect(find.text('1 day'), findsOneWidget);
    await _tapAndSettle(tester, find.text('Daily challenge'));
    expect(find.textContaining('Done for today'), findsOneWidget);
  });

  testWidgets('a question is read aloud and answered by voice', (tester) async {
    final voice = FakeVoiceService()..heard = 'option A';
    await tester.pumpWidget(withFakes(const MyApp(), voice: voice));
    await tester.pumpAndSettle(); // the splash moves on by itself
    await _tapAndSettle(tester, find.text('Continue as guest'));
    await _tapAndSettle(tester, find.text('Daily challenge'));
    await _tapAndSettle(tester, find.text('Play today’s challenge'));

    expect(
      voice.spoken.single,
      'Which planet is red? A. Mars. B. Venus. C. Earth. D. Jupiter.',
    );
    await _tapAndSettle(tester, find.text('Answer by voice'));

    expect(find.textContaining('Correct!'), findsOneWidget);
  });

  testWidgets('screens open and close by voice', (tester) async {
    final voice = FakeVoiceService();
    await tester.pumpWidget(withFakes(const MyApp(), voice: voice));
    await tester.pumpAndSettle(); // the splash moves on by itself
    await _tapAndSettle(tester, find.text('Continue as guest'));

    Future<void> say(String words) async {
      voice.heard = words;
      await _tapAndSettle(tester, find.byTooltip('Voice command help').last);
      await _tapAndSettle(tester, find.text('Speak'));
    }

    await say('open settings');
    expect(find.text('Dark mode'), findsOneWidget);
    await say('go back');
    expect(find.text('Welcome to Quiz Arena'), findsOneWidget);
    await say('question packs');
    expect(find.text('Question packs'), findsOneWidget);
    await say('home');
    expect(find.text('Welcome to Quiz Arena'), findsOneWidget);
    await say('purple elephant');
    expect(find.textContaining('not a command'), findsOneWidget);
  });
}
