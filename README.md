# PRIVAGATE Mobile (`privagate_mobile`)

**PRIVAGATE — Protect Before You Share.**  
Sovereign Flutter mobile application built with Feature-First Clean Architecture (`Presentation -> Domain <- Data`), BLoC state management (`flutter_bloc`), Dependency Injection (`get_it`), and a Hybrid Live-First + Mock Fallback data layer.

PRIVAGATE detects, validates, and pseudonymizes sensitive personal, financial, and institutional data (names, addresses, Algerian phone numbers, emails, dates of birth, RIB/RIP, CCP, NIF, NIN, and payment cards) across pasted text, digital documents (`PDF`, `DOCX`, `JPG`, `PNG`), and camera scans before sharing with external AI platforms or third-party services, aligned with **Algerian Law 18-07** and **Law 25-11** (Official Gazette No. 48, 24 July 2025).

---

## 1. Tech Stack & Included Packages (`pubspec.yaml`)

| Category | Package / Tool | Purpose |
| :--- | :--- | :--- |
| Framework | Flutter (`>= 3.32.8`, Dart `^3.8.1`) | Cross-platform mobile runtime (Android, iOS, Web, Desktop) |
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
  - `lib/core/network/dio_client.dart` — Applies `RuntimeConfig.baseUrl` and timeouts dynamically on each request and exposes `probeHealth()` (`GET /api/v1/health`).
- **Design System, Typography & RTL Support:**
  - `lib/core/theme/app_theme.dart` — Material 3 light theme using the **Midnight Obsidian & Cyber Teal** palette (`#09131F` Obsidian Ink, `#132236` Deep Slate Night, `#0D9488` / `#F0FDFA` Cyber Teal, `#059669` Signal Emerald, `#E11D48` Muted Rose-Red, `#D97706` Warm Amber, `#F4F7FA` Cool Pearl, `#DDE5EF` Mist Slate), centralized `AppTypography` tokens (with `FontFeature.tabularFigures()` for jitter-free KPIs and TTL countdowns, plus monospace technical tokens), and `TextDirectionHelper` for automatic Arabic RTL / French-English LTR text alignment.
- **Shared Navigation & Widgets:**
  - `lib/core/widgets/privagate_body_kit.dart` — Reusable UI/UX rule-enforcing body primitives (`PrivagateSectionHeader`, `PrivagateSurfaceCard`, `PrivagateTrustBanner`, `PrivagatePrimaryCta`, `PrivagateKpiTile`) backed by `AppSpacing` spatial rhythm tokens so Shield, Vault, Policy & Audit, and Settings share identical 60/30/10 visual hierarchy, `16px` card radii, subtle elevation, haptic micro-feedback, and RTL/overflow safety.
  - `lib/core/widgets/curved_bottom_nav_bar.dart` — Reusable `CurvedBottomNavBar`, `CurvedNavItem`, and `CurvedBottomNavBar.privagate(...)` factory featuring a `CustomPainter` sliding semicircular concave cradle (`Curves.easeOutCubic`, `380 ms`), Sovereign Navy rim contrast, floating white circular emblem with clipped rise-from-bottom spring icon animation (`Curves.easeOutBack`), SafeArea handling, and haptic feedback.
  - `lib/core/widgets/privagate_drawer.dart` — Modern rounded Sovereign BankTech navigation drawer in a unified Sovereign Navy & Slate palette housing the user/institution profile header (`IP DZ`, monochrome `Law 18-07 & 25-11` pill), primary 4-tab workspace navigation synced with `CurvedBottomNavBar` (with live active Vault count badge), compliance shortcuts (`Verify Zero-PII Audit Logs`, `How PRIVAGATE Works`), segmented `English | Français | عربي` language switcher, and pinned `Sign Out` footer.
  - `lib/core/navigation/main_shell_page.dart` — 4-tab application shell hosting persistent per-tab nested `Navigator` stacks, a streamlined AppBar (drawer menu trigger, `PRIVAGATE` shield title, and compact `SourceStatusBadge`), re-tap-to-root, and `PopScope` back/drawer handling.
- **Multi-Language JSON Localization (`assets/lang/`, `lib/core/l10n/`):**
  - `assets/lang/en.json`, `assets/lang/fr.json`, and `assets/lang/ar.json` — Complete 100%-key-parity translation dictionaries covering all screens, navigation items, drawer labels, protection levels, vault sessions, policy/audit views, settings, and help copy.
  - `lib/core/l10n/app_localizations.dart` — Lightweight JSON loader (`AppLocalizations.load`) with dot-notation lookup (`t('shield.protectDocument')`), automatic English fallback, and `isRtl` flag for Arabic (`AR`).
  - `lib/core/l10n/locale_controller.dart` — Reactive `LocaleController` + `LocaleScope` (`context.tr(...)` extension) wired into `get_it` and `main.dart` (with reactive root `Directionality`) so switching between **English**, **Français**, and **عربي** in `PrivagateDrawer` translates the entire UI live and mirrors the layout to RTL for Arabic (including RTL-aware `CurvedBottomNavBar` notch coordinates and directional `PrivagateDrawer` corners) with zero restart.
- **Base UseCase Contract:**
  - `lib/core/usecases/usecase.dart` — `UseCase<T, Params>` and `NoParams`.

---

### B. Feature Modules (`lib/features/`)

#### 1. Authentication (`lib/features/auth/`)
Sits outside the bottom navigation bar (`SplashPage -> LoginPage`).
- **Domain:** `AuthUser`, `AuthRepository`, `LoginUseCase`, `LoginDemoUseCase`, `GetCurrentUserUseCase`, `LogoutUseCase`.
- **Data:** `AuthUserModel`, `AuthRemoteDataSource` (`/auth/login`, `/auth/me`), `AuthMockDataSource` (synthetic `BNA-DZ`, `CPA-DZ`, `AGB-DZ` profiles), `AuthRepositoryImpl` (Hybrid live-first + mock fallback).
- **Presentation:** `AuthBloc` (`AuthEvent`, `AuthState`), `SplashPage` (`1.2s` startup with silent `/health` probe), `LoginPage` (Sanctum email/password form + 1-tap Sandbox Bank Demo chips).

#### 2. Protection & Ephemeral Vault (`lib/features/protection/`)
Powers **Tab 1 (`Shield`)** and **Tab 2 (`Vault`)**.
- **Domain:** `ProtectionResult`, `ProtectionMode` (`personal`, `financial`, `strict`), `DataSourceType` (`live`, `mockFallback`), `DetectedSpan`, `SyntheticPreset` (4 FR/AR synthetic banking presets), `VaultSession`, `ProtectionRepository`, `ProtectTextUseCase`, `ProtectFileUseCase`, `RehydrateVaultUseCase`, `PurgeVaultUseCase`.
- **Data:** `ProtectionResultModel`, `DetectedSpanModel`, `ProtectionRemoteDataSource` (`/protect/text`, `/protect/file`, `/vault/rehydrate`, `DELETE /vault/{token}`), `ProtectionMockDataSource` (canonical SRS payload + dynamic offline FR/AR pseudonymizer + in-memory demo vault), `ProtectionRepositoryImpl` (Hybrid live-first + mock fallback; never masks `422`/`403`/`503`/`401` errors).
- **Presentation:**
  - `ProtectionBloc` (`ProtectionEvent`, `ProtectionState`) with 15-minute ephemeral vault session tracking and purge actions.
  - `ShieldInputPage` — Top `Text | File | Scan` switcher, `PDF, DOCX, JPG, PNG` dropzone (`Max 10 MB • Local Processing`), selected file preview card, **OpenCV Document Alignment** camera scan viewfinder (`Align Document • كشف المستند`, live `NOM`/`CCP`/`RIB` overlays, flash/grid/shutter controls), 3-way Protection Level selector (`Personal`, `Financial`, `Strict`), and `Protect Document` CTA.
  - `ShieldResultPage` — Masked output with inline highlighted placeholders, `Live Engine` / `Simulated Demo Data` status pill, latency & entity metrics, Balanced vs. Strict comparison toggle, preserved context chips, one-tap copy, local Rehydrate, Purge Vault, and navigation to `DiffInspectorPage`.
  - `DiffInspectorPage` — Segmented `Before (Raw)` / `After (Masked)` / `Entities` inspector with `AnimatedSwitcher`, span offsets, `Mod-97 Verified` / `Luhn Verified` badges, and over-masking warnings.
  - `VaultSessionPage` — **Ephemeral Vault (`الخزنة المؤقتة`)** displaying active in-memory sessions (`Extrait_CCP_Benali.pdf`, `Virement_Dupont.txt`, `Cert_RIB_Algerie.png`, plus newly shielded documents) with live `15m` TTL countdown, per-session `Rehydrate` / `Purge`, and `Purge All Sessions`.
  - **Shared Feature Widgets:** `EntityBadgeChip`, `HighlightedProtectedText`, `ModeSegmentedToggle`, `SourceStatusBadge`.

#### 3. Policy, Evaluation & Zero-Leakage Audit (`lib/features/evaluation/`)
Powers **Tab 3 (`Policy`)**.
- **Domain:** `EvaluationReport`, `EntityMetric`, `UtilityLossMetrics`, `AuditLogEntry`, `AuditLogsResult`, `EvaluationRepository`, `RunEvaluationUseCase`, `GetAuditLogsUseCase`.
- **Data:** `EvaluationReportModel`, `AuditLogEntryModel`, `EvaluationRemoteDataSource` (`/evaluation/run`, `/audit/logs`), `EvaluationMockDataSource` (canonical detection & audit datasets), `EvaluationRepositoryImpl`.
- **Presentation:**
  - `EvaluationBloc` (`EvaluationEvent`, `EvaluationState`) including live metadata-only Zero-PII search.
  - `EvaluationLabPage` (**Policy & Audit**) — `Compliant • Law 18-07 & 25-11` banner, `12 Entities Masked` & `96% Utility Score` KPIs, `Entity Breakdown` (`Names (NER)`, `RIB / CCP (Regex)`, `Phone Numbers`, `National ID (NIN)`, `Addresses`), `Leakage Check: 0 Leaks Detected (100% Secure)`, and **Digitally Certified** (`Cert #PG-9F4A • SHA-256 Verified`).
  - `AuditLogProofPage` — Structured with `PrivagateBodyKit` (`PrivagateTrustBanner`, 2-column `PrivagateKpiTile` summary, `PrivagateSectionHeader`, `PrivagateSurfaceCard` event feed with pull-to-refresh) plus interactive "Verify Zero PII in Logs" live search and one-tap synthetic probe chips returning `0 Matches Found in Logs or Database — Zero Leakage Confirmed`.

#### 4. Governance, Telemetry & Settings (`lib/features/governance/`)
Powers **Tab 4 (`Settings`)** and includes the reusable command overview dashboard.
- **Domain:** `Institution`, `TelemetrySummary`, `GovernanceTelemetry`, `GovernanceRepository`, `GetTelemetryUseCase`, `ToggleGatewayUseCase`, `UpdateInstitutionStatusUseCase`.
- **Data:** `InstitutionModel`, `GovernanceTelemetryModel`, `GovernanceRemoteDataSource` (`/gov/telemetry`, `/gov/toggle`, `/gov/institutions/{id}/status`), `GovernanceMockDataSource`, `GovernanceRepositoryImpl`.
- **Presentation:**
  - `GovernanceBloc` (`GovernanceEvent`, `GovernanceState`).
  - `GovControlPage` — Global Protection Gateway `On / Off` kill-switch (with confirmation dialog), connected Algerian institutions (`BNA-DZ`, `CPA-DZ`, `AGB-DZ`, `PIL-DZ`) with daily quota bars and `Active` / `Suspended` toggles, runtime **Demo & Connectivity Settings** (`Hybrid` / `Live` / `Mock`, editable `BASE_URL`, `Save & Test Connection (/health)`), and link to `VaultSessionPage`.
  - `HomeDashboardPage` — Institution compliance header, 2x2 KPI grid, quick actions, and recent metadata-only activity view.

---

### C. IDE, Android Build & Test Suite

- **IDE Launch Configuration (`.vscode/launch.json`):** Pre-configured debug profiles targeting `lib/main.dart`:
  - `PRIVAGATE (Hybrid Mode)`
  - `PRIVAGATE (Mock Demo)`
  - `PRIVAGATE (Live Mode)`
- **Android Gradle, NDK & Launch Splash (`android/settings.gradle.kts`, `android/app/build.gradle.kts`, `android/app/src/main/res/`):** Includes a `gradle.beforeProject` resolution rule aligning `org.jetbrains.kotlin:kotlin-gradle-plugin` across all Flutter plugin subprojects (including `:shared_preferences_android`) to the project's cached Kotlin `2.1.0` plugin, pins `ndkVersion = "27.0.12077973"`, and forces a white (`#FFFFFF`) Android 12+ native launch splash background (`values-v31` & `values-night-v31`) across both light and dark OS themes.
- **Automated Test Suite (`test/`):**
  - `test/protection_bloc_test.dart` — Hybrid fallback, strict `422 ScannedPdfFailure` propagation, Protect -> Rehydrate -> Purge lifecycle.
  - `test/evaluation_bloc_test.dart` — Hybrid fallback and Zero-PII log search returning `0` matches.
  - `test/governance_bloc_test.dart` — Telemetry load, master `On / Off` toggle, institution activation.
  - `test/curved_bottom_nav_bar_test.dart` — `CurvedBottomNavBar.privagate` rendering, active notch animation, and tap callbacks.
  - `test/localizations_test.dart` — Validates JSON syntax, 100% key parity across `en.json`, `fr.json`, and `ar.json`, `isRtl` resolution, and dot-notation lookups.
  - `test/widget_test.dart` — End-to-end `LoginPage` -> `BNA-DZ` -> `Shield` (`File` + `OpenCV Scan`) -> `Vault` -> `Policy` -> `Settings` navigation, plus `PrivagateDrawer` open and live **English -> Français -> عربي (RTL)** UI translation & `TextDirection.rtl` verification across Drawer, `CurvedBottomNavBar`, Shield, and Policy & Audit at mobile viewport (`430x932`).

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
- `flutter test`: **8/8 tests passed**
- `cd android && ./gradlew :app:tasks --offline`: **BUILD SUCCESSFUL**
