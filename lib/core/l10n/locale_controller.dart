import 'package:flutter/widgets.dart';
import 'package:privagate_mobile/core/config/runtime_config.dart';
import 'package:privagate_mobile/core/l10n/app_localizations.dart';

/// Reactive localization controller synced with [RuntimeConfig.languageCode].
///
/// Preloads `en.json`, `fr.json`, and `ar.json` so switching languages in
/// [PrivagateDrawer] updates the entire UI synchronously with zero flicker.
class LocaleController extends ChangeNotifier {
  final RuntimeConfig _runtimeConfig;
  final Map<String, AppLocalizations> _cache = {};

  AppLocalizations _current = const AppLocalizations(
    languageCode: 'EN',
    strings: {},
    fallbackEn: {},
  );

  LocaleController(this._runtimeConfig) {
    _runtimeConfig.addListener(_onRuntimeConfigChanged);
  }

  AppLocalizations get current => _current;
  String get languageCode => _current.languageCode;
  bool get isRtl => _current.isRtl;

  Future<void> init({AssetBundle? bundle}) async {
    final loaded = await Future.wait(
      AppLocalizations.supportedCodes.map(
        (code) => AppLocalizations.load(code, bundle: bundle),
      ),
    );
    for (final l10n in loaded) {
      _cache[l10n.languageCode] = l10n;
    }
    _applyCode(_runtimeConfig.languageCode);
  }

  void _onRuntimeConfigChanged() {
    _applyCode(_runtimeConfig.languageCode);
  }

  void _applyCode(String code) {
    final upper = code.toUpperCase();
    final next = _cache[upper] ?? _cache['EN'];
    if (next != null && next.languageCode != _current.languageCode) {
      _current = next;
      notifyListeners();
    } else if (next != null && _current.t('app.name') == 'app.name') {
      _current = next;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _runtimeConfig.removeListener(_onRuntimeConfigChanged);
    super.dispose();
  }
}

/// InheritedNotifier exposing [AppLocalizations] down the widget tree.
class LocaleScope extends InheritedNotifier<LocaleController> {
  const LocaleScope({
    super.key,
    required LocaleController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppLocalizations of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LocaleScope>();
    return scope?.notifier?.current ??
        const AppLocalizations(
          languageCode: 'EN',
          strings: {},
          fallbackEn: {},
        );
  }
}

/// Ergonomic `context.tr('key.path')` helper for any widget.
extension LocalizationContext on BuildContext {
  AppLocalizations get l10n => LocaleScope.of(this);
  String tr(String key) => LocaleScope.of(this).t(key);
}
