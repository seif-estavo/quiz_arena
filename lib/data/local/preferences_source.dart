import 'package:shared_preferences/shared_preferences.dart';

class PreferencesSource {
  static const _darkModeKey = 'dark_mode';

  static Future<bool> loadDarkMode() async {
    final preferences = SharedPreferencesAsync();
    return await preferences.getBool(_darkModeKey) ?? false;
  }

  static Future<void> saveDarkMode(bool isDarkMode) async {
    final preferences = SharedPreferencesAsync();
    await preferences.setBool(_darkModeKey, isDarkMode);
  }
}
