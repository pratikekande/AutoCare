import 'package:shared_preferences/shared_preferences.dart';

/// Persists the JWT so the user stays logged in after a refresh / app restart.
class TokenStorage {
  static const _key = 'auth_token';

  Future<String?> readToken() async =>
      (await SharedPreferences.getInstance()).getString(_key);

  Future<void> saveToken(String token) async =>
      (await SharedPreferences.getInstance()).setString(_key, token);

  Future<void> clear() async =>
      (await SharedPreferences.getInstance()).remove(_key);
}
