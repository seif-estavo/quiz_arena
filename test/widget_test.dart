import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_arena/app.dart';

import 'fakes/fake_account.dart';

Finder _field(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);

Future<void> _tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openSignIn(WidgetTester tester, FakeAuthRepository auth) async {
  await tester.pumpWidget(withAccount(const MyApp(), auth));
  await _tapAndSettle(tester, find.text('Continue'));
}

bool _canGoBack(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator)).canPop();

void main() {
  testWidgets('Splash opens Sign in, then guest continues to Home', (
    tester,
  ) async {
    await tester.pumpWidget(withAccount(const MyApp()));

    expect(find.text('Quiz Arena'), findsOneWidget);
    expect(find.text('Welcome to Quiz Arena'), findsNothing);

    await _tapAndSettle(tester, find.text('Continue'));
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
    await auth.register(
      email: 'a@example.com',
      password: 'secret1',
      nickname: 'Yousif',
    );
    await tester.pumpWidget(withAccount(const MyApp(), auth));

    await _tapAndSettle(tester, find.text('Continue'));
    expect(find.text('Welcome to Quiz Arena'), findsOneWidget);

    await _tapAndSettle(tester, find.byTooltip('Profile'));
    expect(find.text('Yousif'), findsOneWidget);
    await _tapAndSettle(tester, find.byTooltip('Settings'));
    await _tapAndSettle(tester, find.text('Sign out'));

    expect(find.text('Welcome back to Quiz Arena'), findsOneWidget);
    expect(auth.currentUser, isNull);
    expect(_canGoBack(tester), isFalse);
  });
}
