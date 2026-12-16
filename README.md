# PRIVAGATE Mobile (`privagate_mobile`)

**PRIVAGATE — Protect Before You Share.**  
Sovereign Flutter mobile client built with Feature-First Clean Architecture (`Presentation → Domain ← Data`), BLoC state management (`flutter_bloc`), Dependency Injection (`get_it`), an air-gapped **Pure-Dart On-Device Offline Engine & OCR Image Preprocessor**, **Light/Dark Design Tokens**, and a **Hybrid Live-First** networking layer.

PRIVAGATE detects, validates, and pseudonymizes sensitive personal, financial, and institutional data (names, addresses, Algerian phone numbers, emails, dates of birth, RIB/RIP, CCP, bank account numbers, NIF, NIN, and payment cards) across pasted text, digital documents (`.txt`, `.csv`, `.pdf`, `.docx`, `.jpg`, `.png`), and OpenCV-aligned document scans before sharing with external AI tools or third-party platforms — aligned with **Algerian Law 18-07 (ANPDP)**, **Law 25-11 (2025)**, **OWASP MASVS L2**, and `apps/web` (`DocumentStudio` / `ScannerModule`).

---

## Table of Contents

1. [Tech Stack & Packages](#1-tech-stack--packages)
2. [Architecture & Repository Layout](#2-architecture--repository-layout)
3. [Operating Modes (`Hybrid | Live | Offline | Mock`)](#3-operating-modes-hybrid--live--offline--mock)
4. [6-Step Guided Shield Pipeline & Web Scanner Parity](#4-6-step-guided-shield-pipeline--web-scanner-parity)
5. [On-Device Offline Engine, Image Preprocessor & Multi-Format Export](#5-on-device-offline-engine-image-preprocessor--multi-format-export)
6. [Light/Dark Design System, Motion & BiDi Localization](#6-lightdark-design-system-motion--bidi-localization)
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
| Local Preferences | `shared_preferences ^2.5.2` | Non-PII Sanctum session token, institution profile, language, theme mode, and API mode persistence |
| Testing | `flutter_test`, `bloc_test ^10.0.0`, `mocktail ^1.0.4` | Unit, engine, export formatter, BLoC, localization, and widget tests |

---

## 2. Architecture & Repository Layout

```text
lib/
├── main.dart                                  # App entry, Zero-PII handlers, Light/Dark ThemeMode, PrivacyAppSwitcherGuard
├── injection_container.dart                   # get_it service locator registrations
└── core/
    ├── config/
    │   ├── api_constants.dart                   # ApiMode (hybrid|live|offline|mock), timeouts, /api/v1 endpoints
    │   └── runtime_config.dart                  # Live ChangeNotifier for baseUrl, apiMode, languageCode, themeMode, /health
    ├── engine/
    │   ├── on_device_protection_engine.dart     # Pure-Dart air-gapped PII detector, Mod-97/Luhn, Isolate.run, SHA-256
    │   ├── on_device_image_processor.dart       # Pure-Dart / dart:ui PNG normalization, luminance & threshold pipeline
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
    │   └── app_theme.dart                       # Light & Dark ThemeData, PrivagateColors, AppTypography, BiDi helper
    ├── usecases/usecase.dart                    # Base UseCase<T, Params> & NoParams
    └── widgets/
        ├── curved_bottom_nav_bar.dart           # 5-tab theme-aware floating white-circle curved notch navbar (RepaintBoundary)
        ├── privagate_app_bar.dart               # 72dp Navy AppBar with crossfading title & Live/Offline/Demo badge
        ├── privagate_body_kit.dart              # Shared cards, trust banners, KPI tiles, and primary CTAs
        ├── privagate_drawer.dart                # Minimalist drawer with Vault badge, EN/FR/AR switcher & Light/Dark toggle
        └── privagate_logo_badge.dart            # Unified split-shield logo badge with DPR cacheWidth/cacheHeight scaling
```

Feature modules under `lib/features/`:
- `auth/` — Splash, Login, Sanctum/Demo authentication (`BNA-DZ`, `CPA-DZ`, `AGB-DZ`), and Sign-Out vault purge.
- `protection/` — `ShieldFlowBloc` (6-step pipeline + image prep + C4 metrics + destination test + certificate re-verify), `ProtectionBloc` (Vault lifecycle), `ProtectionLocalEngineDataSource`, `ProtectionMockDataSource`, `ProtectionRemoteDataSource`, 6 bilingual/web-aligned `SyntheticPreset`s, and all Shield/Vault UI views.
- `evaluation/` — Policy & Audit dashboard, Zero-PII search, and `Cert #PG-9F4A` proof verification.
- `governance/` — Home Overview dashboard, Global Protection Gateway kill-switch, Algerian institution quotas, and runtime connectivity settings.

---

## 3. Operating Modes (`Hybrid | Live | Offline | Mock`)

Configured at build time via `--dart-define=API_MODE=...` or switched live inside **Settings → Demo & Connectivity Settings**:

| Mode | Processing Path | Network Required | Status Indicator |
| :--- | :--- | :--- | :--- |
| **`Hybrid`** *(default)* | Calls live backend (`2000 ms` timeout); on timeout/unreachable, falls back to **On-Device Offline Engine** for custom text/export & `.txt`/`.csv` files, and `MockDataSource` for telemetry/audit | Optional | `Live` (`#218557`) or `Offline` |
| **`Live`** | Strict live mode against `backend/rust` / `backend/python` (`15 s` timeout); surfaces network errors without fallback | Yes | `Live` (`#218557`) |
| **`Offline`** | **100% Air-Gapped On-Device Engine** (`OnDeviceProtectionEngine` + `OnDeviceImageProcessor` + `LocalExportFormatter`); skips `Dio` completely | **No** | `Offline` (Teal/Neutral lock pill) |
| **`Mock`** | Deterministic synthetic demo payloads (`ProtectionMockDataSource`) for offline hackathon/judging demos | No | `Demo` (Neutral muted pill) |

---

## 4. 6-Step Guided Shield Pipeline & Web Scanner Parity

Managed by `ShieldFlowBloc` (`lib/features/protection/presentation/bloc/shield_flow_bloc.dart`) with a horizontal 6-step progress bar (`ShieldStepHeader`), RTL-aware directional slide transitions, and full parity with `apps/web` (`DocumentStudio` & `ScannerModule`):

1. **Step 1 — Source Input (`ShieldInputPage`):**
   - **Text:** **6 one-click synthetic presets** (`Plainte AR`, `Relevé FR`, `Litige Mixte FR/AR`, `Over-Mask Stress Test`, `DZ Banking (Web)`, `Financial FR (Web)`) + WhatsApp-style unified composer card (`chars • RTL/LTR` footer + `Clear`).
   - **File:** Unified attachment composer supporting `.txt`, `.csv`, `.pdf`, `.docx`, `.jpg`, `.jpeg`, `.png` (`Max 10 MB`) with `AnimatedSize` attachment pill and interactive **Image Prep Adjustments** (Rotation `0°/90°/180°/270°`, Contrast `70..180`, Brightness `-30..30`, Grayscale toggle) for OCR-ready image inputs.
   - **Scan:** OpenCV document alignment frame (`ShieldScanLaserFrame`) with `1500 ms` `RepaintBoundary`-isolated Accent Teal laser sweep.
2. **Step 2 — Protection Level:**
   - Choose `Personal`, `Financial` *(Recommended)*, or `Strict` with a live 1-line rule preview (`Will mask: ...`).
3. **Step 3 — Multi-Layer Engine (`ShieldEnginePipelineView`):**
   - **5-stage web-aligned pipeline** with live `0..100%` progress and span counters (`selectedSensitiveCount` / `replacedSensitiveCount`):
     1. `PNG normalization` (scaling & rotation)
     2. `Pixel luminance analysis` (brightness/contrast pass)
     3. `Inverted threshold mapping` (`#000000` / `#FFFFFF` binary prep)
     4. `Select sensitive data` (highlighting detected spans)
     5. `Replace values slowly` (canonical `[TYPE_001]` substitution)
4. **Step 4 — Review, Image Comparison, C4 Metrics & Re-scan Gate (`ShieldReviewGateView`):**
   - Single-line `Raw` | `Protected` | `Entities` switcher (`FittedBox`), **Image Prep Comparison Card** (`initialPng` vs `luminancePng` vs `thresholdPng` when image/canvas prep ran), and **`ProtectionC4Metrics` Card** (`Precision`, `Recall`, `False Positives`, `False Negatives`, `Utility Retention`, `Processing Time ms`, `Leakage Passed`).
   - **Destination Enforcement Simulator (`_DestinationEnforcementCard`):** Interactive destination selector (`ChatGPT Test`, etc.) with **Test Original** (`blocked`) vs **Test Protected** (`allowed`) policy checks.
   - **Safe Output** renders as a WhatsApp-style verified message bubble (`N masked • ✓✓ 0 Leaks`).
   - **Raw** view automatically engages native `FLAG_SECURE` + app-switcher blur and requires confirmation before copying raw PII.
   - Blocks proceeding to Step 5 if residual leaks > `0`.
5. **Step 5 — Edit, Personalize & Export Prep (`ShieldEditPrepView`):**
   - **Single-Box WhatsApp Inline Composer:** Powered by `ProtectedTextEditingController` (`TextEditingController.buildTextSpan`), highlighting `[PERSON_1]`, `[RIB_1]`, `[CUSTOM_1]` inline as you edit with 1:1 cursor offsets.
   - **1-Tap `Mask Selection`:** Highlight any custom phrase to mask it as `[CUSTOM_N]` and register it in the active RAM Vault.
   - **Mandatory Post-Edit Re-scan Guard:** Debounced (`300 ms`) `OnDeviceProtectionEngine.countResidualLeaks()` check triggers an `AppMotion.errorShake` (`±6px`) warning if new PII is pasted/typed and blocks Step 6 until masked.
   - **Collapsible Export & Personalization Card:** Edit filename, toggle Law 18-07/25-11 compliance stamp, toggle zero-PII entity summary table, select an AI Prompt Wrapper (`None | Financial Analysis | Legal Summary | Translation`), and choose format (`TXT | MD | PDF | DOCX | JSON`).
6. **Step 6 — Certificate, Re-Verification & Safe Export (`ShieldCertificateView`):**
   - Staggered reveal animation (`320 ms`) displaying the **Digital Verification Certificate** (`Cert #PG-...` or `CERT-LOCAL-...`, final SHA-256 hash of prepared bytes, UTC timestamp, engine version, `0 Leaks`), plus a **Re-verify Certificate** button (`ShieldCertificateReverifyRequested`) that recomputes the SHA-256 digest and verifies integrity (`passed` / `failed`).
   - Displays a WhatsApp-style **Document Attachment Card** (`filename • size • ✓✓ Zero-PII Sealed`) with 1-tap `Copy Safe Text`, `Export / Share` (using `TempFileScrubber` `try/finally` disk cleanup), and shortcut to **Vault (`15m TTL`)**.

---

## 5. On-Device Offline Engine, Image Preprocessor & Multi-Format Export

- **PII Detection (`lib/core/engine/on_device_protection_engine.dart`):**
  - **Tier 1:** 20-digit Algerian `RIB`/`RIP` (**Mod-97 checksum**), `CCP` / `Numéro CCP` + key, 16-digit `CARD` (**Luhn checksum**), anchored `Compte` / `Account` numbers, and context-anchored `NIF` (15 digits) / `NIN` (18 digits).
  - **Tier 2:** `PHONE_DZ` (`+213`, `00213`, `05/06/07`, landlines `02x–07x`), `EMAIL` / `Courriel`, and context-gated `DOB` (preserving transaction dates in `Financial` mode).
  - **Tier 3:** Bilingual AR/FR `PERSON` detection (supporting French/English/Arabic honorific & field prefixes like `Monsieur`, `Madame`, `Nom complet`, `Titulaire`, `Client`, `الاسم`, `السيد` with canonical normalization), 58-wilaya `ADDRESS` gazetteer, and `ORG` suffixes in `Strict` mode.
  - **SHA-256 (`OnDeviceSha256`) & C4 Metrics:** Pure-Dart FIPS 180-4 SHA-256 implementation and automated `ProtectionC4Metrics` calculation.
- **Image Preprocessing (`lib/core/engine/on_device_image_processor.dart`):**
  - Pure-Dart / `dart:ui` `renderTextToPng` (`720×900` document canvas) and 3-phase `preparePngForOcr` (scale to max `720px` + rotation, contrast/brightness/grayscale luminance pass, inverted binary threshold mapping with progress callbacks).
- **Volatile RAM Vault (`ProtectionLocalEngineDataSource`):**
  - In-memory-only `Map` with automatic `15-minute` TTL timers, supporting offline Rehydrate & Purge; automatically wiped on **Sign Out** and **`AppLifecycleState.detached`**.
- **Offline Export Formatter (`lib/core/engine/local_export_formatter.dart`):**
  - Pure-Dart `Isolate.run` generation of `.txt`, `.md`, `.json`, valid single-page `.pdf` (`%PDF-1.4`), and valid OpenXML `.docx` (`STORE` ZIP archive) files.

---

## 6. Light/Dark Design System, Motion & BiDi Localization

- **Unified Design Tokens (`PrivagateColors` in `lib/core/theme/app_theme.dart`, aligned 1:1 with `apps/web` & `packages/design-tokens`):**
  - **Light Theme:** Canvas `#EDF2F5`, Cards `#FFFFFF`, Soft Surface `#F7F9FA`, Border `#DDE5E9`, Midnight Navy `#102235`, Security Teal `#087F70` (`primaryAction`), Accent Teal `#20B99A` (`accent`), Soft Teal `#E5F3F0`, Token Surface `#E8EEF3`, Muted `#6F7D89`.
  - **Dark Theme:** Canvas `#0B1824`, Cards `#102235`, Soft Surface `#13283B`, Border `#294052`, Ink `#EDF4F7`, Muted `#9FB0BC`.
  - **Semantic Status:** Verified Emerald `#218557` (`#E7F5ED`), Advisory Amber `#A46818` (`#FFF3DF`), Trace Highlight `#F07B21`, Destructive Crimson `#DC2626` (`#FEF2F2`).
  - Live **Light / Dark ThemeMode toggle** persisted in `RuntimeConfig` and accessible inside `PrivagateDrawer`.
- **Motion System (`lib/core/theme/app_motion.dart`):**
  - Centralized curves and timings (`180–320 ms`, `Curves.easeOutCubic`) that automatically return `Duration.zero` when `MediaQuery.disableAnimationsOf(context)` is enabled.
- **BiDi & Trilingual Support (`EN / FR / AR`):**
  - **185 localization keys** with 100% parity across `assets/lang/en.json`, `assets/lang/fr.json`, and `assets/lang/ar.json`.
  - `ProtectedTokenTextBuilder` and `TextDirectionHelper` wrap LTR placeholders, RIBs, and numbers in Unicode LRI/PDI isolates (`\u2066...\u2069`) inside read-only mixed AR/FR sentences so brackets and punctuation never flip.
  - `CurvedBottomNavBar` adapts dynamically to Light/Dark `PrivagateColors` with a floating circular emblem over a sliding concave notch, full RTL mirroring, and `HapticFeedback.selectionClick()`.

---

## 7. Security Controls (OWASP MASVS L2)

- **Native Screenshot Blocking & App-Switcher Blur (`ScreenProtectionService` + `MainActivity.kt`):**
  - Calls Android `WindowManager.LayoutParams.FLAG_SECURE` via `MethodChannel('dz.privagate/security')` and engages `PrivacyAppSwitcherGuard` (`BackdropFilter` Navy curtain on `inactive`/`paused`) whenever **Login**, **Step 4 `Raw` view**, or **Vault `Rehydrate`** is active.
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
- **Tab 1 — Shield (`ShieldInputPage` + Steps 1–6):** Guided 6-step pipeline with image preprocessing, 5-stage engine animation, C4 metrics, destination simulation, WhatsApp-style inline editing, post-edit leak guard, multi-format export, and SHA-256 certificate re-verification.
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
