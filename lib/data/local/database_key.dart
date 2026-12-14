import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The password of the local database. It is made on this phone and kept in
/// secure storage, so it is never written in the source code or the APK.
class DatabaseKey {
  static const _storageKey = 'database_key';
  static const _storage = FlutterSecureStorage();

  static Future<String> loadOrCreate() async {
    final saved = await _storage.read(key: _storageKey);
    if (saved != null) return saved;

    final random = Random.secure();
    final bytes = List.generate(32, (_) => random.nextInt(256));
    final key = base64Encode(bytes);
    await _storage.write(key: _storageKey, value: key);
    return key;
  }
}
