# PRIVAGATE Mobile (`privagate_mobile`)

**PRIVAGATE — Protect Before You Share.**  
Sovereign Flutter mobile application built with Feature-First Clean Architecture (`Presentation -> Domain <- Data`), BLoC state management (`flutter_bloc`), Dependency Injection (`get_it`), and a Hybrid Live-First + Mock Fallback data layer.

PRIVAGATE detects, validates, and pseudonymizes sensitive personal, financial, and institutional data (names, addresses, Algerian phone numbers, emails, dates of birth, RIB/RIP, CCP, NIF, NIN, and payment cards) across pasted text, digital documents (`PDF`, `DOCX`, `JPG`, `PNG`), and camera scans before sharing with external AI platforms or third-party services, aligned with **Algerian Law 18-07** and **Law 25-11** (Official Gazette No. 48, 24 July 2025).

---

## 1. Tech Stack & Included Packages (`pubspec.yaml`)

| Category | Package / Tool | Purpose |
| :--- | :--- | :--- |
| Framework | Flutter (`>= 3.32.8`, Dart `^3.8.1`) | Android mobile runtime (`android/`) |
| State Management | `flutter_bloc ^9.1.0` | Predictable `Event -> Bloc -> State` flows across all 4 features |
| Value Equality | `equatable ^2.0.7` | Structural equality for entities, states, events, and failures |
| Functional Error Handling | `dartz ^0.10.1` | Typed `Either<Failure, T>` contracts between Domain and Data layers |
| Dependency Injection | `get_it ^8.0.3` | Centralized service locator (`lib/injection_container.dart`) |
| Networking | `dio ^5.8.0` | HTTP client with dynamic `BASE_URL`, `2000 ms` hybrid timeout, and Zero-PII interceptor |
| Document Picker | `file_picker ^9.0.0` | Local `PDF`, `DOCX`, `JPG`, `PNG` selection (`Max 10 MB`) |
| Local Preferences | `shared_preferences ^2.5.2` | Non-PII Sanctum session token, institution profile, and runtime settings persistence |
| Testing | `flutter_test`, `bloc_test ^10.0.0`, `mocktail ^1.0.4` | Unit, BLoC, repository hybrid-fallback, and widget tests |

---

## 2. What Is Included in the Project

### A. Core Infrastructure (`lib/core/`)

- **Configuration:**
  - `lib/core/config/api_constants.dart` — Build-time `--dart-define` defaults (`BASE_URL`, `API_MODE`), timeouts (`2000 ms` hybrid, `1500 ms` health, `15 s` live), `10 MB` upload cap, and all `/api/v1` endpoint paths.
  - `lib/core/config/runtime_config.dart` — Reactive `ChangeNotifier` singleton allowing live runtime updates to `baseUrl`, `apiMode` (`hybrid`, `live`, `mock`), `languageCode` (`EN`, `FR`, `AR`), and `/health` status without rebuilding the APK.
- **Error Handling:**
  - `lib/core/error/exceptions.dart` — Typed Data-layer exceptions (`ScannedPdfException` 422, `InstitutionSuspendedException` 403, `GatewayDisabledException` 503, `UnauthorizedException` 401, `FileTooLargeException` 413, `NetworkException`, `ServerException`).
  - `lib/core/error/failures.dart` — Typed Domain-layer `Equatable` failures mapped cleanly from exceptions.
- **Networking & Zero-PII Hygiene:**
  - `lib/core/network/token_storage.dart` — Persists only the Sanctum token and non-PII user/institution profile.
  - `lib/core/network/auth_interceptor.dart` — Injects `Authorization: Bearer <token>` and `X-Client-Channel: mobile`; intentionally omits body logging so raw PII never appears in device logs.
  - `lib/core/network/dio_client.dart` — Applies `RuntimeConfig.baseUrl` and timeouts dynamically on each request (preserving per-request `customTimeout` overrides) and exposes `probeHealth()` (`GET /api/v1/health`, `1000 ms` timeout).
- **Design System, Typography & RTL Support:**
  - `VISUAL_IDENTITY_REPORT.md` — Comprehensive visual identity report covering brand philosophy, Midnight Obsidian & Cyber Teal color tokens, typography scale, motion identity, and screen-by-screen visual anatomy.
  - `lib/core/theme/app_theme.dart` — Material 3 light theme using the **Midnight Obsidian & Cyber Teal** palette (`#09131F` Obsidian Ink, `#132236` Deep Slate Night, `#0D9488` / `#F0FDFA` Cyber Teal, `#059669` Signal Emerald, `#E11D48` Muted Rose-Red, `#D97706` Warm Amber, `#F4F7FA` Cool Pearl, `#DDE5EF` Mist Slate), full Material 3 `TextTheme` + centralized `AppTypography` tokens (with `FontFeature.tabularFigures()` for jitter-free KPIs and TTL countdowns, plus monospace technical tokens), and `TextDirectionHelper` for automatic Arabic RTL / French-English LTR text alignment.
- **Shared Navigation & Widgets:**
  - `lib/core/widgets/privagate_logo_badge.dart` — Unified brand emblem backed by `assets/icon/app_icon_rounded.png`, decoding at physical display resolution (`cacheWidth` / `cacheHeight` via `MediaQuery.devicePixelRatioOf`) to avoid oversized bitmap memory usage.
  - `lib/core/widgets/privagate_app_bar.dart` — Shared minimalist `PrivagateAppBar` (`72 dp` height, `20 px` bottom curve, Obsidian Ink gradient, `16 dp` grid-aligned `44×44 dp` menu and notification buttons with Signal Emerald unread indicator, plus `showBackButton` / `title` / `trailing` mode for sub-pages).
  - `lib/core/widgets/privagate_body_kit.dart` — Reusable UI/UX rule-enforcing body primitives (`PrivagateSectionHeader`, `PrivagateSurfaceCard`, `PrivagateTrustBanner`, `PrivagatePrimaryCta`, `PrivagateKpiTile`) backed by `AppSpacing` (`16 dp` horizontal screen grid, `28 dp` bottom clearance above the curved navbar, `16 dp` card padding, `16 px` card radii, `12 dp` card gap, `18 dp` section gap) with zero double `SafeArea` insets across shell tabs and full RTL directional alignment (`EdgeInsetsDirectional`, `PositionedDirectional`, auto-mirroring icons).
  - `lib/core/widgets/curved_bottom_nav_bar.dart` — Reusable 5-tab `CurvedBottomNavBar` (`Home`, `Shield`, `Vault`, `Policy`, `Settings`) wrapped in a `RepaintBoundary` and caching the tab row via `AnimatedBuilder.child` so only the sliding semicircular concave cradle (`Curves.easeOutCubic`, `380 ms`) and spring-rise active icon (`Curves.easeOutBack`) repaint per frame; includes full RTL mirroring, `FittedBox` responsive labels for EN/FR/AR, `Semantics` accessibility, `MediaQuery.paddingOf` SafeArea handling, and haptic feedback.
  - `lib/core/widgets/privagate_drawer.dart` — Minimalist 5-tab navigation drawer with flat Obsidian Ink header (brand logo + user name + institution badge), single-line `48 dp` touch-target workspace items (with live active Vault count badge), Arabic-safe `letterSpacing`, compliance shortcuts (`Verify Zero-PII Audit Logs`, `How PRIVAGATE Works`), segmented `English | Français | عربي` language switcher, and pinned soft-rose `Sign Out` footer.
  - `lib/core/navigation/main_shell_page.dart` — 5-tab application shell defaulting to **Tab 0 (`HomeDashboardPage`)**, lazily mounting tabs on first visit (`_visitedTabs`) inside `IndexedStack` with persistent per-tab nested `Navigator` stacks, post-frame drawer deep-linking to `AuditLogProofPage`, shared `PrivagateAppBar` (`MainShellPage.openDrawer` / `openNotifications`), scrollable `isScrollControlled` **Notifications** and **How PRIVAGATE Works** bottom sheets, Quick Action deep-linking into Shield (`Text | File | Scan`), re-tap-to-root, and `PopScope` back/drawer handling.
- **Multi-Language JSON Localization (`assets/lang/`, `lib/core/l10n/`):**
  - `assets/lang/en.json`, `assets/lang/fr.json`, and `assets/lang/ar.json` — Complete 100%-key-parity, minimalist microcopy dictionaries covering Login, Home, Shield, Result, Vault, Policy, Audit, Settings, Notifications, and How It Works.
  - `lib/core/l10n/app_localizations.dart` — Lightweight JSON loader (`AppLocalizations.load`) with dot-notation lookup (`t('shield.protectDocument')`), automatic English fallback, and `isRtl` flag for Arabic (`AR`).
  - `lib/core/l10n/locale_controller.dart` — Reactive `LocaleController` + `LocaleScope` (`context.tr(...)` extension) wired into `get_it` and `main.dart` (with reactive root `Directionality`) so switching between **English**, **Français**, and **عربي** in `PrivagateDrawer` translates the entire UI live and mirrors the layout to RTL for Arabic with zero restart.
- **App Branding & Android Launcher Icons (`assets/icon/`, `android/`):**
  - `assets/icon/app_icon.png` (`1024×1024` full-bleed) and `assets/icon/app_icon_rounded.png` (`1024×1024` rounded transparent) generated from the official PRIVAGATE split-shield emblem.
  - Android legacy `mipmap-*/ic_launcher.png`, adaptive safe-zone `mipmap-*/ic_launcher_foreground.png`, `mipmap-anydpi-v26/ic_launcher.xml`, and `values/colors.xml` (`#10172A` adaptive background).
  - Unused `web/` and `windows/` platform targets were removed to keep the repository focused on Android.
- **Base UseCase Contract:**
  - `lib/core/usecases/usecase.dart` — `UseCase<T, Params>` and `NoParams`.

---

### B. Feature Modules (`lib/features/`)

#### 1. Authentication (`lib/features/auth/`)
Sits outside the bottom navigation bar (`SplashPage -> LoginPage`).
- **Domain:** `AuthUser`, `AuthRepository`, `LoginUseCase`, `LoginDemoUseCase`, `GetCurrentUserUseCase`, `LogoutUseCase`.
- **Data:** `AuthUserModel`, `AuthRemoteDataSource` (`/auth/login`, `/auth/me`), `AuthMockDataSource` (synthetic `BNA-DZ`, `CPA-DZ`, `AGB-DZ` profiles), `AuthRepositoryImpl` (Hybrid live-first + mock fallback).
- **Presentation:** `AuthBloc` (`AuthEvent`, `AuthState`), `SplashPage` (`750 ms` startup with non-blocking background `/health` probe), `LoginPage` (high-contrast Cool Pearl canvas with elevated dark `PrivagateLogoBadge`, minimal copy, `AppTypography` + `PrivagateBodyKit` form card, and single-row horizontal sandbox bank demo buttons).

#### 2. Protection & Ephemeral Vault (`lib/features/protection/`)
Powers **Tab 1 (`Shield`)** and **Tab 2 (`Vault`)**.
- **Domain:** `ProtectionResult`, `ProtectionMode` (`personal`, `financial`, `strict`), `DataSourceType` (`live`, `mockFallback`), `DetectedSpan`, `SyntheticPreset` (4 FR/AR synthetic banking presets), `VaultSession`, `ProtectionRepository`, `ProtectTextUseCase`, `ProtectFileUseCase`, `RehydrateVaultUseCase`, `PurgeVaultUseCase`.
- **Data:** `ProtectionResultModel`, `DetectedSpanModel`, `ProtectionRemoteDataSource` (`/protect/text`, `/protect/file`, `/vault/rehydrate`, `DELETE /vault/{token}`), `ProtectionMockDataSource` (canonical SRS payload + dynamic offline FR/AR pseudonymizer with background isolate offloading via `compute` for inputs > `4000` characters + in-memory demo vault), `ProtectionRepositoryImpl` (Hybrid live-first + mock fallback; never masks `422`/`403`/`503`/`401` errors).
- **Presentation:**
  - `ProtectionBloc` (`ProtectionEvent`, `ProtectionState`) with 15-minute ephemeral vault session tracking and purge actions.
  - `ShieldInputPage` — Top `Text | File | Scan` switcher (supporting direct mode deep-linking from Home Quick Actions via `requestedModeIndex`), `PDF • DOCX • JPG • PNG` dropzone (`Max 10 MB • Local`), selected file preview card, **OpenCV Document Alignment** camera scan viewfinder, 3-way Protection Level selector (`Personal`, `Financial`, `Strict`), and `Protect Document` CTA.
  - `ShieldResultPage` — Unified `PrivagateAppBar` (`showBackButton: true`), masked output with inline highlighted placeholders, `Live Engine` / `Simulated Demo Data` status pill, latency & entity metrics, Balanced vs. Strict comparison toggle, preserved context chips, one-tap copy, local Rehydrate, Purge Vault, and navigation to `DiffInspectorPage`.
  - `DiffInspectorPage` — Unified `PrivagateAppBar`, segmented `Before (Raw)` / `After (Masked)` / `Entities` inspector with `AnimatedSwitcher`, span offsets, `Mod-97 Verified` / `Luhn Verified` badges, and over-masking warnings.
  - `VaultSessionPage` — **Ephemeral Vault (`الخزنة المؤقتة`)** displaying active in-memory sessions with a scoped `ValueNotifier<DateTime>` `_clock` (`ValueListenableBuilder`) so only the live `15m` TTL countdowns and header summary rebuild each second, per-session `Rehydrate` / `Purge`, localized empty state, and `Purge All` confirmation dialog.
  - **Shared Feature Widgets:** `EntityBadgeChip` (harmonized to the core Obsidian/Teal/Emerald/Amber palette), `HighlightedProtectedText`, `ModeSegmentedToggle`, `SourceStatusBadge`.

#### 3. Policy, Evaluation & Zero-Leakage Audit (`lib/features/evaluation/`)
Powers **Tab 3 (`Policy`)**.
- **Domain:** `EvaluationReport`, `EntityMetric`, `UtilityLossMetrics`, `AuditLogEntry`, `AuditLogsResult`, `EvaluationRepository`, `RunEvaluationUseCase`, `GetAuditLogsUseCase`.
- **Data:** `EvaluationReportModel`, `AuditLogEntryModel`, `EvaluationRemoteDataSource` (`/evaluation/run`, `/audit/logs`), `EvaluationMockDataSource` (canonical detection & audit datasets), `EvaluationRepositoryImpl`.
- **Presentation:**
  - `EvaluationBloc` (`EvaluationEvent`, `EvaluationState`) including live metadata-only Zero-PII search.
  - `EvaluationLabPage` (**Policy & Audit**) — `Compliant • Law 18-07 & 25-11` banner, `12 Entities Masked` & `96% Utility Score` KPIs, `Entity Breakdown` (`Names (NER)`, `RIB / CCP (Regex)`, `Phone Numbers`, `National ID (NIN)`, `Addresses`), `Leakage Check: 0 Leaks`, and **Digitally Certified** (`Cert #PG-9F4A • SHA-256`).
  - `AuditLogProofPage` — Uses the same minimalist `PrivagateAppBar` (drawer menu + notifications, no title) as root screens, structured with `PrivagateBodyKit` (`PrivagateTrustBanner`, 2-column `PrivagateKpiTile`, `PrivagateSectionHeader`, `PrivagateSurfaceCard` feed with pull-to-refresh) plus interactive Zero-PII live search and one-tap synthetic probe chips.

#### 4. Home Overview, Governance & Settings (`lib/features/governance/`)
Powers **Tab 0 (`Home` — default landing screen)** and **Tab 4 (`Settings`)**.
- **Domain:** `Institution`, `TelemetrySummary`, `GovernanceTelemetry`, `GovernanceRepository`, `GetTelemetryUseCase`, `ToggleGatewayUseCase`, `UpdateInstitutionStatusUseCase`.
- **Data:** `InstitutionModel`, `GovernanceTelemetryModel`, `GovernanceRemoteDataSource` (`/gov/telemetry`, `/gov/toggle`, `/gov/institutions/{id}/status`), `GovernanceMockDataSource`, `GovernanceRepositoryImpl`.
- **Presentation:**
  - `GovernanceBloc` (`GovernanceEvent`, `GovernanceState`).
  - `HomeDashboardPage` (**Tab 0 — Main Landing Screen**) — Sovereign Status Hero Card (greeting, institution pill, combined active/compliance status pill, `Protect a Document` primary CTA), 3-column Quick Actions (`Text`, `File`, `Scan`) deep-linking directly into `ShieldInputPage`, 2×2 live BLoC KPI grid (`Shielded`, `Vaults`, `Utility`, `Leaks`) with tabular figures, and Recent Activity (up to 3 sanitized Zero-PII events) with pull-to-refresh.
  - `GovControlPage` (**Tab 4 — Settings**) — Global Protection Gateway `On / Off` kill-switch (with confirmation dialog), connected Algerian institutions (`BNA-DZ`, `CPA-DZ`, `AGB-DZ`, `PIL-DZ`) with daily quota bars and `Active` / `Suspended` toggles, runtime **Demo & Connectivity Settings** (`Hybrid` / `Live` / `Mock`, editable `BASE_URL`, `Save & Test`), and link to `VaultSessionPage`.

---

### C. IDE, Android Build & Test Suite

- **IDE Launch Configuration (`.vscode/launch.json`):** Pre-configured debug profiles targeting `lib/main.dart`:
  - `PRIVAGATE (Hybrid Mode)`
  - `PRIVAGATE (Mock Demo)`
  - `PRIVAGATE (Live Mode)`
- **Strict Static Analysis (`analysis_options.yaml`):** Enforces Dart strict type safety (`strict-casts`, `strict-inference`, `strict-raw-types`) alongside performance and correctness lint rules (`prefer_const_constructors`, `use_colored_box`, `use_decorated_box`, `cancel_subscriptions`, `close_sinks`, `unawaited_futures`, `avoid_dynamic_calls`, `use_build_context_synchronously`, `require_trailing_commas`, `directives_ordering`).
- **Android Gradle, NDK & Launch Splash (`android/settings.gradle.kts`, `android/app/build.gradle.kts`, `android/app/src/main/res/`):** Includes a `gradle.beforeProject` resolution rule aligning `org.jetbrains.kotlin:kotlin-gradle-plugin` across all Flutter plugin subprojects (including `:shared_preferences_android`) to the project's cached Kotlin `2.1.0` plugin, pins `ndkVersion = "27.0.12077973"`, and forces a white (`#FFFFFF`) Android 12+ native launch splash background (`values-v31` & `values-night-v31`) across both light and dark OS themes.
- **Automated Test Suite (`test/`):**
  - `test/protection_bloc_test.dart` — Hybrid fallback, strict `422 ScannedPdfFailure` propagation, Protect -> Rehydrate -> Purge lifecycle.
  - `test/evaluation_bloc_test.dart` — Hybrid fallback and Zero-PII log search returning `0` matches.
  - `test/governance_bloc_test.dart` — Telemetry load, master `On / Off` toggle, institution activation.
  - `test/curved_bottom_nav_bar_test.dart` — `CurvedBottomNavBar.privagate` rendering and tap callbacks (currently expects the prior 4-tab `Icons.shield_rounded` initial active item instead of the 5-tab `Home` item `Icons.home_rounded`).
  - `test/localizations_test.dart` — Validates JSON syntax, 100% key parity across `en.json`, `fr.json`, and `ar.json`, `isRtl` resolution, and dot-notation lookups.
  - `test/widget_test.dart` — End-to-end `LoginPage` -> `BNA-DZ` -> `Home Overview` -> `Shield` (`File` + `OpenCV Scan`) -> `Vault` -> `Policy` -> `Settings` 5-tab navigation, plus `PrivagateDrawer` open and live **English -> Français -> عربي (RTL)** UI translation & `TextDirection.rtl` verification at mobile viewport (`430x932`).

---

## 3. Running & Verification

```bash
# Install dependencies
flutter pub get

# Run in Hybrid mode (live-first 2000 ms timeout -> mock fallback)
flutter run --dart-define=BASE_URL=http://10.0.2.2:8000/api/v1 --dart-define=API_MODE=hybrid

# Run in Strict Live mode
flutter run --dart-define=BASE_URL=http://<LAN_IP>:8000/api/v1 --dart-define=API_MODE=live

# Run in Offline Mock Demo mode
flutter run --dart-define=API_MODE=mock

# Static analysis & automated tests
dart analyze lib test
flutter test
```

### Current Verification Status

- `dart analyze lib test`: **0 issues**
- `flutter test --no-pub`: **7/8 tests passed** (`evaluation_bloc_test.dart`, `governance_bloc_test.dart`, `protection_bloc_test.dart`, `localizations_test.dart`, and `widget_test.dart` passed; `curved_bottom_nav_bar_test.dart` needs updating for the new 5-tab `Home` initial icon at index 0)
