import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// تخزين محلي للتوكن والثيم.
class TokenStore {
  TokenStore._();

  static const String _tokenKey = 'bah_token';
  static const String _userKey = 'bah_user';
  static const String _themeKey = 'bah_theme';

  static Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  static Future<String?> readToken() async =>
      (await _prefs).getString(_tokenKey);

  static Future<Map<String, dynamic>?> readUser() async {
    final String? raw = (await _prefs).getString(_userKey);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  static Future<void> writeSession(String? token, Map<String, dynamic>? user) async {
    final SharedPreferences prefs = await _prefs;
    if (token == null) {
      await prefs.remove(_tokenKey);
    } else {
      await prefs.setString(_tokenKey, token);
    }
    if (user == null) {
      await prefs.remove(_userKey);
    } else {
      await prefs.setString(_userKey, jsonEncode(user));
    }
  }

  static Future<String> readThemeMode() async =>
      (await _prefs).getString(_themeKey) ?? 'system';

  static Future<void> writeThemeMode(String mode) async {
    final SharedPreferences prefs = await _prefs;
    await prefs.setString(_themeKey, mode);
  }
}
