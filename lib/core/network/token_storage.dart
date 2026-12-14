import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists only the Sanctum Bearer token and non-PII institution profile.
///
/// Zero-PII Policy: Raw customer text, protected text, and vault mappings
/// are NEVER persisted to local storage.
class TokenStorage {
  static const _kTokenKey = 'himayagate_sanctum_token';
  static const _kUserProfileKey = 'himayagate_user_profile';

  final SharedPreferences _prefs;

  const TokenStorage(this._prefs);

  String? getToken() => _prefs.getString(_kTokenKey);

  Future<void> saveToken(String token) async {
    await _prefs.setString(_kTokenKey, token);
  }

  Map<String, dynamic>? getUserProfile() {
    final raw = _prefs.getString(_kUserProfileKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUserProfile(Map<String, dynamic> profile) async {
    await _prefs.setString(_kUserProfileKey, jsonEncode(profile));
  }

  Future<void> clear() async {
    await _prefs.remove(_kTokenKey);
    await _prefs.remove(_kUserProfileKey);
  }
}
