/// API configuration for PrivaGate Mobile.
///
/// Supports `--dart-define` build-time overrides:
/// ```bash
/// flutter run \
///   --dart-define=BASE_URL=http://10.0.2.2:8000/api/v1 \
///   --dart-define=API_MODE=hybrid
/// ```
enum ApiMode {
  /// Live-first with automatic graceful fallback to the on-device offline
  /// engine (for text/export) and canonical mock payloads (for telemetry).
  hybrid('hybrid', 'Hybrid'),

  /// Strict live mode — never falls back to offline/mock data.
  live('live', 'Live'),

  /// 100% air-gapped on-device Dart engine — zero network requests.
  offline('offline', 'Offline'),

  /// Offline demo mode — uses canonical synthetic mock data.
  mock('mock', 'Mock');

  final String rawValue;
  final String label;

  const ApiMode(this.rawValue, this.label);

  static ApiMode parse(String? raw) {
    switch (raw?.toLowerCase()) {
      case 'live':
        return ApiMode.live;
      case 'offline':
        return ApiMode.offline;
      case 'mock':
        return ApiMode.mock;
      case 'hybrid':
      default:
        return ApiMode.hybrid;
    }
  }
}

class ApiConstants {
  ApiConstants._();

  /// Base URL for the `privagate-web-laravel` versioned REST API.
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );

  /// Raw API mode string from `--dart-define=API_MODE=hybrid|live|mock`.
  static const String _apiModeRaw = String.fromEnvironment(
    'API_MODE',
    defaultValue: 'hybrid',
  );

  /// Parsed [ApiMode] (defaults to [ApiMode.hybrid]).
  static ApiMode get apiMode => ApiMode.parse(_apiModeRaw);

  /// SRS Section 3: short 2000 ms timeout for live-first hybrid resolution.
  static const Duration hybridTimeout = Duration(milliseconds: 2000);

  /// Health probe timeout used during SplashPage and GovControlPage checks.
  static const Duration healthTimeout = Duration(milliseconds: 1500);

  /// Longer timeout when strictly in [ApiMode.live] (e.g. PDF/DOCX extraction).
  static const Duration liveTimeout = Duration(seconds: 15);

  /// Max allowed upload size for local PDF/DOCX/JPG/PNG processing (10 MB).
  static const int maxUploadBytes = 10 * 1024 * 1024;

  // Health endpoint
  static const String health = '/health';

  // Auth endpoints
  static const String authLogin = '/auth/login';
  static const String authMe = '/auth/me';

  // Protection endpoints
  static const String protectText = '/protect/text';
  static const String protectFile = '/protect/file';

  // Ephemeral RAM Vault endpoints
  static const String vaultRehydrate = '/vault/rehydrate';
  static String vaultPurge(String vaultToken) => '/vault/$vaultToken';

  // Evaluation & Audit endpoints (SRS Section 6 & 8.C-D)
  static const String evaluationRun = '/evaluation/run';
  static const String evaluationUtilityBenchmark =
      '/evaluation/utility-benchmark';
  static const String auditLogs = '/audit/logs';

  // Government Oversight endpoints (SRS Section 6 & 8.B)
  static const String govTelemetry = '/gov/telemetry';
  static const String govToggle = '/gov/toggle';
  static const String govInstitutions = '/gov/institutions';
  static String govInstitutionStatus(int id) => '/gov/institutions/$id/status';
}
