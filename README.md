# PRIVAGATE Mobile (`privagate_mobile`)

**PRIVAGATE — Protect Before You Share.**  
Sovereign Flutter mobile client built with Feature-First Clean Architecture (`Presentation → Domain ← Data`), BLoC state management (`flutter_bloc`), Dependency Injection (`get_it`), an air-gapped **Pure-Dart On-Device Offline Engine**, and a **Hybrid Live-First** networking layer.

PRIVAGATE detects, validates, and pseudonymizes sensitive personal, financial, and institutional data (names, addresses, Algerian phone numbers, emails, dates of birth, RIB/RIP, CCP, NIF, NIN, and payment cards) across pasted text, digital documents (`.txt`, `.csv`, `.pdf`, `.docx`, `.jpg`, `.png`), and OpenCV-aligned document scans before sharing with external AI tools or third-party platforms — aligned with **Algerian Law 18-07 (ANPDP)**, **Law 25-11 (2025)**, and **OWASP MASVS L2**.

---

## Table of Contents

1. [Tech Stack & Packages](#1-tech-stack--packages)
2. [Architecture & Repository Layout](#2-architecture--repository-layout)
3. [Operating Modes (`Hybrid | Live | Offline | Mock`)](#3-operating-modes-hybrid--live--offline--mock)
4. [6-Step Guided Shield Pipeline & WhatsApp-Style Editor](#4-6-step-guided-shield-pipeline--whatsapp-style-editor)
5. [On-Device Offline Engine & Multi-Format Export](#5-on-device-offline-engine--multi-format-export)
6. [Design System, Motion & BiDi Localization](#6-design-system-motion--bidi-localization)
7. [Security Controls (OWASP MASVS L2)](#7-security-controls-owasp-masvs-l2)
8. [Performance & Code Quality Standards](#8-performance--code-quality-standards)
9. [Screens & Feature Reference](#9-screens--feature-reference)
10. [Running, Building & Verification](#10-running-building--verification)

---

## 1. Tech Stack & Packages

| Category | Package / Tool | Purpose |
| :--- | :--- | :--- |
| Framework | Flutter (`>= 3.32.8`, Dart `^3.8.1`) | Android mobile runtime (`dz.privagate.privagate_mobile`) |
| State Management | `flutter_bloc ^9.1.0` | Predictable `Event → Bloc → State` flows (`AuthBloc`, `ProtectionBloc`, `ShieldFlowBloc`, `EvaluationBloc`, `GovernanceBloc`) |
| Value Equality | `equatable ^2.0.7` | Structural equality for entities, events, states, and failures |
| Functional Errors | `dartz ^0.10.1` | Typed `Either<Failure, T>` contracts between Domain and Data layers |
| Dependency Injection | `get_it ^8.0.3` | Centralized service locator (`lib/injection_container.dart`) |
| Networking | `dio ^5.8.0` | HTTP client with dynamic `BASE_URL`, `2000 ms` hybrid timeout, and Zero-PII interceptor |
| Document Picker | `file_picker ^9.0.0` | Local `.txt`, `.csv`, `.pdf`, `.docx`, `.jpg`, `.jpeg`, `.png` selection (`Max 10 MB`) |
| Local Preferences | `shared_preferences ^2.5.2` | Non-PII Sanctum session token, institution profile, language, and API mode persistence |
| Testing | `flutter_test`, `bloc_test ^10.0.0`, `mocktail ^1.0.4` | Unit, engine, export formatter, BLoC, localization, and widget tests |

---

## 2. Architecture & Repository Layout

```text
lib/
├── main.dart                                  # App entry, Zero-PII handlers, PrivacyAppSwitcherGuard, AnimatedSwitcher splash
├── injection_container.dart                   # get_it service locator registrations
└── core/
    ├── config/
    │   ├── api_constants.dart                   # ApiMode (hybrid|live|offline|mock), timeouts, /api/v1 endpoints
    │   └── runtime_config.dart                  # Live ChangeNotifier for baseUrl, apiMode, languageCode, /health status
    ├── engine/
    │   ├── on_device_protection_engine.dart     # Pure-Dart air-gapped PII detector, Mod-97/Luhn, Isolate.run, SHA-256
    │   └── local_export_formatter.dart          # Pure-Dart TXT / MD / JSON / PDF / DOCX export builder (Isolate.run)
    ├── error/
    │   ├── exceptions.dart                      # Typed data exceptions (422, 403, 503, 401, 413, Network, Server)
    │   └── failures.dart                        # Typed Equatable domain failures
    ├── l10n/
    │   ├── app_localizations.dart               # JSON dictionary loader (185 keys, dot-notation, EN fallback)
    │   └── locale_controller.dart               # Reactive LocaleScope + context.tr(...) + RTL detection
    ├── navigation/
    │   └── main_shell_page.dart                 # 5-tab lazy IndexedStack shell, nested Navigators, Drawer & bottom sheets
    ├── network/
    │   ├── auth_interceptor.dart                # Bearer token + X-Client-Channel (Zero-PII body logging omitted)
    │   ├── dio_client.dart                      # Dynamic baseUrl/timeouts & 1000 ms /health probe
    │   └── token_storage.dart                   # Non-PII Sanctum token & institution profile storage
    ├── security/
    │   ├── screen_protection_service.dart       # Android FLAG_SECURE channel + PrivacyAppSwitcherGuard blur overlay
    │   ├── temp_file_scrubber.dart              # Deletes temp file copies in cache/temp directories (try/finally)
    │   └── zero_pii_observer.dart               # ZeroPiiBlocObserver & global error sanitizer
    ├── theme/
    │   ├── app_motion.dart                      # Centralized timings/curves honoring MediaQuery.disableAnimationsOf
    │   └── app_theme.dart                       # PrivagateColors ThemeExtension, AppTypography, AppSpacing, BiDi helper
    ├── usecases/usecase.dart                    # Base UseCase<T, Params> & NoParams
    └── widgets/
        ├── curved_bottom_nav_bar.dart           # 5-tab floating white-circle curved notch navbar (RepaintBoundary)
        ├── privagate_app_bar.dart               # 72dp Obsidian AppBar with crossfading title & Live/Offline/Demo badge
        ├── privagate_body_kit.dart              # Shared cards, trust banners, KPI tiles, and primary CTAs
        ├── privagate_drawer.dart                # Minimalist drawer with BlocSelector Vault badge & EN/FR/AR switcher
        └── privagate_logo_badge.dart            # Unified split-shield logo badge with DPR cacheWidth/cacheHeight scaling
```

Feature modules under `lib/features/`:
- `auth/` — Splash, Login, Sanctum/Demo authentication (`BNA-DZ`, `CPA-DZ`, `AGB-DZ`), and Sign-Out vault purge.
- `protection/` — `ShieldFlowBloc` (6-step pipeline), `ProtectionBloc` (Vault lifecycle), `ProtectionLocalEngineDataSource`, `ProtectionMockDataSource`, `ProtectionRemoteDataSource`, and all Shield/Vault UI views.
- `evaluation/` — Policy & Audit dashboard, Zero-PII search, and `Cert #PG-9F4A` proof verification.
- `governance/` — Home Overview dashboard, Global Protection Gateway kill-switch, Algerian institution quotas, and runtime connectivity settings.

---

## 3. Operating Modes (`Hybrid | Live | Offline | Mock`)

Configured at build time via `--dart-define=API_MODE=...` or switched live inside **Settings → Demo & Connectivity Settings**:

| Mode | Processing Path | Network Required | Status Indicator |
| :--- | :--- | :--- | :--- |
| **`Hybrid`** *(default)* | Calls live backend (`2000 ms` timeout); on timeout/unreachable, falls back to **On-Device Offline Engine** for custom text/export & `.txt`/`.csv` files, and `MockDataSource` for telemetry/audit | Optional | `Live` (Emerald `#059669`) or `Offline` |
| **`Live`** | Strict live mode against `backend/rust` / `backend/python` (`15 s` timeout); surfaces network errors without fallback | Yes | `Live` (`#059669`) |
| **`Offline`** | **100% Air-Gapped On-Device Engine** (`OnDeviceProtectionEngine` + `LocalExportFormatter` via `Isolate.run`); skips `Dio` completely | **No** | `Offline` (`#F1F5F9` / `#0F172A` lock pill) |
| **`Mock`** | Deterministic synthetic demo payloads (`ProtectionMockDataSource`) for offline hackathon/judging demos | No | `Demo` (`#F1F5F9` / `#6B7280`) |

---

## 4. 6-Step Guided Shield Pipeline & WhatsApp-Style Editor

Managed by `ShieldFlowBloc` (`lib/features/protection/presentation/bloc/shield_flow_bloc.dart`) with a horizontal 6-step progress bar (`ShieldStepHeader`), RTL-aware directional slide transitions, and reversible step navigation:

1. **Step 1 — Source Input (`ShieldInputPage`):**
   - **Text:** Quick synthetic presets + WhatsApp-style unified composer card (`chars • RTL/LTR` footer + `Clear`).
   - **File:** Unified attachment composer supporting `.txt`, `.csv`, `.pdf`, `.docx`, `.jpg`, `.jpeg`, `.png` (`Max 10 MB`) with `AnimatedSize` attachment pill. In `Offline` mode, `.txt`/`.csv` process locally while binary `.pdf`/`.docx`/OCR show an informative monochrome notice.
   - **Scan:** OpenCV document alignment frame (`ShieldScanLaserFrame`) with `1500 ms` `RepaintBoundary`-isolated laser sweep.
2. **Step 2 — Protection Level:**
   - Choose `Personal`, `Financial` *(Recommended)*, or `Strict` with a live 1-line rule preview (`Will mask: ...`).
3. **Step 3 — Multi-Layer Engine (`ShieldEnginePipelineView`):**
   - 4-stage visual pipeline (`1. Extraction / OCR` → `2. Regex + NER Detection` → `3. Canonical Pseudonymization` → `4. Mandatory Re-scan Gate`) synchronized with the repository call and guarded against double-tap submissions.
4. **Step 4 — Review & Re-scan Gate (`ShieldReviewGateView`):**
   - Single-line `Raw` | `Protected` | `Entities` switcher (`FittedBox`), utility retention metric (`96%`), and over-masking warnings.
   - **Safe Output** renders as a WhatsApp-style verified message bubble (`4 masked • ✓✓ 0 Leaks`).
   - **Raw** view automatically engages native `FLAG_SECURE` + app-switcher blur and requires confirmation before copying raw PII.
   - Blocks proceeding to Step 5 if residual leaks > `0`.
5. **Step 5 — Edit, Personalize & Export Prep (`ShieldEditPrepView`):**
   - **Single-Box WhatsApp Inline Composer:** Powered by `ProtectedTextEditingController` (`TextEditingController.buildTextSpan`), highlighting `[PERSON_1]`, `[RIB_1]`, `[CUSTOM_1]` inline as you edit with 1:1 cursor offsets.
   - **1-Tap `Mask Selection`:** Highlight any custom phrase to mask it as `[CUSTOM_N]` and register it in the active RAM Vault.
   - **Mandatory Post-Edit Re-scan Guard:** Debounced (`300 ms`) `OnDeviceProtectionEngine.countResidualLeaks()` check triggers an `AppMotion.errorShake` (`±6px`) warning if new PII is pasted/typed and blocks Step 6 until masked.
   - **Collapsible Export & Personalization Card:** Edit filename, toggle Law 18-07/25-11 compliance stamp, toggle zero-PII entity summary table, select an AI Prompt Wrapper (`None | Financial Analysis | Legal Summary | Translation`), and choose format (`TXT | MD | PDF | DOCX | JSON`).
6. **Step 6 — Certificate & Safe Export (`ShieldCertificateView`):**
   - Staggered reveal animation (`320 ms`) displaying the **Digital Verification Certificate** (`Cert #PG-...` or `CERT-LOCAL-...`, final SHA-256 hash of prepared bytes, UTC timestamp, engine version, `0 Leaks`).
   - Displays a WhatsApp-style **Document Attachment Card** (`filename • size • ✓✓ Zero-PII Sealed`) with 1-tap `Copy Safe Text`, `Export / Share` (using `TempFileScrubber` `try/finally` disk cleanup), and shortcut to **Vault (`15m TTL`)**.

---

## 5. On-Device Offline Engine & Multi-Format Export

- **PII Detection (`lib/core/engine/on_device_protection_engine.dart`):**
  - **Tier 1:** 20-digit Algerian `RIB`/`RIP` (**Mod-97 checksum**), `CCP` + key, 16-digit `CARD` (**Luhn checksum**), and context-anchored `NIF` (15 digits) / `NIN` (18 digits).
  - **Tier 2:** `PHONE_DZ` (`+213`, `00213`, `05/06/07`, landlines `02x/03x/04x`), `EMAIL`, and context-gated `DOB` (preserving transaction dates in `Financial` mode).
  - **Tier 3:** Bilingual AR/FR `PERSON` detection (with honorific normalization so `السيد كريم بن علي` and `كريم بن علي` map canonically to `[PERSON_1]`), 58-wilaya `ADDRESS` gazetteer, and `ORG` suffixes in `Strict` mode.
  - **SHA-256 (`OnDeviceSha256`):** Pure-Dart FIPS 180-4 implementation.
- **Volatile RAM Vault (`ProtectionLocalEngineDataSource`):**
  - In-memory-only `Map` with automatic `15-minute` TTL timers, supporting offline Rehydrate & Purge; automatically wiped on **Sign Out** and **`AppLifecycleState.detached`**.
- **Offline Export Formatter (`lib/core/engine/local_export_formatter.dart`):**
  - Pure-Dart `Isolate.run` generation of `.txt`, `.md`, `.json`, valid single-page `.pdf` (`%PDF-1.4`), and valid OpenXML `.docx` (`STORE` ZIP archive) files.

---

## 6. Design System, Motion & BiDi Localization

- **Unified Minimalist Tokens (`PrivagateColors` in `lib/core/theme/app_theme.dart`):**
  - **Canvas:** `#F8F9FA` · **Cards:** `#FFFFFF` · **Hairline Borders:** `#E5E7EB` (`1px`)
  - **Primary Brand & Ink:** `#0F172A` · **Muted Ink:** `#6B7280`
  - **Monochrome Token Pills:** `#F1F5F9` fill + `#0F172A` monospace text
  - **Semantic Status:** Emerald `#059669` (`#ECFDF5`) strictly for `Verified` / `Live`; Crimson `#DC2626` (`#FEF2F2`) strictly for `Purge` / `Blocked` alerts.
- **Motion System (`lib/core/theme/app_motion.dart`):**
  - Centralized curves and timings (`180–320 ms`, `Curves.easeOutCubic`) that automatically return `Duration.zero` when `MediaQuery.disableAnimationsOf(context)` is enabled.
- **BiDi & Trilingual Support (`EN / FR / AR`):**
  - **185 localization keys** with 100% parity across `assets/lang/en.json`, `assets/lang/fr.json`, and `assets/lang/ar.json`.
  - `ProtectedTokenTextBuilder` and `TextDirectionHelper` wrap LTR placeholders, RIBs, and numbers in Unicode LRI/PDI isolates (`\u2066...\u2069`) inside read-only mixed AR/FR sentences so brackets and punctuation never flip.
  - `CurvedBottomNavBar` features the floating white circular emblem over a smooth sliding concave notch (with zero dark cradle ring), full RTL mirroring, and `HapticFeedback.selectionClick()`.

---

## 7. Security Controls (OWASP MASVS L2)

- **Native Screenshot Blocking & App-Switcher Blur (`ScreenProtectionService` + `MainActivity.kt`):**
  - Calls Android `WindowManager.LayoutParams.FLAG_SECURE` via `MethodChannel('dz.privagate/security')` and engages `PrivacyAppSwitcherGuard` (`BackdropFilter` Obsidian curtain on `inactive`/`paused`) whenever **Login**, **Step 4 `Raw` view**, or **Vault `Rehydrate`** is active.
- **Zero-Disk-Leakage Temp File Scrubbing (`TempFileScrubber`):**
  - Automatically deletes temporary `file_picker` copies and temporary export files in `try/finally` blocks immediately after processing or sharing.
- **Zero-PII Diagnostics (`ZeroPiiBlocObserver` + `installZeroPiiErrorHandlers()`):**
  - Redacts numeric banking patterns (`8–20` digits) in unhandled error logs, overrides `toString()` on protection events/states/results to omit user text, and keeps `Dio` body logging permanently off.
- **Clipboard Safety:**
  - Copying `Raw` PII in Step 4 triggers an explicit confirmation warning dialog.

---

## 8. Performance & Code Quality Standards

- **Background Isolate Offloading:** `OnDeviceProtectionEngine.protect`, `LocalExportFormatter.format`, and `ProtectionMockDataSource` (`>= 4000` chars) execute off the UI thread via `Isolate.run` / `compute`.
- **Scoped 1 Hz Vault Timer:** `VaultSessionPage` drives TTL countdowns with a `ValueNotifier<DateTime>` + `ValueListenableBuilder` gated by `TickerMode.of(context)` and active-session state, preventing background page rebuilds.
- **Render & Memory Efficiency:** `PrivagateLogoBadge` downscales bitmaps using `cacheWidth` / `cacheHeight`; `CurvedBottomNavBar` and `ShieldScanLaserFrame` isolate repaints with `RepaintBoundary`; `PrivagateDrawer` uses `BlocSelector`; `HomeDashboardPage` and `EvaluationLabPage` filter rebuilds via `buildWhen`; `MainShellPage` mounts tabs lazily on first visit (`_visitedTabs`).
- **Strict Static Analysis (`analysis_options.yaml`):** Enforces `strict-casts: true`, `strict-inference: true`, `strict-raw-types: true`, `const` constructor/declaration rules, `use_decorated_box`, `use_colored_box`, `unawaited_futures`, `cancel_subscriptions`, `close_sinks`, `avoid_dynamic_calls`, and `directives_ordering`.

---

## 9. Screens & Feature Reference

- **Splash & Auth (`SplashPage`, `LoginPage`):** White minimal splash with black `PRIVAGATE` wordmark, `PrivagateLogoBadge`, thin progress indicator, and background `/health` probe → `FLAG_SECURE`-protected login with quick demo chips (`BNA-DZ`, `CPA-DZ`, `AGB-DZ`).
- **Tab 0 — Home (`HomeDashboardPage`):** Sovereign status hero card, 3 quick-action tiles (`Text`, `File`, `Scan`) deep-linking into Shield Step 1, 2×2 tabular KPI grid (`Shielded`, `Vaults`, `Utility`, `Leaks`), and sanitized Recent Activity feed.
- **Tab 1 — Shield (`ShieldInputPage` + Steps 1–6):** Guided 6-step pipeline with WhatsApp-style inline editing, post-edit leak guard, multi-format export, and SHA-256 digital certificate.
- **Tab 2 — Vault (`VaultSessionPage`):** Active in-memory `15m` TTL sessions with live countdowns, `FLAG_SECURE`-protected Rehydrate preview, per-session Purge, and Purge All.
- **Tab 3 — Policy (`EvaluationLabPage`, `AuditLogProofPage`):** Compliance metrics (`12 Entities Masked`, `96% Utility Score`, `0 Leaks`), `Cert #PG-9F4A`, and interactive Zero-PII audit log search.
- **Tab 4 — Settings (`GovControlPage`):** Master protection kill-switch, connected Algerian institutions with daily quotas, and 4-way connectivity switcher (`Hybrid | Live | Offline | Mock`) + dynamic `BASE_URL` tester.

---

## 10. Running, Building & Verification

### Run Modes
```bash
# Hybrid mode (live-first 2000 ms timeout -> on-device offline engine fallback)
flutter run --dart-define=BASE_URL=http://10.0.2.2:8000/api/v1 --dart-define=API_MODE=hybrid

# Air-gapped On-Device Offline mode (zero network calls)
flutter run --dart-define=API_MODE=offline

# Strict Live mode (no fallback)
flutter run --dart-define=BASE_URL=http://<LAN_IP>:8000/api/v1 --dart-define=API_MODE=live

# Synthetic Mock Demo mode
flutter run --dart-define=API_MODE=mock
```

### Production Release Build (Hardened)
```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols
```

### Static Analysis & Automated Test Suite
```bash
dart analyze lib test
flutter test --no-pub
```

**Test Files (`test/`):**
- `test/core/engine/on_device_protection_engine_test.dart` — SHA-256 test vector, Mod-97 RIB & Luhn Card checksums, canonical consistency, Personal/Financial/Strict differentiation, and local RAM Vault Rehydrate/Purge.
- `test/core/engine/local_export_formatter_test.dart` — Pure-Dart `.txt`, `.md`, `.json`, `.pdf` (`%PDF-1.4`), and `.docx` (`PK` ZIP) generation.
- `test/shield_flow_bloc_test.dart` — Full 6-step `Offline` & `Hybrid` pipeline, Step 5 post-edit re-scan guard, `Mask Selection`, and BiDi isolation.
- `test/protection_bloc_test.dart` — Hybrid fallback, strict `422 ScannedPdfFailure`, and Protect → Rehydrate → Purge lifecycle.
- `test/evaluation_bloc_test.dart` & `test/governance_bloc_test.dart` — Policy/audit search and gateway/institution controls.
- `test/localizations_test.dart` — 100% key parity across `en.json`, `fr.json`, and `ar.json` (185 keys) + RTL validation.
- `test/curved_bottom_nav_bar_test.dart` & `test/widget_test.dart` — Bottom navbar callbacks and end-to-end 5-tab + trilingual (`EN → FR → AR`) UI flows.

**Android Build Notes:** `android/app/build.gradle.kts` pins `applicationId = "dz.privagate.privagate_mobile"`, `ndkVersion = "27.0.12077973"`, aligns Kotlin Gradle plugins (`2.1.0`) across Flutter subprojects in `android/settings.gradle.kts`, and enforces a white (`#FFFFFF`) Android 12+ launch splash background (`values-v31` / `values-night-v31`). Pre-configured IDE run profiles are in `.vscode/launch.json`.
