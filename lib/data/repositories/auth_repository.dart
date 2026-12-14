/// A signed-in account, without any Firebase types.
class AuthUser {
  const AuthUser({required this.uid, this.nickname});

  final String uid;

  /// Set only after the nickname has been reserved.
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

  Future<AuthUser> register({required String email, required String password});

  /// Stores the reserved nickname on the signed-in account.
  Future<void> saveNickname(String nickname);

  /// Removes the signed-in account, to undo a registration that could not
  /// be completed.
  Future<void> deleteAccount();

  Future<AuthUser> signIn({required String email, required String password});

  Future<void> sendPasswordReset(String email);

  Future<void> signOut();
}
