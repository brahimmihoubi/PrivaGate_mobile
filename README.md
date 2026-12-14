# PRIVAGATE Mobile (`himayagate_mobile`)

**PRIVAGATE — Protect Before You Share.**  
Sovereign mobile application built with Flutter, Feature-First Clean Architecture (`Presentation -> Domain <- Data`), and BLoC (`flutter_bloc`).

PRIVAGATE detects, validates, and pseudonymizes sensitive personal, financial, and institutional data (names, addresses, Algerian phone numbers, emails, DOB, RIB/RIP, CCP, NIF, NIN, and payment cards) across pasted text, PDF/DOCX documents, and camera/image scans before sharing with external AI platforms or third-party services, aligned with **Algerian Law 18-07** and **Law 25-11** (Official Gazette No. 48, 24 July 2025).

---

## 1. Architecture & Engineering Standards

- **Feature-First Clean Architecture (`Presentation -> Domain <- Data`):** Features (`auth`, `protection`, `evaluation`, `governance`) isolate domain entities, repository interfaces, and use cases from Dio HTTP clients and JSON models.
- **State Management (`flutter_bloc`):** Explicit `Event` / `State` BLoCs (`AuthBloc`, `ProtectionBloc`, `EvaluationBloc`, `GovernanceBloc`).
- **Dependency Injection (`get_it`):** Centralized service registration in `lib/injection_container.dart`.
- **Hybrid Live-First + Mock Fallback:** Repositories attempt the live `/api/v1` API first (`2000 ms` timeout in `hybrid` mode) and fall back gracefully to canonical synthetic payloads tagged with `source: mock_fallback` when offline. Explicit governance/validation responses (`422`, `403`, `503`, `401`) are surfaced directly as typed `Failure` objects.
- **Zero-PII Client Hygiene:** HTTP bodies are never logged by `Dio`. Only the Sanctum Bearer token, non-PII institution profile, and connectivity/language preferences (`baseUrl`, `apiMode`, `languageCode`) are persisted locally. Ephemeral RAM vault tracking stores metadata only (token prefix, filename label, entity count, TTL timestamps).

---

## 2. Navigation & Views (4-Tab Shell + Shared Curved Bottom Navbar)

The application uses a single shared animated navigation component, **`CurvedBottomNavBar`** (`lib/core/widgets/curved_bottom_nav_bar.dart`), wired to 4 persistent per-tab nested `Navigator` stacks inside `MainShellPage`:

| Tab | Primary View & Sub-Flows | Key Implemented Capabilities |
| :--- | :--- | :--- |
| **1. Shield** | `ShieldInputPage` -> `ShieldResultPage` -> `DiffInspectorPage` | Top `Text \| File \| Scan` switcher; `PDF, DOCX, JPG, PNG` upload dropzone (`Max 10 MB • Local Processing`); interactive **OpenCV Document Alignment** viewfinder (`Align Document • كشف المستند`, flash/grid/shutter controls, live `NOM`/`CCP`/`RIB` overlays); 3 Protection Levels (`Personal`, `Financial`, `Strict`); `Protect Document` CTA; color-coded pseudonymized output, `Mask / See` diff inspector, and checksum verification badges. |
| **2. Vault** | `VaultSessionPage` | **Ephemeral Vault (`الخزنة المؤقتة`)** tracking active in-memory token mapping sessions (`15m` auto-purge TTL countdown), per-session `Rehydrate` and `Purge` actions, and `Purge All Sessions` confirmation flow. |
| **3. Policy** | `EvaluationLabPage` (`Policy & Audit`) -> `AuditLogProofPage` | `Compliant • Law 18-07 & 25-11` status banner, `Entities Masked` and `Utility Score` KPI cards, `Entity Breakdown` (`Names (NER)`, `RIB / CCP (Regex)`, `Phone Numbers`, `National ID (NIN)`, `Addresses`), `Leakage Check: 0 Leaks Detected (100% Secure)` linking to interactive Zero-PII log search, and **Digitally Certified** card (`Cert #PG-9F4A • SHA-256 Verified`). |
| **4. Settings** | `GovControlPage` | Master `On / Off` Global Protection Gateway switch with confirmation dialog, connected Algerian institutions management (`Active` / `Suspended` toggles, `IP DZ` ranges, daily quota bars), and runtime **Demo & Connectivity Settings** (`Hybrid` / `Live` / `Mock`, editable `BASE_URL`, `/health` probe). |

Authentication (`features/auth/`: `SplashPage` -> `LoginPage`) sits outside the bottom navbar. The root AppBar includes the `PRIVAGATE` shield header, live `EN | FR | عربي` language toggle, a "How PRIVAGATE Works" bottom sheet, and sign-out action.

---

## 3. Shared Component: `CurvedBottomNavBar`

Located at `lib/core/widgets/curved_bottom_nav_bar.dart` (`CurvedBottomNavBar`, `CurvedNavItem`, `CurvedBottomNavBar.privagate(...)`):

- Crisp white full-width bar (`#FFFFFF`) painted with a `CustomPainter` semicircular concave cradle and rounded shoulder fillets that slide smoothly (`Curves.easeOutCubic`, `380 ms`) beneath the active tab.
- High-contrast Sovereign Navy (`#0B1F3A`) cradle rim paired with a floating white circular emblem and clipped rise-from-bottom spring icon animation (`Curves.easeOutBack`).
- SafeArea bottom inset handling, subtle haptic feedback, re-tap-to-root on active tabs, and Android hardware back handling via `PopScope`.

---

## 4. Project Structure

```text
lib/
├── core/
│   ├── config/
│   │   ├── api_constants.dart              # --dart-define BASE_URL, API_MODE, 10 MB limit, /api/v1 paths
│   │   └── runtime_config.dart             # Runtime BASE_URL, API_MODE, languageCode (EN/FR/AR), /health status
│   ├── error/
│   │   ├── exceptions.dart                 # Typed Data exceptions (422, 403, 503, 401, 413)
│   │   └── failures.dart                   # Domain Equatable failures
│   ├── navigation/
│   │   └── main_shell_page.dart            # 4-tab persistent shell (Shield, Vault, Policy, Settings)
│   ├── network/
│   │   ├── auth_interceptor.dart           # Sanctum Bearer injection (Zero-PII hygiene)
│   │   ├── dio_client.dart                 # Dynamic BASE_URL/timeout Dio client + /health probe
│   │   └── token_storage.dart              # Non-PII session storage via SharedPreferences
│   ├── theme/
│   │   └── app_theme.dart                  # Sovereign Navy design system + Arabic RTL/LTR resolver
│   ├── usecases/
│   │   └── usecase.dart                    # Base UseCase<T, Params> & NoParams
│   └── widgets/
│       └── curved_bottom_nav_bar.dart      # Shared curved-notch floating-circle bottom navbar
├── features/
│   ├── auth/                               # SplashPage, LoginPage, AuthBloc, Sanctum + Hybrid repo
│   ├── protection/                         # ShieldInputPage (Text/File/Scan), ShieldResultPage, DiffInspectorPage, VaultSessionPage, ProtectionBloc
│   ├── evaluation/                         # EvaluationLabPage (Policy & Audit), AuditLogProofPage, EvaluationBloc
│   └── governance/                         # GovControlPage (Settings & Oversight), HomeDashboardPage, GovernanceBloc
├── injection_container.dart                # get_it DI wiring
└── main.dart                               # MultiBlocProvider bootstrap

test/
├── curved_bottom_nav_bar_test.dart         # Shared CurvedBottomNavBar.privagate test
├── evaluation_bloc_test.dart               # Policy/Evaluation hybrid fallback & Zero-PII search test
├── governance_bloc_test.dart               # Telemetry, master kill-switch & institution toggle test
├── protection_bloc_test.dart               # Financial protection fallback, 422 propagation & vault lifecycle test
└── widget_test.dart                        # End-to-end Login -> 4-tab PRIVAGATE flow (Shield/Scan, Vault, Policy, Settings)
```

---

## 5. Getting Started & Running

### Prerequisites

- Flutter SDK `>= 3.32.8` (Dart `>= 3.8.1`)

### Commands

```bash
flutter pub get

# Default Hybrid mode (live-first with 2000 ms timeout -> mock fallback)
flutter run \
  --dart-define=BASE_URL=http://10.0.2.2:8000/api/v1 \
  --dart-define=API_MODE=hybrid

# Strict Live mode
flutter run \
  --dart-define=BASE_URL=http://<LAN_IP>:8000/api/v1 \
  --dart-define=API_MODE=live

# Offline Mock Demo mode
flutter run --dart-define=API_MODE=mock
```

---

## 6. Verification & Current Status

```bash
dart analyze lib test
flutter test
```

| Check | Result | Coverage |
| :--- | :--- | :--- |
| `dart analyze lib test` | 0 issues | Full `lib/` and `test/` trees |
| `protection_bloc_test.dart` | Passed | Hybrid fallback, strict 422 `ScannedPdfFailure` propagation, Protect -> Rehydrate -> Purge lifecycle |
| `evaluation_bloc_test.dart` | Passed | Hybrid fallback to evaluation/audit payloads and Zero-PII search returning 0 matches |
| `governance_bloc_test.dart` | Passed | Telemetry load, master On/Off toggle, institution status activation |
| `curved_bottom_nav_bar_test.dart` | Passed | `CurvedBottomNavBar.privagate` rendering, active notch animation, and tap callbacks |
| `widget_test.dart` | Passed | Full `LoginPage` -> `BNA-DZ` -> `Shield` (`File` + `OpenCV Scan`) -> `Vault` -> `Policy` -> `Settings` navigation at mobile viewport (`430x932`) with zero layout overflows |

---

## 7. Changelog of Validated Milestones

1. **Clean Architecture & BLoC Foundation:** Implemented core configuration, Zero-PII Dio networking, typed failure mapping, `get_it` DI, and `AuthBloc` / `ProtectionBloc`.
2. **Evaluation & Governance Expansion:** Added `EvaluationBloc`, `GovernanceBloc`, `RuntimeConfig` (live `BASE_URL` / `API_MODE` switching + `/health` probe), `DiffInspectorPage`, `AuditLogProofPage`, and `GovControlPage`.
3. **Shared Curved Bottom Navigation Bar:** Built reusable `CurvedBottomNavBar` with sliding concave notch, Sovereign Navy cradle rim, floating white circle, and spring-pop icon transition, wired to persistent per-tab nested navigators.
4. **PRIVAGATE SRS & 4-Screen Alignment:** Realigned branding, compliance labels (`Law 18-07 & 25-11`), `EN | FR | عربي` header switcher, 3 protection levels (`Personal`, `Financial`, `Strict`), `Text | File | Scan` Shield workspace with OpenCV Document Alignment viewfinder, `Ephemeral Vault` session cards (`Rehydrate` / `Purge` / `Purge All Sessions`), and `Policy & Audit` view with `SHA-256` Digital Certificate (`Cert #PG-9F4A`) while preserving the shared `CurvedBottomNavBar` widget.
5. **Android Build & Launch Stabilization:** Added `.vscode/launch.json` profiles targeting `lib/main.dart` (`Hybrid`, `Mock Demo`, `Live`) and aligned Flutter plugin subprojects (including `:shared_preferences_android`) to the cached Kotlin `2.1.0` Gradle plugin in `android/settings.gradle.kts` so Android builds succeed even offline.
