import 'package:hive/hive.dart';

class TokenStorage {
  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _userJsonKey = 'user_json';
  static const _boxName = 'auth_session';

  Box<String> get _box => Hive.box<String>(_boxName);

  Future<String?> get accessToken async => _box.get(_accessTokenKey);
  Future<String?> get refreshToken async => _box.get(_refreshTokenKey);
  Future<String?> get userJson async => _box.get(_userJsonKey);

  Future<void> saveTokens(
      {required String accessToken, required String refreshToken}) async {
    await _box.put(_accessTokenKey, accessToken);
    await _box.put(_refreshTokenKey, refreshToken);
  }

  Future<void> saveUserJson(String json) async {
    await _box.put(_userJsonKey, json);
  }

  Future<void> clear() async {
    await _box.clear();
  }
}
