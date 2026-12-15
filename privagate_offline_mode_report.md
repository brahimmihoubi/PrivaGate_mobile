# PRIVAGATE Mobile — Offline Mode & 6-Step Shield Editor Upgrade Report

**Target App:** `himayagate_mobile` (Upgraded Shield + Minimalist Obsidian/Emerald Architecture)

**Design & Architecture Rule:** **100% Additive** — zero breaking changes to `PrivagateColors`, `AppMotion`, the 5-tab `CurvedBottomNavBar`, `PrivagateAppBar`, `FLAG_SECURE`, `TempFileScrubber`, or `ZeroPiiBlocObserver`.

**Scope of This Addendum:**
1. **Feature A — True On-Device Offline Mode (`OnDeviceProtectionEngine`):** Real deterministic air-gapped PII detection, checksums, pseudonymization, re-scan, and local RAM Vault in pure Dart.
2. **Feature B — Shield Pipeline Expansion (`5 Steps → 6 Steps`):** Adding **Step 5: Edit, Personalize & Export Prep** *before* **Step 6: Certification & Safe Export**, with full parity across `Live`, `Hybrid`, `Offline`, and `Mock` modes.

**Offline Advantage:** Aligns directly with `privagate_full_document.md` Section 3 & Section 10 (*"توفير معالجة محلية"* / *"المعالجة المحلية قدر الإمكان"*), enabling true **air-gapped, zero-network PII protection** and document preparation directly on the mobile device.

---

## 1. Strategic Purpose: `Offline Mode` vs. `Mock Mode`

Previously, when the backend (`backend/rust` / `backend/python`) was unreachable, the app fell back to **`Mock` mode** (static canned responses). Adding **Offline Mode** introduces a **real, deterministic on-device privacy engine** in pure Dart:

| Mode | Where Processing Happens | Real User Text Support | Network Required | Badge Label (`EN / FR / AR`) |
| :--- | :--- | :--- | :--- | :--- |
| **`Live`** | `backend/rust` (`:8080`) + `backend/python` (`:8000`) | Full (Text, PDF, DOCX, OCR) | Yes | `Live` / `Live` / `مباشر` (Emerald `#059669`) |
| **`Hybrid`** | Tries `Live` (`2000 ms` timeout) → falls back to **`Offline`** (for text/export) or `Mock` (for telemetry) | Full | Optional | Auto (`Live` or `Offline`) |
| **`Offline`** *(New)* | **100% On-Device Dart Engine (`Isolate.run`)** | **Yes (Real dynamic masking + local edit/export)** | **No (Air-gapped)** | `Offline` / `Hors ligne` / `محلي` (Monochrome `#F1F5F9` / `#0F172A`) |
| **`Mock`** | `ProtectionMockDataSource` (canned synthetic demo) | Preset/canned only | No | `Demo` / `Démo` / `تجريبي` |

---

## 2. Clean Architecture Integration (Zero Breaking Changes)

Extend the existing `ProtectionRepositoryImpl` cleanly by adding a **third datasource** (`ProtectionLocalEngineDataSource`) and a local export builder (`LocalExportFormatter`) without breaking existing `ShieldFlowBloc` or UI contracts:

```text
lib/
├── core/
│   ├── config/api_constants.dart            # Add ApiMode.offline enum value
│   └── engine/
│       ├── on_device_protection_engine.dart # Pure Dart Regex + Checksums + AR/FR Gazetteer + Vault
│       └── local_export_formatter.dart      # Pure Dart TXT / MD / JSON / PDF-ready export builder
└── features/protection/
    └── data/
        ├── datasources/
        │   ├── protection_remote_datasource.dart       # Existing (Dio)
        │   ├── protection_mock_datasource.dart         # Existing (Canned Demo)
        │   └── protection_local_engine_datasource.dart # NEW (Wraps Isolate.run + OnDeviceEngine)
        └── repositories/
            └── protection_repository_impl.dart         # Routes live | hybrid | offline | mock
```

### Routing Logic in `ProtectionRepositoryImpl`
- **`ApiMode.offline`:** Skips `Dio` completely and calls `ProtectionLocalEngineDataSource.protectText(...)` and `LocalExportFormatter` directly.
- **`ApiMode.hybrid`:** Calls `ProtectionRemoteDataSource` with the `2000 ms` timeout. On timeout/network failure, routes `protectText` and Step 5 export preparation to **`ProtectionLocalEngineDataSource` / `LocalExportFormatter`** (so judges or offline users get real masking and real multi-format export on *any* custom Arabic/French sentence!) while routing dashboard telemetry/audit charts to `ProtectionMockDataSource`.
- **`ApiMode.live` & `ApiMode.mock`:** Unchanged.

---

## 3. On-Device Protection Engine Specification (`on_device_protection_engine.dart`)

To keep the UI locked at 60/120 fps, execute `OnDeviceProtectionEngine.protect(...)` inside **`Isolate.run(...)`** with zero external `pub.dev` dependencies required for text protection:

### 3.1 Multi-Tier Algerian Detection (Pure Dart)
1. **Tier 1 — Algerian Financial & ID Checksums:**
   - **`RIB` / `RIP`:** 20-digit pattern (allowing spaces/hyphens) verified with **Algerian Mod-97 checksum**.
   - **`CCP`:** 6–10 digits + 2-digit key (`/`, `-`, space, `clé`, `مفتاح`) with context anchor (`CCP`, `بريدي`).
   - **`CARD`:** 16-digit `CIB` / `Edahabia` / Visa / MC verified with **Luhn checksum**.
   - **`NIF` / `NIN`:** Context-anchored 15-digit (`NIF`) and 18-digit (`NIN`) patterns.
2. **Tier 2 — Contact & Identity:**
   - **`PHONE_DZ`:** `+213`, `00213`, `05/06/07`, and landline `02x/03x/04x` with separator normalization.
   - **`EMAIL`:** Standard RFC regex.
   - **`DOB`:** Context-gated (`né(e) le`, `تاريخ الميلاد`) so transaction dates remain intact in `Financial` mode.
3. **Tier 3 — Bilingual FR/AR Contextual Detection:**
   - **`PERSON`:** Prefix-triggered Arabic/French name spans (`السيد`, `السيدة`, `بن`, `M.`, `Mme`, `Mr`) + common Algerian name/surname dictionary.
   - **`ADDRESS` / `ORG`:** 58 Algerian wilaya gazetteer + corporate suffixes (`SARL`, `EURL`, `SPA`, `ش.ذ.م.م`).

### 3.2 Protection Level Enforcement (`Personal` | `Financial` | `Strict`)
- **`Personal`:** Masks `PERSON`, `PHONE_DZ`, `EMAIL`, `ADDRESS`, `DOB` only.
- **`Financial`:** Masks `Personal` + `RIB`, `CCP`, `NIF`, `NIN`, `CARD` (preserving DZD/EUR amounts and transaction dates).
- **`Strict`:** Masks `Financial` + DZD/EUR amounts (`[AMOUNT_MASKED]`), dates (`[DATE_MASKED]`), and generic `ORG` names—generating real `over_masking_warnings` and lower `utilityScore` (~48–55%).

### 3.3 Canonical Pseudonymization, Re-scan Gate & Local Certificate
- **Consistent Mapping:** Repeated identical normalized values (e.g., `007 99999...` and `00799999...`) receive the exact same token (`[RIB_1]`, `[PERSON_1]`).
- **Mandatory Re-scan Gate (Step 4 & Step 5 Edit Guard):** Runs `ProtectionMockDataSource.countResidualLeaks()` on the output (and again after any user edits in Step 5); verifies `0` remaining sensitive patterns before unlocking Step 6.
- **Local Verification Certificate (Step 6):** Generates `CERT-LOCAL-XXXX`, an `issuedAt` UTC timestamp, `engineVersion: "local-dart-1.0"`, `mode`, `leaksRemaining: 0`, and a deterministic **SHA-256 fingerprint** computed on the *final edited & prepared* content.

### 3.4 Volatile On-Device RAM Vault (Zero Disk Persistence)
- Store `vaultToken -> { placeholder: originalValue }` strictly inside an in-memory `Map<String, _LocalVaultEntry>` with a `15-minute` TTL `Timer`.
- Supports real offline **Rehydrate** (protected by `FLAG_SECURE` / `SensitiveScreenMixin`) and **Purge / Purge All**.
- **Security Rule:** Never write local vault mappings to `SharedPreferences`, SQLite, or temporary files. Clear the in-memory map on `AppLifecycleState.detached` or `Sign Out`.

### 3.5 Graceful Handling for Files & Camera Scans Offline
- **Text Input (Step 1):** 100% functional offline in pure Dart right now.
- **Plain `.txt` / `.csv` Files:** Read in memory and pass directly to `OnDeviceProtectionEngine`.
- **Binary `.pdf`, `.docx`, & Camera OCR (`Scan`):** Without `backend/python` (`:8000` OCR/OpenCV), display a clean monochrome notice in Step 1 (`"Offline OCR/PDF extraction requires backend connection or on-device ML plugin; Text mode is 100% active offline"`)—keeping the existing `422` failure contract clean without fake errors. *(When `pub.dev` access is available later, plug in `google_mlkit_text_recognition` for on-device Latin/French OCR inside `ProtectionLocalEngineDataSource` with zero UI changes.)*

---

## 4. Shield Pipeline Expansion (`5 Steps → 6 Steps`): Pre-Export Editor, Personalization & Export Prep

Insert a dedicated **Step 5** immediately after **Step 4 (`Review & Re-scan Gate`)** and before **Step 6 (`Digital Certificate & Safe Export`)**—giving users full control to view, refine, personalize, and format their protected document before it is sealed with a SHA-256 certificate.

### 4.1 Updated 6-Step Shield Flow

| Step | Title (EN / AR) | Purpose |
| :--- | :--- | :--- |
| **Step 1** | **Source Input** (`إدخال المحتوى`) | Paste Text, upload File, or Scan Document (`OpenCV`). |
| **Step 2** | **Protection Level** (`مستوى الحماية`) | Select `Personal` \| `Financial` \| `Strict` + live rule preview. |
| **Step 3** | **Multi-Layer Engine** (`المعالجة متعددة الطبقات`) | 4-stage engine pipeline (`Extraction → Regex/NER → Pseudonymization → Re-scan`). |
| **Step 4** | **Review & Re-scan Gate** (`المراجعة وإعادة الفحص`) | Inspect `Raw \| Protected \| Entities`, Utility Score (`96%`), and initial `0 Leaks` gate. |
| **Step 5** *(New)* | **Edit, Personalize & Export Prep** (`التحرير والتخصيص وتجهيز التصدير`) | **View & edit** protected text safely, **personalize** header/watermark/AI prompt wrapper, choose **export format** (`TXT`, `MD`, `PDF`, `DOCX`, `JSON`), and pass **Final Edit Re-scan**. |
| **Step 6** | **Certificate & Safe Export** (`الشهادة والتصدير`) | Seal final prepared output with `Cert #PG-...` + SHA-256 hash, then **Copy**, **Share**, or **Download** in chosen format. |

### 4.2 Capabilities Inside Step 5 (`Edit, Personalize & Export Prep`)
1. **Protected Document Viewer & Safe Editor:**
   - Clean, focused editor card (`#FFFFFF`, `1px #E5E7EB` border) showing the sanitized document with **locked monochrome token pills** (`[PERSON_001]`, `[RIB_001]`) so users can edit surrounding prose, fix OCR typos, or add context without accidentally breaking pseudonym consistency.
   - **1-Tap `"Mask Selection"` Action:** If the user highlights any custom phrase they want to hide manually, tap **Mask Selection** to replace it with `[CUSTOM_1]` and register it in the active RAM Vault.
   - **Live Preview Toggle (`Edit` \| `Final Preview`):** Lets the user preview the exact formatted output (with headers/watermarks/metadata) before certifying.
2. **Personalization & Preparation Options (Minimalist Toggles):**
   - **Custom Document Title / Filename:** Editable clean text field (default: `PRIVAGATE_Protected_<YYYYMMDD>`).
   - **Compliance Stamp / Watermark:** Toggle `"Protected by PRIVAGATE • Law 18-07 / 25-11"` header/footer.
   - **Entity Summary Appendix:** Toggle appending a zero-PII entity count table (`PERSON: 2, RIB: 2, PHONE_DZ: 1`).
   - **AI Prompt Wrapper (1-Tap Chips):** Optional prefix for external AI tools (`None` \| `Financial Analysis` \| `Legal Summary` \| `Translation`)—e.g., *"Analyze this anonymized Algerian banking document without attempting to re-identify masked tokens."*
3. **Multi-Format Export Selector (`TXT` \| `MD` \| `PDF` \| `DOCX` \| `JSON`):**
   - Rendered cleanly as minimalist `#F1F5F9` / `#0F172A` format pills.
   - **Online (`Live`):** Delegates `.pdf` / `.docx` rendering to `backend/rust` / `backend/python` if selected, or formats locally.
   - **Offline (`Offline` & `Hybrid` Fallback):** `LocalExportFormatter` (`Isolate.run`) builds valid `.txt`, `.md`, `.json` (structured payload + tokens), and a **pure-Dart minimal `.pdf`** (or clean print-ready PDF bytes without requiring external packages) **100% offline**, so Step 5 & Step 6 work identically with zero internet.
4. **Mandatory Post-Edit Re-scan Guard:**
   - Every keystroke or edit in Step 5 marks `editRescanPassed = false` until a debounced (`300 ms`) local `countResidualLeaks()` check confirms **`0` new PII leaks** were typed or pasted in.
   - The `"Certify & Prepare Export"` CTA remains disabled (with a subtle Crimson warning pill if a phone/RIB/email was pasted) until the post-edit re-scan passes—guaranteeing **Step 6's SHA-256 certificate always hashes a verified, zero-leak document**.

### 4.3 `ShieldFlowBloc` State Extensions (Additive Only)
Extend `ShieldFlowState` cleanly without changing Steps 1–4:
- Update step bounds from `1..5` to **`1..6`** (`ShieldStepHeader` progress bar divides by `6`).
- Add fields:
  - `String editedProtectedText`
  - `ExportFormat selectedFormat` (`txt`, `md`, `pdf`, `docx`, `json`)
  - `String customFilename`
  - `bool includeComplianceHeader`
  - `bool includeEntitySummary`
  - `AiPromptPreset promptPreset` (`none`, `financialAnalysis`, `legalSummary`, `translate`)
  - `bool editRescanPassed`
  - `int editLeaksDetected`
- Add events: `ShieldProtectedTextEdited`, `ShieldCustomSpanMasked`, `ShieldExportConfigUpdated`, `ShieldProceedToCertificate`.
- Keep `TempFileScrubber` active: any temporary exported file created for OS sharing in Step 6 is deleted in `try/finally` immediately after sharing.

---

## 5. UI / UX & Motion Integration (Strict Palette Compliance)

1. **Connectivity Selector in `Settings & Oversight`:**
   - Expand the existing 3-way selector (`Hybrid | Live | Mock`) to **`Hybrid | Live | Offline | Mock`**.
   - Selecting `Offline` immediately updates the `AppBar` status pill to **`Offline`** (`#F1F5F9` fill, `#0F172A` lock/shield-offline icon) with an `AnimatedSwitcher` (`180 ms`).
2. **Shield 6-Step Pipeline Consistency:**
   - **Step 1–4:** Identical UI (`Personal / Financial / Strict`, 4-stage engine animation, `Raw | Protected | Entities` diff).
   - **Step 5 (New):** Uses the exact same `PrivagateColors` (`#0F172A`, `#F8F9FA`, `#FFFFFF`, `#E5E7EB`, `#059669`), `AppMotion.stepSlide` (`260 ms`, `Curves.easeOutCubic`), and `AnimatedSwitcher` (`180 ms`) for the `Edit | Final Preview` toggle and format pills.
   - **Step 6:** Displays `Cert #PG-...` (or `CERT-LOCAL-...` in Offline mode) with the updated SHA-256 hash of the personalized file and 1-tap `Copy`, `Share`, or `Save`.
3. **Trilingual Parity (`en.json`, `fr.json`, `ar.json`):**
   - Add only minimal keys for Offline Mode (`status_offline`, `mode_offline`, `offline_banner`, `offline_file_unsupported`) and Step 5 (`step5_title`, `step5_edit_tab`, `step5_preview_tab`, `step5_mask_selection`, `step5_filename`, `step5_watermark`, `step5_summary_table`, `step5_ai_preset`, `step5_export_format`, `step5_rescan_blocked`, `step5_certify_cta`) across all 3 JSON files to maintain **100% key parity**.

---

## 6. Verification Plan (Zero Extra Dependencies)

1. **`test/core/engine/on_device_protection_engine_test.dart`:**
   - Verify **Mod-97 RIB**, **Luhn Card**, **CCP**, **PHONE_DZ**, and mixed **AR/FR** name masking.
   - Verify **Personal vs. Financial vs. Strict** differentiation, **Canonical Consistency**, and **Local RAM Vault** `rehydrate` + `purge` + TTL expiry.
2. **`test/core/engine/local_export_formatter_test.dart`:**
   - Verify pure-Dart offline generation of `.txt`, `.md`, `.json`, and `.pdf` outputs with compliance watermark, entity summary table, and AI prompt wrapper.
3. **`test/features/protection/shield_flow_bloc_test.dart`:**
   - Verify full **Step 1 → Step 6** flow in both `ApiMode.offline` and `ApiMode.hybrid` fallback.
   - Verify **Step 5 Post-Edit Re-scan Guard** blocks transition to Step 6 if an unmasked phone/RIB is typed into the editor, and unlocks once masked.
4. **Static Analysis:**
   - Run `dart analyze lib test` → must remain at **0 issues**.