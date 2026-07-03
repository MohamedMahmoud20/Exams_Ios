import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SharedPreference {
  static const _storage = FlutterSecureStorage();

  static Future<void> init() async {}

  static Future<void> setData({
    required String key,
    required String value,
  }) async {
    await _storage.write(key: key, value: value);
  }

  static Future<String?> getData({required String key}) async {
    return await _storage.read(key: key);
  }

  static Future<void> removeData({required String key}) async {
    await _storage.delete(key: key);
  }

  static Future<bool> isOnboarded() async {
    final val = await _storage.read(key: 'onboarded');
    return val == 'true';
  }

  static Future<void> setOnboarded() async {
    await _storage.write(key: 'onboarded', value: 'true');
  }

  static const String _userKey = 'user';

  static Future<void> setUser(Map<String, dynamic>? user) async {
    if (user == null) {
      await _storage.delete(key: _userKey);
      return;
    }
    await _storage.write(key: _userKey, value: jsonEncode(user));
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final raw = await _storage.read(key: _userKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>?;
      return decoded;
    } catch (_) {
      return null;
    }
  }

  static Future<void> updateUser(Map<String, dynamic> updates) async {
    final current = await getUser();
    if (current == null) return;
    final updated = Map<String, dynamic>.from(current)..addAll(updates);
    await setUser(updated);
  }

  static const String _tokenKey = 'userToken';

  static Future<void> setToken(String? token) async {
    if (token == null || token.isEmpty) {
      await _storage.delete(key: _tokenKey);
      return;
    }
    await _storage.write(key: _tokenKey, value: token);
  }

  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  static const String _loginMethodKey = 'loginMethod';

  static Future<void> setLoginMethod(String? method) async {
    if (method == null || method.isEmpty) {
      await _storage.delete(key: _loginMethodKey);
      return;
    }
    await _storage.write(key: _loginMethodKey, value: method.toLowerCase());
  }

  static Future<String?> getLoginMethod() async {
    return await _storage.read(key: _loginMethodKey);
  }

  static Future<void> saveTokenFromResponse(Map<String, dynamic>? response, {String? provider}) async {
    if (response == null) return;
    final token = response['token'];
    if (token != null && token is String && token.isNotEmpty) {
      await setToken(token);
    }
    if (provider != null) {
      await setLoginMethod(provider);
    }
    final data = response['data'];
    final userFromData = data is Map<String, dynamic> ? data['user'] : null;
    final user = userFromData ?? response['user'];
    if (user != null && user is Map<String, dynamic>) {
      await setUser(user);
    }
  }

  static const String _lastLoginEmailKey = 'lastLoginEmail';

  static Future<void> setLastLoginEmail(String? email) async {
    if (email == null || email.isEmpty) {
      await _storage.delete(key: _lastLoginEmailKey);
      return;
    }
    await _storage.write(key: _lastLoginEmailKey, value: email);
  }

  static Future<String?> getLastLoginEmail() async {
    return await _storage.read(key: _lastLoginEmailKey);
  }

  static Future<void> logout() async {
    final user = await getUser();
    final email = user?['email']?.toString().trim();
    if (email != null && email.isNotEmpty) {
      await setLastLoginEmail(email);
    }
    await _storage.delete(key: _userKey);
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _loginMethodKey);
  }

  static Future<void> deleteAccount() async {
    await _storage.deleteAll();
  }

  static const String _isArabicKey = 'isArabic';

  static Future<void> setLocaleIsArabic(bool value) async {
    await _storage.write(key: _isArabicKey, value: value.toString());
  }

  static Future<bool> getLocaleIsArabic() async {
    final v = await _storage.read(key: _isArabicKey);
    if (v == null) return true;
    return v == 'true';
  }

  static const String _scenarioKey = 'uiScenario';

  static Future<String> getScenario() async {
    final v = await _storage.read(key: _scenarioKey);
    return v == 'new' ? 'new' : 'returning';
  }

  static Future<void> setScenario(String scenario) async {
    await _storage.write(key: _scenarioKey, value: scenario);
  }
}
