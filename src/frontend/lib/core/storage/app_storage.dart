import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Keys
const String _kAccessToken  = 'access_token';
const String _kRefreshToken = 'refresh_token';
const String _kUserRole     = 'user_role';
const String _kTenantId     = 'tenant_id';
const String _kOnboardingSeen = 'onboarding_seen';
const String _kLanguage     = 'language_pref';
const String _kThemeMode    = 'theme_mode';

class AppStorage {
  AppStorage._();

  static const _secure = FlutterSecureStorage(
    aOptions: AndroidOptions(),
  );

  // ── Tokens ────────────────────────────────────────────────────────────
  static Future<void> saveTokens({
    required String access,
    required String refresh,
  }) async {
    await Future.wait([
      _secure.write(key: _kAccessToken,  value: access),
      _secure.write(key: _kRefreshToken, value: refresh),
    ]);
  }

  static Future<String?> getAccessToken()  => _secure.read(key: _kAccessToken);
  static Future<String?> getRefreshToken() => _secure.read(key: _kRefreshToken);

  static Future<void> clearTokens() async {
    await Future.wait([
      _secure.delete(key: _kAccessToken),
      _secure.delete(key: _kRefreshToken),
      _secure.delete(key: _kUserRole),
      _secure.delete(key: _kTenantId),
    ]);
  }

  // ── User info (stored securely) ────────────────────────────────────────
  static Future<void> saveUserInfo({
    required String role,
    required String tenantId,
  }) async {
    await Future.wait([
      _secure.write(key: _kUserRole,  value: role),
      _secure.write(key: _kTenantId,  value: tenantId),
    ]);
  }

  static Future<String?> getUserRole() => _secure.read(key: _kUserRole);
  static Future<String?> getTenantId() => _secure.read(key: _kTenantId);

  // ── Preferences (non-sensitive) ────────────────────────────────────────
  static Future<bool> isOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kOnboardingSeen) ?? false;
  }

  static Future<void> setOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboardingSeen, true);
  }

  static Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kLanguage) ?? 'en';
  }

  static Future<void> setLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLanguage, lang);
  }

  static Future<String> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kThemeMode) ?? 'light';
  }

  static Future<void> setThemeMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kThemeMode, mode);
  }

  static Future<bool> hasValidTokens() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }
}
