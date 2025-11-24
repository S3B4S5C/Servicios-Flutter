import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AppSecureStorage {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const _keyAccess = 'access_token';
  static const _keyRefresh = 'refresh_token';
  static const _keyRole = 'user_role';
  static const _keyUser = 'user_data';

  static Future<void> saveTokens(String access, String refresh) async {
    await _storage.write(key: _keyAccess, value: access);
    await _storage.write(key: _keyRefresh, value: refresh);
  }

  static Future<String?> getAccessToken() =>
      _storage.read(key: _keyAccess);

  static Future<String?> getRefreshToken() =>
      _storage.read(key: _keyRefresh);

  static Future<void> saveRole(String role) =>
      _storage.write(key: _keyRole, value: role);

  static Future<String?> getRole() =>
      _storage.read(key: _keyRole);

  static Future<void> saveUser(String userJson) =>
      _storage.write(key: _keyUser, value: userJson);

  static Future<String?> getUser() =>
      _storage.read(key: _keyUser);

  static Future<void> clear() => _storage.deleteAll();
}
