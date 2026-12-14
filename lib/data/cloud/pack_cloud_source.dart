import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/pack_question.dart';
import '../../models/question_pack.dart';
import 'cloud_errors.dart';

class PackCloudSource {
  PackCloudSource(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _packs =>
      _db.collection('packs');

  /// Writes the pack if it is shared, and removes it if it is not. Only the
  /// owner may write, and an older copy never replaces a newer one.
  Future<void> upload(String ownerUid, QuestionPack pack, int updatedAt) {
    return guardCloud(() async {
      final document = _packs.doc(pack.id);
      final profile = await _db.collection('users').doc(ownerUid).get();
      // Reading a missing document is allowed for signed-in players.
      final saved = await document.get(const GetOptions(source: Source.server));
      if (!pack.isShared) {
        if (saved.exists) await document.delete();
        return;
      }
      if (saved.exists && (saved.data()!['updatedAt'] as int) >= updatedAt) {
        return;
      }
      await _db.runTransaction<void>((transaction) async {
        transaction.set(document, {
          'ownerUid': ownerUid,
          'authorNickname': profile.data()!['nickname'],
          'title': pack.title,
          'updatedAt': updatedAt,
          'questions': [
            for (final question in pack.questions) question.toJson(),
          ],
        });
      });
    });
  }

  Future<List<QuestionPack>> shared() {
    return guardCloud(() async {
      final result = await _packs
          .orderBy('updatedAt', descending: true)
          .limit(30)
          .get();
      return [for (final document in result.docs) ?_read(document)];
    });
  }

  // Another player wrote this, so a malformed pack is left out, not trusted.
  QuestionPack? _read(QueryDocumentSnapshot<Map<String, dynamic>> document) {
    try {
      final data = document.data();
      final questions = [
        for (final json in data['questions'] as List)
          PackQuestion.fromJson(json as Map<String, dynamic>),
      ];
      return QuestionPack(
        id: document.id,
        title: data['title'] as String,
        authorNickname: data['authorNickname'] as String,
        questionCount: questions.length,
        isOwned: false,
        isShared: true,
        questions: questions,
      );
    } on Object {
      return null;
    }
  }
}
