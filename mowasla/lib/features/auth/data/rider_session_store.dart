import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class RiderSessionStore {
  static const String _tokenKey = 'rider_token';
  static const String _userKey = 'rider_user';

  static Future<void> save({
    required String token,
    required Map<String, dynamic> user,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, jsonEncode(user));
  }

  static Future<String?> token() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<Map<String, dynamic>?> user() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userKey);
    if (raw == null || raw.isEmpty) { 
      return null;
    }

    return jsonDecode(raw) as Map<String, dynamic>;
  }
}
