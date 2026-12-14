import 'package:flutter/foundation.dart';
import 'package:himayagate_mobile/core/config/api_constants.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mutable runtime configuration singleton registered in `get_it`.
///
/// Allows switching the Laravel gateway `baseUrl` and `apiMode` (`hybrid|live|mock`)
/// live inside `GovControlPage` without rebuilding the APK during judging.
/// Persists only non-PII connectivity settings.
class RuntimeConfig extends ChangeNotifier {
  static const _kBaseUrlKey = 'himayagate_runtime_base_url';
  static const _kApiModeKey = 'himayagate_runtime_api_mode';

  final SharedPreferences _prefs;

  String _baseUrl;
  ApiMode _apiMode;
  DataSourceType _detectedSource;
  String? _lastHealthMessage;

  RuntimeConfig(this._prefs)
      : _baseUrl = _prefs.getString(_kBaseUrlKey) ?? ApiConstants.baseUrl,
        _apiMode = ApiMode.parse(_prefs.getString(_kApiModeKey)) == ApiMode.hybrid &&
                _prefs.getString(_kApiModeKey) == null
            ? ApiConstants.apiMode
            : ApiMode.parse(_prefs.getString(_kApiModeKey)),
        _detectedSource = DataSourceType.mockFallback;

  String get baseUrl => _baseUrl;
  ApiMode get apiMode => _apiMode;
  DataSourceType get detectedSource => _detectedSource;
  String? get lastHealthMessage => _lastHealthMessage;

  Future<void> updateBaseUrl(String newUrl) async {
    final trimmed = newUrl.trim().replaceAll(RegExp(r'/+$'), '');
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
    }
    notifyListeners();
  }

  void updateHealthStatus({
    required bool isLive,
    String? message,
  }) {
    _detectedSource = isLive ? DataSourceType.live : DataSourceType.mockFallback;
    _lastHealthMessage = message;
    notifyListeners();
  }
}
