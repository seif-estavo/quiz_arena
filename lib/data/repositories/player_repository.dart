import '../../models/player.dart';

/// The player profiles kept on this phone.
abstract class PlayerRepository {
  /// The guest of this phone, created the first time it is needed.
  Future<Player> guest();

  /// The profile of an account that already exists.
  Future<Player> forAccount({required String uid, String? nickname});

  /// The profile of a newly registered account. It takes over the guest
  /// profile, so the matches played as a guest stay with the player.
  Future<Player> claimGuest({required String uid, required String nickname});
}
