// Nho nguoi dang dang nhap.
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';

class Session {
  static const String _key = 'session_user';

  /// Nguoi dang dang nhap, null neu chua dang nhap.
  static UserModel? user;

  /// Goi khi mo app.
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(_key);
    if (text == null) {
      user = null;
      return;
    }
    try {
      user = UserModel.fromJson(jsonDecode(text) as Map<String, dynamic>);
    } catch (_) {
      // Du lieu luu bi hong thi coi nhu chua dang nhap.
      user = null;
      await prefs.remove(_key);
    }
  }

  static Future<void> save(UserModel value) async {
    user = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(value.toJson()));
  }

  static Future<void> clear() async {
    user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
