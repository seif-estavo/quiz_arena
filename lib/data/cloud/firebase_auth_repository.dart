import 'package:firebase_auth/firebase_auth.dart';

import '../repositories/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);

  final FirebaseAuth _auth;

  @override
  AuthUser? get currentUser {
    final user = _auth.currentUser;
    if (user == null) return null;
    return AuthUser(uid: user.uid, nickname: user.displayName);
  }

  @override
  Future<AuthUser> register({required String email, required String password}) {
    return _translateErrors(() async {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return AuthUser(uid: credential.user!.uid);
    });
  }

  @override
  Future<void> saveNickname(String nickname) async {
    try {
      await _auth.currentUser?.updateDisplayName(nickname);
    } on FirebaseAuthException {
      // Not fatal: without it, the next sign-in reads the profile again.
    }
  }

  @override
  Future<void> deleteAccount() {
    return _translateErrors(() async => _auth.currentUser?.delete());
  }

  @override
  Future<AuthUser> signIn({required String email, required String password}) {
    return _translateErrors(() async {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user!;
      return AuthUser(uid: user.uid, nickname: user.displayName);
    });
  }

  @override
  Future<void> sendPasswordReset(String email) {
    return _translateErrors(() => _auth.sendPasswordResetEmail(email: email));
  }

  @override
  Future<void> signOut() => _auth.signOut();

  Future<T> _translateErrors<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(messageFor(error.code));
    }
  }

  static String messageFor(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'user-not-found':
      case 'wrong-password':
        // One message for all three, so it does not reveal who has an account.
        return 'Wrong email or password.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'invalid-email':
        return 'Enter a valid email.';
      case 'weak-password':
        return 'Choose a stronger password.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Wait a moment and try again.';
      case 'network-request-failed':
        return 'No internet connection.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
