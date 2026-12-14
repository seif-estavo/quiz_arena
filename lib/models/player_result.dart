import 'match_record.dart';

/// How one player did in a finished game.
class PlayerResult {
  const PlayerResult({required this.name, required this.match});

  final String name;
  final MatchRecord match;
}
