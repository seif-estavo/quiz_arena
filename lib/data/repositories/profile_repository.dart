/// The part of a player's profile that is shared through the cloud.
abstract class ProfileRepository {
  /// Reserves [nickname] for the account and saves its profile. Throws an
  /// AuthFailure when another account already has the name.
  Future<void> claimNickname({required String uid, required String nickname});

  /// Null when the account has no profile yet.
  Future<String?> nicknameOf(String uid);
}
