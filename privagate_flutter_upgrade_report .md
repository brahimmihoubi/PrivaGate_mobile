# PRIVAGATE Mobile (`himayagate_mobile`) — Senior Flutter Technical Audit & Upgrade Report

**Project:** PRIVAGATE (*Protect Before You Share*)

**Target Stack:** Flutter (Dart) · `flutter_bloc` + `bloc_concurrency` · `go_router` · `get_it` · `dio`

**Aligned Monorepo Services:** `apps/web` (Next.js) · `backend/rust` (`:8080`) · `backend/python` (`:8000` OCR/OpenCV/NLP)

**Compliance Baseline:** Algerian Law 18-07 (ANPDP) · Law 25-11 (2025) · OWASP MASVS L2

> **Important Implementation Note (Hybrid Live + Static Fallback Rule):**
> While core Shield processing is already built on the backend, **end-to-end backend-to-mobile integration may not be completed immediately**. Because **PRIVAGATE Mobile operates on a Hybrid Live-First (`2000 ms` timeout) + Static Mock Fallback architecture**, the developer/editor **must implement every upgraded feature, screen, and all 5 steps of the Shield pipeline in full working static/mock mode first** (via `ProtectionMockDataSource` and deterministic synthetic responses). Every UI state—including Step 3's 4-stage engine animation, Step 4's Diff & Re-scan Gate, Step 5's Digital Verification Certificate, and Vault/Policy/Audit—must render and function seamlessly offline until live `backend/rust` / `backend/python` integration is wired in, with zero breaking changes when switching between `mock`, `hybrid`, and `live` modes.

## 1. Executive Summary

The current Flutter build successfully validates the core hackathon prototype: branded launcher icon, splash screen, Sanctum login with sandbox bank chips (`BNA-DZ`, `CPA-DZ`, `AGB-DZ`), trilingual drawer (`EN / FR / عربي`), 5-tab navigation (`Home`, `Shield`, `Vault`, `Policy`, `Settings`), Ephemeral Vault TTL countdown, Policy & Audit proof, and Oversight settings.

To upgrade **PRIVAGATE** from a prototype into an **international, enterprise-grade fintech application**, this report audits five core pillars plus four critical production additions—preserving the **AppBar and 5-tab BottomNavBar structure** (optimizing only their UX and motion) while transforming the **Shield** feature into a **5-step guided pipeline** directly aligned with `privagate_full_document.md`.

## 2. User Experience (UX) Audit & Upgrade

### 2.1 AppBar & BottomNavBar (UX & Motion Optimization Only)

* **Current Observation:**

  * The 5-tab BottomNav (`Home`, `Shield`, `Vault`, `Policy`, `Settings`) with the elevated circular indicator is clean and recognizable.

  * The AppBar (`Menu` drawer button + `Notifications` bell) is minimal, but lacks contextual screen orientation between the two icons, and tab switches snap without tactile feedback.

* **Upgrade Plan:**

  * **Keep the 5-tab BottomNavBar and AppBar layout intact.**

  * Add a subtle centered **Screen Title + Live/Demo Status Dot** inside the AppBar that crossfades cleanly on route changes.

  * Preserve scroll state and active inputs across tabs using `StatefulShellRoute.indexedStack` (preventing loss of pasted text when checking `Vault` or `Policy`).

  * Trigger `HapticFeedback.selectionClick()` on BottomNav tab selection.

### 2.2 Transforming "Shield" into a 5-Step Guided Pipeline

Currently, `Shield` combines input mode, presets, protection level, and execution on a single screen, then jumps to a dense result screen. Based on **Sections 4.6, 5, and 6.2 of `privagate_full_document.md`**, the core protection flow should be divided into **5 explicit, scannable steps** with a sleek horizontal progress bar at the top:

| Step | Title (EN / AR) | User Action & UX Value | 
| ----- | ----- | ----- | 
| **Step 1** | **Source Input** (`إدخال المحتوى`) | Choose **Text** (with 1-tap `Plainte AR`, `Relevé FR`, `Litige Mixte` presets), **File** (`PDF / DOCX / JPG / PNG` up to 10 MB), or **Scan** (`OpenCV` document alignment camera). | 
| **Step 2** | **Protection Level** (`مستوى الحماية`) | Select **Personal**, **Financial** (Recommended), or **Strict**. Display a 1-line dynamic rule preview showing which Algerian entity categories will be masked before processing. | 
| **Step 3** | **Multi-Layer Engine** (`المعالجة متعددة الطبقات`) | Replace the generic `"Protecting..."` spinner with a live 4-stage visual pipeline: `1. Extraction / OCR` → `2. Regex + NER` → `3. Pseudonymization` → `4. Mandatory Re-scan`. | 
| **Step 4** | **Review & Re-scan Gate** (`المراجعة وإعادة الفحص`) | Inspect **Raw vs. Protected vs. Entities**, verify **Utility Retention (`96%`)** and **Over-masking Warnings**, and pass the mandatory **Re-scan Gate** (`0 Leaks Remaining`). Export remains blocked if re-scan fails. | 
| **Step 5** | **Certificate & Safe Export** (`الشهادة والتصدير`) | View the **Digital Verification Certificate** (`Cert #PG-9F4A`, SHA-256 hash, timestamp, engine version, level), then **Copy Safe Text**, **Share / Export Protected**, or manage in **Ephemeral Vault** (`15m TTL`). | 

## 3. User Interface (UI) Audit & Recorded Video Bug Fixes

Direct inspection of the two recorded app walkthroughs identified specific layout, truncation, and bidirectional text issues to fix immediately:

| Screen & Location | Observed Issue in Recording | Engineering Fix | 
| ----- | ----- | ----- | 
| **Result AppBar** | Title `"Protecte..."` truncates next to the `"Simulated Demo Data"` pill. | Wrap title in `Expanded` with `TextOverflow.ellipsis` and shorten pill label to `"Live"` or `"Demo"`. | 
| **Mask/See Segmented Control** | `"After (Masked)"` wraps onto 3 lines (`After (Maske d)`). | Use concise single-word labels (`Raw` \| `Protected` \| `Entities`) with `maxLines: 1` and `FittedBox(fit: BoxFit.scaleDown)`. | 
| **Entities List** | `PHONE_DZ` wraps inside its left badge (`PHONE_D Z`), `[PHONE_1]` breaks across lines, and `Span offsets` wraps (`offset s:`). | Enforce `softWrap: false`, give the entity type chip a fixed minimum width or `IntrinsicWidth`, and render offsets as a compact monospace pill (`66–78`). | 
| **Mixed Arabic / French Text** | Mixed Arabic text with `007 99999...` and `:RIB` flips punctuation and bracket order. | Wrap all LTR tokens (`[PERSON_001]`, `[RIB_001]`, numbers, DZD amounts) in Unicode BiDi isolate markers (`\u2066...\u2069`) inside `SelectableText.rich` `TextSpan`s. | 
| **Drawer Language Header** | Minor clipping/spacing glitch on `"LANGUAGE / اللغة"` in LTR mode. | Use clean `Row` with `MainAxisAlignment.spaceBetween` and explicit `Noto Sans Arabic` fallback font. | 

### Unified Minimalist Design Tokens (`ThemeExtension<PrivagateColors>`)

Keep Web (`apps/web`) and Mobile 100% consistent with zero multi-color "rainbow" badges:

* **Canvas:** `#F8F9FA` · **Cards:** `#FFFFFF` · **Hairline Borders:** `#E5E7EB` (`1px`)

* **Primary Brand & Ink:** Deep Obsidian `#0F172A` · **Secondary Muted Text:** `#6B7280`

* **Monochrome Token Pills:** `#F1F5F9` fill with `#0F172A` `JetBrains Mono` text

* **Single Functional Status:** Muted Emerald `#059669` (`#ECFDF5` soft tint) strictly for `Verified` / `Live` states (with Crimson `#DC2626` reserved strictly for destructive `Purge` / `Blocked` alerts)

## 4. Audit of Control: Security, Flutter & BLoC Best Practices

### 4.1 Mobile Security Controls (OWASP MASVS Level 2)

1. **Screen Capture & App-Switcher Protection:**

   * Enable `FLAG_SECURE` on Android (`flutter_windowmanager_plus` or platform channel) and an Obsidian privacy blur overlay on iOS (`AppLifecycleState.inactive` / `paused`) whenever **Step 4 (`Raw` view)**, **Vault `Rehydrate`**, or **Sign-In** is displayed.

2. **Biometric Gate (`local_auth`) for Sensitive Actions:**

   * Require FaceID / Fingerprint authentication before calling `POST /vault/rehydrate` or toggling the Step 4 Diff view to **Raw (Original)**.

3. **Zero-Disk-Leakage Temp File Scrubbing:**

   * `file_picker` and `camera` cache temporary copies in `getTemporaryDirectory()`. Immediately delete the temp file in a `try/finally` block as soon as the upload/OCR request finishes.

4. **Network & Token Hygiene:**

   * Keep `Dio` request/response body logging permanently disabled across all build modes; log only `request_id` and `latency_ms`.

   * Store Sanctum/JWT tokens exclusively in `flutter_secure_storage` (Keychain / EncryptedSharedPreferences).

   * Add **TLS Certificate Pinning** (`IOHttpClientAdapter` + `SecurityContext`) for production banking deployments.

5. **Clipboard Safety:**

   * Only enable one-tap `Copy` on the **Protected** output; display a confirmation warning if an authorized admin manually copies raw/rehydrated text.

### 4.2 BLoC State Management Audit

1. **Dedicated `ShieldFlowBloc` for the 5-Step Pipeline:**

   * Manage `step (1..5)`, `inputMode`, `protectionLevel`, `engineStage (1..4)`, `result`, and `certificate` in an immutable `@freezed` state so users can navigate backward (`Step 4 → Step 2` to change `Financial → Strict`) without losing their input.

2. **Event Concurrency (`bloc_concurrency`):**

   * Apply `droppable()` to `ProtectSubmitted` and `VaultPurgeRequested` to prevent double-tap duplicate requests.

   * Apply `restartable()` to `AuditSearchChanged` and `LanguageChanged`.

3. **Prevent Rebuild Storms (`BlocSelector`):**

   * In the **Vault** tab, isolate the 1-second TTL countdown (`13:58 left`) inside `BlocSelector<VaultBloc, VaultState, int>` so only the timer text widget rebuilds every second—not the entire `ListView`.

4. **Strict Side-Effect Separation:**

   * Trigger navigation, `HapticFeedback`, and snackbars exclusively inside `BlocListener` / `BlocConsumer` with `listenWhen`, never inside `BlocBuilder`.

5. **Zero-PII `BlocObserver`:**

   * Override `toString()` on all events and states that carry user text or entity values so raw PII never appears in console logs or crash telemetry.

## 5. Code Quality & Performance Optimization

* **Align Contracts with the New Monorepo (`README.md`):**

  * Migrate `api_constants.dart` and DTOs (`freezed` + `json_serializable`) to target `backend/rust` (`:8080`) and `backend/python` (`:8000` OCR/OpenCV), supporting `personal | financial | strict` and the `certificate` response schema.

* **Offload Image Pre-Processing to Dart Isolates:**

  * Camera scans from **Step 1 (Scan)** can be 4–12 MB. Resize and compress images (max `2048px` edge, `85%` JPEG) inside `Isolate.run(...)` before multipart upload so the UI thread stays locked at 60/120 fps.

* **Declarative Routing (`go_router`):**

  * Replace imperative `Navigator.push` calls with `StatefulShellRoute.indexedStack` for the 5 bottom tabs and typed sub-routes for Shield Steps 1–5 and Audit Proof inspection.

* **Static Analysis & Linting:**

  * Adopt `very_good_analysis` in `analysis_options.yaml` (enforcing `const` constructors, `unawaited_futures`, and `avoid_print`).

## 6. Motion Effects Specification

Centralize all timing and curves in `lib/core/theme/app_motion.dart`, honoring `MediaQuery.disableAnimationsOf(context)` (returning `Duration.zero` when reduced motion is enabled):

| Component / Transition | Motion Behavior | Duration & Curve | Flutter Implementation | 
| ----- | ----- | ----- | ----- | 
| **BottomNavBar (5 Tabs)** | Smoothly glides/scales the elevated active circle (`1.0 → 1.12`) + haptic click | `200 ms` · `Curves.easeOutCubic` | `AnimatedScale` + `AnimatedContainer` + `IndexedStack` | 
| **AppBar Title & Live Dot** | Crossfade + subtle `4px` vertical slide on tab switch; soft Emerald pulse when `Live` | `180 ms` · `Curves.easeOutCubic` | `AnimatedSwitcher` + `TweenAnimationBuilder` | 
| **Shield Step Progress Bar** | Smooth width expansion across Steps 1 → 5 | `260 ms` · `Curves.easeOutCubic` | `AnimatedContainer` / `TweenAnimationBuilder<double>` | 
| **Shield Step Transitions** | Directional horizontal slide + fade (mirrors automatically for RTL Arabic vs. LTR) | `260 ms` · `Curves.easeOutCubic` | `AnimatedSwitcher` + `SlideTransition` (`TextDirection` aware) | 
| **Step 1 (Scan) Laser Sweep** | Continuous top-to-bottom scan line over OpenCV document frame | `1500 ms` loop · `Curves.linear` | `RepaintBoundary` + `CustomPainter` | 
| **Step 3 (Engine Pipeline)** | Staggered Emerald checkmarks as `OCR → Regex/NER → Masking → Re-scan` complete | `150 ms` stagger · `Curves.easeOut` | `AnimatedOpacity` + `AnimatedScale` | 
| **Step 4/5 Card & Certificate** | Smooth `Hero` morph from input card to Verified Result + Certificate badge | `320 ms` · `Curves.easeInOutCubic` | `Hero` + `AnimatedSize` | 
| **Validation / Block Error** | Subtle horizontal micro-shake (`±6px`) + `HapticFeedback.lightImpact()` | `240 ms` · `Curves.easeOut` | `TweenSequence<Offset>` | 

## 7. Missing Critical Parts (Senior Flutter Additions)

1. **OS Share Sheet Interception (`receive_sharing_intent` / iOS Share Extension):**

   * Delivers the true *"Protect Before You Share"* experience: users tap **Share → PRIVAGATE** from WhatsApp, Gmail, or Files, land directly on **Step 2 (Protection Level)** with the document preloaded, sanitize it, and forward the safe copy.

2. **Environment Flavoring & Build Hardening:**

   * Manage `mock`, `staging`, and `prod` environments via `--dart-define-from-file=config/<env>.json`.

   * Compile release binaries with `--obfuscate --split-debug-info=build/symbols` to protect client-side logic.

3. **Automated Test Pyramid & Golden Tests:**

   * **Unit/BLoC Tests (`bloc_test` + `mocktail`):** 100% coverage of `ShieldFlowBloc` (Steps 1–5), `droppable()` concurrency, `VaultBloc` TTL purge, and `422 ScannedPdfFailure`.

   * **Golden Tests (`golden_toolkit`):** Automated pixel-snapshot tests in `EN`, `FR`, and `AR` (RTL) to catch truncation (`Protecte...`, `After (Masked)`) in CI before release.

4. **Zero-PII Crash & Error Telemetry:**

   * Global `PlatformDispatcher.instance.onError` and custom `ErrorWidget.builder` that sanitize stack traces and strip all user text or file names before logging.

## 8. Phased Implementation Roadmap

1. **Sprint 1 — Design System, Security & Navigation Polish:**

   * Implement `ThemeExtension<PrivagateColors>`, `AppMotion`, BiDi isolate helper, and `very_good_analysis`.

   * Fix all 5 UI bugs observed in the video recordings.

   * Optimize AppBar + 5-tab BottomNavBar UX/motion with `go_router` (`StatefulShellRoute.indexedStack`).

   * Add `FLAG_SECURE`, `local_auth` biometric gate, and temp-file scrubber.

2. **Sprint 2 — Legendary 5-Step Shield Pipeline & Monorepo Integration:**

   * Build `ShieldFlowBloc` (`bloc_concurrency`) and the 5-step Shield UI (`Input → Level → Engine Pipeline → Diff & Re-scan Gate → Certificate & Export`).

   * Align DTOs with `backend/rust` (`:8080`) and `backend/python` (`:8000` OCR/OpenCV) + `Isolate.run` image compression.

3. **Sprint 3 — OS Share Interception, Testing & Release Hardening:**

   * Integrate `receive_sharing_intent` (Android/iOS Share Extension).

   * Add `bloc_test` suite + `AR/FR/EN` golden tests + `--obfuscate` release pipeline.