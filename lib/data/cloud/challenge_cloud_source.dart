import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/cloud_failure.dart';
import '../../models/friend_challenge.dart';
import '../../models/pack_question.dart';
import '../../models/trivia_question.dart';
import '../repositories/challenge_repository.dart';
import 'cloud_errors.dart';

class ChallengeCloudSource implements ChallengeRepository {
  ChallengeCloudSource(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _challenges =>
      _db.collection('challenges');

  @override
  Future<void> send({
    required String fromUid,
    required String toNickname,
    required String category,
    required String difficulty,
    required List<TriviaQuestion> questions,
  }) {
    return guardCloud(() async {
      final friend = await _db
          .collection('nicknames')
          .doc(toNickname.trim().toLowerCase())
          .get();
      if (!friend.exists) {
        throw const CloudFailure('No player has that nickname.');
      }
      final toUid = friend.data()!['uid'] as String;
      if (toUid == fromUid) {
        throw const CloudFailure('You cannot challenge yourself.');
      }
      final me = await _db.collection('users').doc(fromUid).get();
      await _challenges.add({
        'fromUid': fromUid,
        'fromName': me.data()!['nickname'],
        'toUid': toUid,
        'toName': friend.data()!['nickname'],
        'participants': [fromUid, toUid],
        'category': category,
        'difficulty': difficulty,
        'questions': [
          for (final question in questions)
            PackQuestion(
              text: question.text,
              options: question.options,
              correctOption: question.correctOption,
            ).toJson(),
        ],
        'createdAt': DateTime.now().millisecondsSinceEpoch,
        'results': <String, Object>{},
      });
    });
  }

  @override
  Stream<List<FriendChallenge>> watch(String uid) {
    return _challenges
        .where('participants', arrayContains: uid)
        .snapshots()
        .map((snapshot) {
          final documents = [...snapshot.docs]
            ..sort(
              (a, b) => (b.data()['createdAt'] as int).compareTo(
                a.data()['createdAt'] as int,
              ),
            );
          return [
            for (final document in documents)
              _read(document.id, document.data(), uid),
          ];
        });
  }

  @override
  Future<void> submitResult({
    required String challengeId,
    required String uid,
    required int score,
    required int seconds,
  }) {
    return guardCloud(() {
      final challenge = _challenges.doc(challengeId);
      return _db.runTransaction<void>((transaction) async {
        final saved = await transaction.get(challenge);
        final results = saved.data()!['results'] as Map<String, dynamic>;
        // Already sent: a retry, or a second attempt from another phone.
        if (results.containsKey(uid)) return;
        transaction.update(challenge, {
          'results.$uid': {'score': score, 'seconds': seconds},
        });
      });
    });
  }

  FriendChallenge _read(String id, Map<String, dynamic> data, String uid) {
    final isReceived = data['toUid'] == uid;
    final friendUid = data[isReceived ? 'fromUid' : 'toUid'] as String;
    final results = data['results'] as Map<String, dynamic>;
    final yours = results[uid] as Map<String, dynamic>?;
    final friends = results[friendUid] as Map<String, dynamic>?;
    final category = data['category'] as String;
    final difficulty = data['difficulty'] as String;
    final questions = [
      for (final json in data['questions'] as List)
        PackQuestion.fromJson(json as Map<String, dynamic>),
    ];

    return FriendChallenge(
      id: id,
      friendNickname: data[isReceived ? 'fromName' : 'toName'] as String,
      category: category,
      difficulty: difficulty,
      questionCount: questions.length,
      isReceived: isReceived,
      status: yours != null && friends != null
          ? ChallengeStatus.completed
          : ChallengeStatus.pending,
      yourScore: yours?['score'] as int?,
      yourSeconds: yours?['seconds'] as int?,
      friendScore: friends?['score'] as int?,
      friendSeconds: friends?['seconds'] as int?,
      questions: [
        for (final question in questions)
          TriviaQuestion(
            text: question.text,
            category: category,
            difficulty: difficulty,
            options: question.options,
            correctOption: question.correctOption,
          ),
      ],
    );
  }
}
