import 'package:flutter/material.dart';
import 'package:privagate_mobile/core/config/api_constants.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mutable runtime configuration singleton registered in `get_it`.
///
/// Allows switching the Laravel gateway `baseUrl` and `apiMode` (`hybrid|live|mock`)
/// live inside `GovControlPage` without rebuilding the APK during judging.
/// Persists only non-PII connectivity settings.
class RuntimeConfig extends ChangeNotifier {
  static final RegExp _trailingSlashes = RegExp(r'/+$');
  static const _kBaseUrlKey = 'privagate_runtime_base_url';
  static const _kApiModeKey = 'privagate_runtime_api_mode';

  /// Language code (`EN`, `FR`, `AR`) for the PRIVAGATE top bar switcher.
  static const _kLanguageKey = 'privagate_language_code';
  static const _kThemeModeKey = 'privagate_theme_mode';

  final SharedPreferences _prefs;

  String _baseUrl;
  ApiMode _apiMode;
  String _languageCode;
  ThemeMode _themeMode;
  DataSourceType _detectedSource;
  String? _lastHealthMessage;

  RuntimeConfig(this._prefs)
      : _baseUrl = _prefs.getString(_kBaseUrlKey) ?? ApiConstants.baseUrl,
        _apiMode = ApiMode.parse(_prefs.getString(_kApiModeKey)) == ApiMode.hybrid &&
                _prefs.getString(_kApiModeKey) == null
            ? ApiConstants.apiMode
            : ApiMode.parse(_prefs.getString(_kApiModeKey)),
        _languageCode = _prefs.getString(_kLanguageKey) ?? 'EN',
        _themeMode = _parseThemeMode(_prefs.getString(_kThemeModeKey)),
        _detectedSource = DataSourceType.mockFallback;

  static ThemeMode _parseThemeMode(String? raw) {
    switch (raw) {
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      case 'light':
      default:
        return ThemeMode.light;
    }
  }

  String get baseUrl => _baseUrl;
  ApiMode get apiMode => _apiMode;
  String get languageCode => _languageCode;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  DataSourceType get detectedSource => _detectedSource;
  String? get lastHealthMessage => _lastHealthMessage;

  Future<void> updateLanguage(String code) async {
    _languageCode = code;
    await _prefs.setString(_kLanguageKey, code);
    notifyListeners();
  }

  Future<void> updateThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs.setString(_kThemeModeKey, mode.name);
    notifyListeners();
  }

  Future<void> toggleThemeMode() => updateThemeMode(
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
      );

  Future<void> updateBaseUrl(String newUrl) async {
    final trimmed = newUrl.trim().replaceAll(_trailingSlashes, '');
    if (trimmed.isEmpty) return;
    _baseUrl = trimmed;
    await _prefs.setString(_kBaseUrlKey, trimmed);
    notifyListeners();
  }

  Future<void> updateApiMode(ApiMode mode) async {
    _apiMode = mode;
    await _prefs.setString(_kApiModeKey, mode.rawValue);
    if (mode == ApiMode.mock) {
      _detectedSource = DataSourceType.mockFallback;
    } else if (mode == ApiMode.offline) {
      _detectedSource = DataSourceType.offline;
    }
    notifyListeners();
  }

  void updateHealthStatus({
    required bool isLive,
    String? message,
  }) {
    if (_apiMode == ApiMode.offline) {
      _detectedSource = DataSourceType.offline;
    } else if (_apiMode == ApiMode.mock) {
      _detectedSource = DataSourceType.mockFallback;
    } else {
      _detectedSource =
          isLive ? DataSourceType.live : DataSourceType.mockFallback;
    }
    _lastHealthMessage = message;
    notifyListeners();
  }
}
