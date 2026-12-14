import 'package:cloud_firestore/cloud_firestore.dart';

import '../repositories/auth_repository.dart';
import '../repositories/profile_repository.dart';

class ProfileCloudSource implements ProfileRepository {
  ProfileCloudSource(this._db);

  final FirebaseFirestore _db;

  @override
  Future<void> claimNickname({required String uid, required String nickname}) {
    final key = nickname.toLowerCase();
    final reservation = _db.collection('nicknames').doc(key);
    final profile = _db.collection('users').doc(uid);

    return _translateErrors(
      // A transaction runs again if another phone takes the name between
      // our read and our write, so only one of them can succeed.
      () => _db.runTransaction<void>((transaction) async {
        final taken = await transaction.get(reservation);
        if (taken.exists) {
          if (taken.data()!['uid'] == uid) return;
          throw const AuthFailure('That nickname is taken.');
        }
        transaction.set(reservation, {'uid': uid, 'nickname': nickname});
        transaction.set(profile, {'nickname': nickname, 'nicknameKey': key});
      }),
    );
  }

  @override
  Future<String?> nicknameOf(String uid) {
    return _translateErrors(() async {
      final profile = await _db.collection('users').doc(uid).get();
      return profile.data()?['nickname'] as String?;
    });
  }

  Future<T> _translateErrors<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseException catch (error) {
      throw AuthFailure(
        error.code == 'unavailable'
            ? 'No internet connection.'
            : 'Something went wrong. Please try again.',
      );
    }
  }
}
