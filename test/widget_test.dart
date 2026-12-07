import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_arena/app.dart';

void main() {
  testWidgets('Splash opens Sign in, then guest continues to Home', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Quiz Arena'), findsOneWidget);
    expect(find.text('Welcome to Quiz Arena'), findsNothing);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsNWidgets(2));
    expect(find.text('Welcome to Quiz Arena'), findsNothing);

    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Quiz Arena'), findsOneWidget);
  });
}
