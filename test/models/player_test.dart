import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/models/player.dart';

void main() {
  test('a player without a Firebase account is a guest', () {
    const guest = Player(id: 'p1', nickname: 'Guest');
    const member = Player(id: 'p2', nickname: 'QuizFan', firebaseUid: 'abc');

    expect(guest.isGuest, isTrue);
    expect(member.isGuest, isFalse);
  });
}
