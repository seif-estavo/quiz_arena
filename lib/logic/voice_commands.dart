/// How speech recognisers tend to spell the letters A to D.
const _letterSounds = [
  {'a', 'ay', 'eh', 'hey'},
  {'b', 'be', 'bee'},
  {'c', 'see', 'sea', 'si'},
  {'d', 'dee'},
];

String _normalise(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// The option meant by what was said: "B", "option B" or the answer text.
/// Null when nothing matches, or more than one could.
int? parseSpokenAnswer(
  String words,
  List<String> options, {
  Set<int> removed = const {},
}) {
  final said = _normalise(words);
  if (said.isEmpty) return null;
  final answers = [for (final option in options) _normalise(option)];
  final open = [
    for (var index = 0; index < options.length; index++)
      if (!removed.contains(index)) index,
  ];

  // The answer itself comes first, so an answer such as "C" or "Sea" wins
  // over the letter it sounds like.
  final exact = open.where((index) => answers[index] == said).toList();
  if (exact.length == 1) return exact.single;

  final letter = said.replaceFirst(RegExp(r'^(option|answer|letter) '), '');
  for (var index = 0; index < _letterSounds.length; index++) {
    if (_letterSounds[index].contains(letter)) {
      return open.contains(index) ? index : null;
    }
  }

  // "I think it is Cairo" names an answer inside a longer sentence.
  final inside = open
      .where(
        (index) =>
            answers[index].length >= 3 &&
            ' $said '.contains(' ${answers[index]} '),
      )
      .toList();
  return inside.length == 1 ? inside.single : null;
}
