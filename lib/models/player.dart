class Player {
  const Player({required this.id, required this.nickname, this.firebaseUid});

  /// Created on this phone, so a guest has one too.
  final String id;
  final String nickname;

  /// The account id from Firebase. A guest has none.
  final String? firebaseUid;

  bool get isGuest => firebaseUid == null;
}
