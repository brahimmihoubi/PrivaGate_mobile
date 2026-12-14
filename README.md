# HimayaGate Mobile (`himayagate_mobile`)

Sovereign mobile client for **HimayaGate** (*البوابة الوطنية لحماية البيانات البنكية قبل الذكاء الاصطناعي*), built with Flutter, Feature-First Clean Architecture, and BLoC (`flutter_bloc`).

HimayaGate Mobile enables Algerian banking staff and oversight teams to detect, validate, and pseudonymize sensitive customer data (RIB/RIP, CCP, NIF, NIN, CIB/Edahabia cards, Algerian phone numbers, DOB, and French/Arabic PII) before interacting with downstream AI systems, in alignment with **Law 18-07 (ANPDP)** and Algerian banking secrecy requirements.

---

## 1. System Position & Architecture

`himayagate_mobile` is the mobile repository of the three-repository HimayaGate platform:

| Repository | Responsibility |
| :--- | :--- |
| `himayagate-core-rust` | High-throughput Rust (`axum`) privacy engine: Tier 1-3 Algerian entity detection, Mod-97/Luhn checksums, canonical pseudonymization, isolated ephemeral RAM vault (`DashMap` + TTL), and evaluation engine. |
| `himayagate-web-laravel` | Primary web application, Sanctum authentication gateway, in-memory PDF/DOCX extraction, metadata-only SQL audit database, and versioned `/api/v1` REST API. |
| `himayagate-mobile-flutter` (`himayagate_mobile`) | Independently released Flutter mobile client communicating exclusively with `/api/v1`, equipped with a Hybrid Live-First + Mock Fallback data layer. |

### Mobile Architectural Principles

- **Feature-First Clean Architecture (`Presentation -> Domain <- Data`):** Each business capability (`auth`, `protection`, `evaluation`, `governance`) isolates domain entities, repository contracts, and use cases from Dio network clients and JSON models.
- **State Management (`flutter_bloc`):** Explicit `Event` / `State` BLoCs (`AuthBloc`, `ProtectionBloc`, `EvaluationBloc`, `GovernanceBloc`) manage asynchronous flows, error states, and vault lifecycles.
- **Dependency Injection (`get_it`):** Centralized service locator in `lib/injection_container.dart`.
- **Hybrid Live-First + Mock Fallback:** Every repository attempts the configured Laravel `/api/v1` endpoint first (with a `2000 ms` timeout in `hybrid` mode). If the gateway is unreachable or times out, it falls back seamlessly to canonical synthetic Algerian payloads tagged with `source: mock_fallback`. Explicit server governance errors (`422`, `403`, `503`, `401`) are never masked by fallback.
- **Zero-PII Client Hygiene:** HTTP request/response bodies are never logged by `Dio`. Only the Sanctum token, non-PII institution profile, and connectivity preferences (`baseUrl`, `apiMode`) are persisted in `SharedPreferences`. Active RAM vault tracking stores metadata only (token prefix, entity counts, TTL timestamps).

---

## 2. Project Structure

```text
lib/
├── core/
│   ├── config/
│   │   ├── api_constants.dart              # --dart-define BASE_URL, API_MODE, timeouts, endpoints
│   │   └── runtime_config.dart             # Mutable runtime BASE_URL, API_MODE, and /health status
│   ├── error/
│   │   ├── exceptions.dart                 # Data-layer typed exceptions (422, 403, 503, 401, 413)
│   │   └── failures.dart                   # Domain-layer Equatable failures
│   ├── navigation/
│   │   └── main_shell_page.dart            # 4-tab application shell + "How HimayaGate Works" sheet
│   ├── network/
│   │   ├── auth_interceptor.dart           # Sanctum Bearer header injection (Zero-PII hygiene)
│   │   ├── dio_client.dart                 # Dynamic BASE_URL/timeout Dio client + /health probe
│   │   └── token_storage.dart              # Non-PII session persistence via SharedPreferences
│   ├── theme/
│   │   └── app_theme.dart                  # Sovereign Navy design tokens + Arabic RTL/LTR resolver
│   ├── usecases/
│   │   └── usecase.dart                    # Base UseCase<T, Params> & NoParams
│   └── widgets/
│       └── curved_bottom_nav_bar.dart      # Shared curved-notch floating-circle navigation bar
├── features/
│   ├── auth/                               # Sanctum login, sandbox demo chips, SplashPage, AuthBloc
│   ├── protection/                         # Text/PDF/DOCX shield, Diff Inspector, RAM Vaults, ProtectionBloc
│   ├── evaluation/                         # Recall/Precision & Utility Loss Lab, Zero-PII Audit Proof
│   └── governance/                         # Command Dashboard, National On/Off Switch, Bank CRUD, Runtime Config
├── injection_container.dart                # get_it registrations for core and all 4 features
└── main.dart                               # MultiBlocProvider bootstrap and root routing

test/
├── curved_bottom_nav_bar_test.dart         # Shared CurvedBottomNavBar interaction & animation test
├── evaluation_bloc_test.dart               # SRS 8.C/8.D hybrid fallback & Zero-PII search test
├── governance_bloc_test.dart               # SRS 8.B telemetry, global kill-switch & bank status test
├── protection_bloc_test.dart               # SRS 8.A fallback, 422 propagation & vault lifecycle test
└── widget_test.dart                        # End-to-end Login -> 4-tab MainShellPage navigation test
```

---

## 3. Implemented Screens & Capabilities (10-Screen Inventory)

| # | Screen | Location | Key Capabilities Implemented |
| :--- | :--- | :--- | :--- |
| 1 | `SplashPage` | `features/auth/presentation/pages/splash_page.dart` | 1.2s Sovereign Navy startup screen with animated shield emblem and silent `GET /api/v1/health` probe (`1500 ms` timeout) to determine initial Live vs. Simulated status. |
| 2 | `LoginPage` | `features/auth/presentation/pages/login_page.dart` | Laravel Sanctum email/password authentication with hybrid fallback and one-tap Sandbox Bank Demo chips (`BNA-DZ`, `CPA-DZ`, `AGB-DZ`). |
| 3 | `HomeDashboardPage` | `features/governance/presentation/pages/home_dashboard_page.dart` | Tab 1 (Overview): Active institution card (`IP DZ` range, Law 18-07 status), 2x2 KPI grid (`Requests Today`, `Entities Shielded`, `PII Leaks Logged`, `Avg Rust Latency`), 4 Quick Action cards, and recent metadata-only activity feed. |
| 4 | `ShieldInputPage` | `features/protection/presentation/pages/shield_input_page.dart` | Tab 2 (Shield): 4 one-click synthetic Algerian banking presets (*Plainte AR*, *Relevé FR*, *Litige Mixte FR/AR*, *Over-Mask Stress Test*), auto-RTL/LTR UTF-8 text editor, in-memory `.pdf`/`.docx` picker (5 MB limit), and `Balanced` vs. `Strict / Over-Mask` mode toggle. |
| 5 | `ShieldResultPage` | `features/protection/presentation/pages/shield_result_page.dart` | Color-coded masked output with inline placeholder pills, `Live Engine` / `Simulated Demo Data` badge, latency & entity count pills, Balanced vs. Strict comparison toggle, preserved operational context chips, one-tap clipboard copy, local RAM vault rehydration, vault purge, and navigation to `DiffInspectorPage`. |
| 6 | `DiffInspectorPage` | `features/protection/presentation/pages/diff_inspector_page.dart` | Segmented `Before (Raw)` / `After (Masked)` / `Entities` inspector with `AnimatedSwitcher`, span offset listing, `Mod-97 Verified` / `Luhn Verified` badges, and Strict over-masking warning banners. |
| 7 | `EvaluationLabPage` | `features/evaluation/presentation/pages/evaluation_lab_page.dart` | Tab 3 (Eval Lab): Macro Recall, Macro Precision, Balanced Utility Retention (`96%`), Strict Over-Mask (`48%`) KPI cards, 4-field utility comparison bars, per-entity accuracy cards, and link to `AuditLogProofPage`. |
| 8 | `AuditLogProofPage` | `features/evaluation/presentation/pages/audit_log_proof_page.dart` | Sanitized metadata-only audit event stream (`raw_pii_stored: false`) and interactive "Verify Zero PII in Logs" live search returning `0 Matches Found in Logs or Database — Zero Leakage Confirmed` for masked PII. |
| 9 | `GovControlPage` | `features/governance/presentation/pages/gov_control_page.dart` | Tab 4 (Governance): Master `On / Off` Global Protection kill-switch with confirmation dialog, connected Algerian institutions list (`BNA-DZ`, `CPA-DZ`, `AGB-DZ`, `PIL-DZ`) with daily quota bars and Active/Suspended toggles, Runtime API Mode (`Hybrid` / `Live` / `Mock`) & editable `BASE_URL` with `/health` probe, and link to `VaultSessionPage`. |
| 10 | `VaultSessionPage` | `features/protection/presentation/pages/vault_session_page.dart` | Metadata-only active ephemeral RAM vault tracker with live 15-minute TTL countdown progress rings, single-session purge, and Emergency Purge All Vaults confirmation dialog. |

---

## 4. Shared Components & Design System

- **Design Tokens (`lib/core/theme/app_theme.dart`):**
  - Sovereign Navy (`#0B1F3A`), Protection Cobalt (`#2563EB`), Safe Emerald (`#10B981`), Risk Crimson (`#EF4444`), Warning Amber (`#D97706`), and Slate Surface (`#F8FAFC`).
  - `TextDirectionHelper`: Automatic Arabic RTL / French-English LTR text direction detection across input editors, result cards, and diff views.
- **Shared Curved Bottom Navigation Bar (`lib/core/widgets/curved_bottom_nav_bar.dart`):**
  - Reusable `CurvedBottomNavBar`, `CurvedNavItem`, and `CurvedBottomNavBar.himayaGate(...)` factory integrated in `MainShellPage` for the 4 main feature flows:
    1. **Overview:** `HomeDashboardPage` (`features/governance/`)
    2. **Shield:** `ShieldInputPage -> ShieldResultPage -> DiffInspectorPage` (`features/protection/`)
    3. **Eval Lab:** `EvaluationLabPage -> AuditLogProofPage` (`features/evaluation/`)
    4. **Governance:** `GovControlPage -> VaultSessionPage` (`features/governance/`, linking to `features/protection/` for active vaults)
  - `features/auth/` (`SplashPage -> LoginPage`) sits outside the bottom navigation shell.
  - Features a `CustomPainter` crisp white bar with a smoothly sliding semicircular concave cradle (`Curves.easeOutCubic`, `380 ms`), Sovereign Navy (`#0B1F3A`) cradle rim contrast, and a floating white circular emblem with a clipped rise-from-bottom spring icon animation (`Curves.easeOutBack`), haptic feedback, and SafeArea bottom inset handling.
  - Per-tab nested `Navigator` stacks inside `MainShellPage` keep `CurvedBottomNavBar` persistently visible across all pushed sub-screens, support re-tap-to-root on the active tab, and handle Android back navigation via `PopScope`.
- **Protection UI Widgets (`lib/features/protection/presentation/widgets/`):**
  - `SourceStatusBadge`: Explicit transparency pill (`Live Engine` vs. `Simulated Demo Data`).
  - `ModeSegmentedToggle`: `Balanced` vs. `Strict / Over-Mask` selector with utility trade-off guidance.
  - `EntityBadgeChip`: Color-coded entity counter chips with checksum verification indicator.
  - `HighlightedProtectedText`: Rich text renderer highlighting canonical placeholders (`[RIB_1]`, `[PERSON_1]`, `[AMOUNT_MASKED]`) with automatic RTL/LTR alignment.

---

## 5. REST API Contract & Error Handling

The mobile client consumes the following versioned Laravel `/api/v1` endpoints:

| Feature | Method & Path | Hybrid Fallback Contract |
| :--- | :--- | :--- |
| Health | `GET /api/v1/health` | Sets `RuntimeConfig.detectedSource` (`live` vs. `mockFallback`) |
| Auth | `POST /api/v1/auth/login`, `GET /api/v1/auth/me` | Synthetic Algerian bank sandbox profiles (`BNA-DZ`, `CPA-DZ`, `AGB-DZ`) |
| Protection | `POST /api/v1/protect/text`, `POST /api/v1/protect/file` | SRS Section 8.A canonical payload + dynamic offline FR/AR pseudonymizer |
| RAM Vault | `POST /api/v1/vault/rehydrate`, `DELETE /api/v1/vault/{token}` | In-memory offline demo vault |
| Evaluation | `POST /api/v1/evaluation/run`, `GET /api/v1/audit/logs` | SRS Sections 8.C & 8.D canonical datasets |
| Governance | `GET /api/v1/gov/telemetry`, `PATCH /api/v1/gov/toggle`, `PATCH /api/v1/gov/institutions/{id}/status` | SRS Section 8.B canonical telemetry & stateful local mock toggles |

### Explicit Error Mapping

- `422 SCANNED_PDF_UNSUPPORTED` -> `ScannedPdfFailure` (informs user that image-only PDFs require Phase 2 OCR).
- `403 Forbidden` -> `InstitutionSuspendedFailure` (institution suspended in Oversight Console).
- `503 Service Unavailable` -> `GatewayDisabledFailure` (global protection switch turned OFF).
- `401 Unauthorized` -> `UnauthorizedFailure` (clears stale Sanctum token and prompts re-authentication).
- `413 Payload Too Large` / client-side `> 5 MB` check -> `ValidationFailure`.

---

## 6. Getting Started & Running

### Prerequisites

- Flutter SDK `>= 3.32.8` (Dart `>= 3.8.1`)

### Install Dependencies

```bash
flutter pub get
```

### Run Modes

```bash
# Default Hybrid mode (live-first with 2000 ms timeout -> mock fallback)
flutter run \
  --dart-define=BASE_URL=http://10.0.2.2:8000/api/v1 \
  --dart-define=API_MODE=hybrid

# Strict Live mode (connect directly to local or LAN Laravel gateway)
flutter run \
  --dart-define=BASE_URL=http://<LAN_IP>:8000/api/v1 \
  --dart-define=API_MODE=live

# Offline Mock Demo mode
flutter run --dart-define=API_MODE=mock
```

Both `BASE_URL` and `API_MODE` can also be modified at runtime inside **Governance -> Demo & Connectivity Settings** without rebuilding the binary.

---

## 7. Verification & Quality Status

All static analysis checks and automated tests pass cleanly:

```bash
dart analyze lib test
flutter test
```

| Check | Result | Coverage |
| :--- | :--- | :--- |
| `dart analyze lib test` | 0 issues | Full `lib/` and `test/` trees |
| `protection_bloc_test.dart` | Passed | Hybrid fallback to SRS 8.A, strict 422 `ScannedPdfFailure` propagation, Protect -> Rehydrate -> Purge lifecycle |
| `evaluation_bloc_test.dart` | Passed | Hybrid fallback to SRS 8.C/8.D payloads and Zero-PII live search returning 0 matches |
| `governance_bloc_test.dart` | Passed | SRS 8.B telemetry load, global On/Off kill-switch toggle, institution activation |
| `curved_bottom_nav_bar_test.dart` | Passed | Shared curved-notch navigation bar rendering, tab switch animation, and callback dispatch |
| `widget_test.dart` | Passed | End-to-end `LoginPage` -> `BNA-DZ` sandbox login -> all 4 `MainShellPage` tabs verified at mobile viewport (`430x932`) with zero layout overflows |

---

## 8. Summary of Completed Work

1. **Foundation & Clean Architecture Core:** Configured `ApiConstants`, `RuntimeConfig`, dynamic `DioClient` with Zero-PII `AuthInterceptor`, `TokenStorage`, typed exceptions/failures, and Sovereign Navy `AppTheme` with Arabic RTL/LTR detection.
2. **Authentication & App Entry:** Implemented `AuthBloc`, Sanctum + Hybrid repository, `SplashPage` (with `/health` probe), `LoginPage` (with 1-tap bank demo chips), and 4-tab `MainShellPage`.
3. **Protection Engine UI & Vault Lifecycle:** Implemented text and in-memory PDF/DOCX shielding, 4 synthetic FR/AR banking presets, `ShieldResultPage`, `DiffInspectorPage` (`Mask / See` + Mod-97/Luhn badges), and `VaultSessionPage` (15m TTL countdown + Emergency Purge All).
4. **Evaluation & Zero-Leakage Proof:** Implemented `EvaluationBloc`, `EvaluationLabPage` (Precision/Recall + 4-field utility retention comparison), and `AuditLogProofPage` (interactive Zero-PII log search).
5. **Command Dashboard & Governance:** Implemented `GovernanceBloc`, `HomeDashboardPage`, and `GovControlPage` (global kill-switch, bank status/quota controls, runtime `BASE_URL`/`API_MODE` switcher).
6. **Shared Curved Navigation Component & Persistent Tab Stacks:** Built `CurvedBottomNavBar` (`CurvedBottomNavBar.himayaGate`) with white floating circle, Sovereign Navy cradle rim, animated sliding concave notch, and rising spring-pop icon transition, wired to per-tab nested `Navigator` stacks in `MainShellPage` so the bar persists across all 4 main feature sub-flows.
7. **Automated Verification:** Achieved 0 static analysis issues and 7/7 passing unit, BLoC, and widget tests.
