import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_account.dart';
import 'font_support.dart';

import 'package:quiz_arena/data/mock/sample_packs.dart';
import 'package:quiz_arena/logic/input_validators.dart';
import 'package:quiz_arena/models/game_mode.dart';
import 'package:quiz_arena/models/game_setup.dart';
import 'package:quiz_arena/theme/app_theme.dart';
import 'package:quiz_arena/views/game/question_screen.dart';
import 'package:quiz_arena/views/packs/pack_editor_screen.dart';
import 'package:quiz_arena/views/setup/game_setup_screen.dart';
import 'package:quiz_arena/views/widgets/answer_option_tile.dart';

Finder _field(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);

Future<void> _mount(
  WidgetTester tester,
  Widget screen, [
  Size size = const Size(390, 844),
]) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    withFakes(MaterialApp(theme: AppTheme.light, home: screen)),
  );
  await tester.pump();
}

Future<void> _click(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadMs1Fonts);
  test('question count boundaries and malformed values', () {
    for (final value in ['4', '51', 'abc', '5.5', '', '-1']) {
      expect(InputValidators.validateQuestionCount(value), isNotNull);
    }
    for (final value in ['5', '50', ' 10 ']) {
      expect(InputValidators.validateQuestionCount(value), isNull);
    }
  });

  test('nickname length, email format, password confirmation', () {
    expect(InputValidators.validateNickname('ab'), isNotNull);
    expect(InputValidators.validateNickname('a' * 16), isNotNull);
    expect(InputValidators.validateNickname('Seif'), isNull);
    for (final email in ['bad', 'bad@', 'a@b', 'a b@example.com']) {
      expect(InputValidators.validateEmail(email), isNotNull);
    }
    expect(InputValidators.validateEmail(' student@example.com '), isNull);
    expect(
      InputValidators.validatePasswordConfirmation('secret1', 'secret2'),
      isNotNull,
    );
  });

  test(
    'active player and question options normalize duplicate comparisons',
    () {
      expect(
        InputValidators.validatePlayerName(' seif ', ['Seif', ' SEIF ']),
        isNotNull,
      );
      expect(
        InputValidators.validatePlayerName('Seif', ['Seif', 'Yousif']),
        isNull,
      );
      expect(
        InputValidators.validateQuestionOption(' Mars ', [
          'Mars',
          ' MARS ',
          'Earth',
          'Venus',
        ]),
        isNotNull,
      );
      expect(InputValidators.validateCorrectOption(null), isNotNull);
      expect(InputValidators.validateCorrectOption(4), isNotNull);
      expect(InputValidators.validateCorrectOption(2), isNull);
    },
  );

  testWidgets(
    'phone rotation preserves selected answer and preview countdown',
    (tester) async {
      await _mount(
        tester,
        QuestionScreen(
          setup: GameSetup(
            mode: GameMode.solo,
            category: 'General Knowledge',
            difficulty: 'Easy',
            questionCount: 10,
          ),
        ),
      );
      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is AnswerOptionTile && w.answer == 'Three',
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Time: 28 s (preview)'), findsOneWidget);
      final firstPortrait = tester.getTopLeft(
        find.byType(AnswerOptionTile).at(0),
      );
      final secondPortrait = tester.getTopLeft(
        find.byType(AnswerOptionTile).at(1),
      );
      expect(secondPortrait.dy, greaterThan(firstPortrait.dy));
      tester.view.physicalSize = const Size(844, 390);
      await tester.pump();
      expect(find.text('Time: 28 s (preview)'), findsOneWidget);
      final selected = tester.widget<AnswerOptionTile>(
        find.byWidgetPredicate(
          (w) => w is AnswerOptionTile && w.answer == 'Three',
        ),
      );
      expect(selected.isSelected, isTrue);
      final firstLandscape = tester.getTopLeft(
        find.byType(AnswerOptionTile).at(0),
      );
      final secondLandscape = tester.getTopLeft(
        find.byType(AnswerOptionTile).at(1),
      );
      expect(secondLandscape.dy, firstLandscape.dy);
      expect(secondLandscape.dx, greaterThan(firstLandscape.dx));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 35));
      expect(
        tester.takeException(),
        isNull,
        reason: 'Timer must be cancelled on dispose',
      );
    },
  );

  testWidgets(
    'pass-and-play draft survives player-count changes and rotation',
    (tester) async {
      await _mount(tester, const GameSetupScreen(mode: GameMode.passAndPlay));
      await tester.enterText(_field('Player 1 name'), 'Seif');
      await tester.enterText(_field('Player 2 name'), 'Yousif');
      await _click(tester, find.byType(DropdownButtonFormField<int>));
      await _click(tester, find.text('4 players').last);
      await tester.ensureVisible(_field('Player 4 name'));
      await tester.enterText(_field('Player 4 name'), 'Mona');
      tester.view.physicalSize = const Size(844, 390);
      await tester.pump();
      expect(
        tester.widget<TextField>(_field('Player 1 name')).controller!.text,
        'Seif',
      );
      expect(
        tester.widget<TextField>(_field('Player 4 name')).controller!.text,
        'Mona',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'removing an edited pack question preserves the other draft and correct option',
    (tester) async {
      await _mount(tester, const PackEditorScreen());
      await tester.enterText(_field('Pack title'), 'Draft pack');
      await tester.enterText(_field('Question text').first, 'First question');
      await _click(tester, find.widgetWithText(OutlinedButton, 'Add question'));
      await tester.ensureVisible(_field('Question text').at(1));
      await tester.enterText(_field('Question text').at(1), 'Second question');
      await _click(tester, find.byType(DropdownButtonFormField<int>).at(1));
      await _click(tester, find.text('Option C').last);
      await _click(tester, find.byTooltip('Remove question').first);
      expect(_field('Question text'), findsOneWidget);
      expect(
        tester.widget<TextField>(_field('Question text')).controller!.text,
        'Second question',
      );
      expect(
        tester
            .widget<DropdownButtonFormField<int>>(
              find.byType(DropdownButtonFormField<int>),
            )
            .initialValue,
        2,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'prefilled pack edit does not mutate source after draft changes',
    (tester) async {
      final pack = SamplePacks.records.first;
      final original = pack.questions.first.text;
      await _mount(tester, PackEditorScreen(pack: pack));
      expect(_field('Question text'), findsNWidgets(5));
      await tester.enterText(
        _field('Question text').first,
        'Changed in draft only',
      );
      expect(pack.questions.first.text, original);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );
}
