import 'package:shared_preferences/shared_preferences.dart';

class TokenSharedPref {
  final SharedPreferences _prefs;
  static const String _tokenKey = 'jwt_token';
  static const String _userKey = 'user_data';

  TokenSharedPref(this._prefs);

  Future<void> saveToken(String token) async {
    await _prefs.setString(_tokenKey, token);
  }

  String? getToken() {
    return _prefs.getString(_tokenKey);
  }

  Future<void> saveUserData(String jsonStr) async {
    await _prefs.setString(_userKey, jsonStr);
  }

  String? getUserData() {
    return _prefs.getString(_userKey);
  }

  Future<void> clear() async {
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_userKey);
  }

  bool hasToken() {
    return _prefs.containsKey(_tokenKey);
  }
}
