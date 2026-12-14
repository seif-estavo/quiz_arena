import 'dart:math';

/// A random 32-character id, unlikely ever to be repeated on any phone.
String newId() {
  final random = Random.secure();
  return List.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}
