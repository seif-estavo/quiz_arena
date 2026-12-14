/// A signed-in account, without any Firebase types.
class AuthUser {
  const AuthUser({required this.uid, this.nickname});

  final String uid;
  final String? nickname;
}

/// A sign-in problem with a message that can be shown to the player.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;
}

abstract class AuthRepository {
  /// Null when nobody is signed in.
  AuthUser? get currentUser;

  Future<AuthUser> register({
    required String email,
    required String password,
    required String nickname,
  });

  Future<AuthUser> signIn({required String email, required String password});

  Future<void> sendPasswordReset(String email);

  Future<void> signOut();
}
