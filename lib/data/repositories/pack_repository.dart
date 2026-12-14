import '../../models/question_pack.dart';

abstract class PackRepository {
  /// Packs made or downloaded on this phone. Works offline.
  Future<List<QuestionPack>> myPacks(String playerId);

  /// Packs other players have shared.
  Future<List<QuestionPack>> community();

  /// Saves on the phone first. A shared pack is uploaded when online.
  Future<void> save(QuestionPack pack, {required String playerId});

  /// Keeps a copy of someone else's pack for offline play.
  Future<void> download(QuestionPack pack);
}
