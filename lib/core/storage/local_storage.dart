import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../config/constants.dart';

class LocalStorage {
  LocalStorage._();

  static late final SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static String? getToken() => _prefs.getString(AppConstants.tokenKey);

  static Future<bool> saveToken(String token) =>
      _prefs.setString(AppConstants.tokenKey, token);

  static Future<bool> removeToken() =>
      _prefs.remove(AppConstants.tokenKey);

  static String? getCachedUser() => _prefs.getString(AppConstants.userKey);

  static Future<bool> cacheUser(Map<String, dynamic> userJson) =>
      _prefs.setString(AppConstants.userKey, jsonEncode(userJson));

  static Future<bool> clearAll() async {
    await removeToken();
    return _prefs.remove(AppConstants.userKey);
  }
}
