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

/// What can be asked for by voice from the main screens.
enum VoiceCommand {
  home,
  back,
  solo,
  passAndPlay,
  daily,
  challenges,
  packs,
  leaderboards,
  profile,
  settings,
}

/// Checked in this order, so "daily challenge" is not read as "challenge".
const _commandWords = {
  VoiceCommand.passAndPlay: ['pass and play', 'pass play', 'multiplayer'],
  VoiceCommand.daily: ['daily'],
  VoiceCommand.solo: ['solo', 'so low'],
  VoiceCommand.leaderboards: ['leaderboard', 'leaderboards', 'leader board'],
  VoiceCommand.challenges: ['challenge', 'challenges'],
  VoiceCommand.packs: ['pack', 'packs'],
  VoiceCommand.profile: ['profile'],
  VoiceCommand.settings: ['setting', 'settings'],
  VoiceCommand.home: ['home'],
  VoiceCommand.back: ['back'],
};

/// The screen named in what was said, such as "open my profile".
VoiceCommand? parseVoiceCommand(String words) {
  final said = ' ${_normalise(words)} ';
  for (final MapEntry(key: command, value: phrases) in _commandWords.entries) {
    if (phrases.any((phrase) => said.contains(' $phrase '))) return command;
  }
  return null;
}

/// What can be done to the question on screen, besides answering it.
enum QuestionCommand { read, fiftyFifty, skip, next }

QuestionCommand? parseQuestionCommand(String words) {
  return switch (_normalise(words)) {
    'read' ||
    'read question' ||
    'read the question' ||
    'repeat' => QuestionCommand.read,
    'fifty fifty' || '50 50' || '5050' => QuestionCommand.fiftyFifty,
    'skip' || 'skip question' => QuestionCommand.skip,
    'next' || 'next question' || 'finish' => QuestionCommand.next,
    _ => null,
  };
}
