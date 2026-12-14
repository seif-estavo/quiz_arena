import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_arena/logic/voice_commands.dart';

void main() {
  const cities = ['Cairo', 'Giza', 'Luxor', 'Aswan'];
  int? hear(String words, [Set<int> removed = const {}]) =>
      parseSpokenAnswer(words, cities, removed: removed);

  test('letters, with or without "option"', () {
    expect(hear('A'), 0);
    expect(hear('option B'), 1);
    expect(hear('Bee'), 1);
    expect(hear('answer see'), 2);
    expect(hear('D.'), 3);
  });

  test('the answer text, alone or in a sentence', () {
    expect(hear('luxor'), 2);
    expect(hear('I think it is Aswan!'), 3);
  });

  test('unclear or removed answers are ignored', () {
    expect(hear(''), isNull);
    expect(hear('Alexandria'), isNull);
    expect(hear('Cairo or Giza'), isNull);
    expect(hear('option B', {1}), isNull);
    expect(hear('Giza', {1}), isNull);
  });

  test('an answer that sounds like a letter wins over the letter', () {
    const options = ['Lake', 'River', 'Pond', 'Sea'];

    expect(parseSpokenAnswer('sea', options), 3);
    expect(parseSpokenAnswer('option C', options), 2);
  });
}
