# PRIVAGATE Mobile — Visual Identity Report

**Application:** PRIVAGATE Mobile (`privagate_mobile`)  
**Tagline:** *Protect Before You Share*  
**Design System:** Midnight Obsidian & Cyber Teal (Material 3, Sovereign BankTech)  
**Compliance Context:** Algerian Law 18-07 & Law 25-11 (ANPDP / Banking Secrecy)  
**Supported Locales:** English (`EN`), French (`FR`), Arabic (`AR` — full RTL mirroring)

---

## 1. Brand Positioning & Visual Philosophy

PRIVAGATE sits at the intersection of **institutional banking trust** and **modern AI-era privacy protection**. Its visual identity is engineered to avoid two common pitfalls:
- **Generic enterprise flatness** (overly muted gray/blue forms that feel dated).
- **Consumer rainbow clutter** (mixing unrelated bright hues that dilute security authority).

Instead, PRIVAGATE uses a disciplined **60 / 30 / 10** visual language:
- **60% Calm Light Canvas:** Cool Pearl (`#F4F7FA`) backgrounds paired with pure white (`#FFFFFF`) elevated cards and `1px` Mist Slate (`#DDE5EF`) borders.
- **30% Sovereign Obsidian Structure:** Obsidian Ink (`#09131F`) for brand marks, primary headings, active level pills, and the single thumb-zone primary CTA per screen.
- **10% Cyber Teal Focus:** A single signature security accent (`#0D9488`, soft tint `#F0FDFA`) reserved for active controls, scanning frames, interactive affordances, and protection highlights.
- **Semantic-Only Status Colors:** Emerald, Amber, and Rose-Red appear strictly to communicate verified compliance, over-masking/TTL warnings, or destructive actions (`Purge`, `Sign Out`).

---

## 2. Logo, Brand Mark & Launch Continuity

- **Emblem (`PrivagateLogoBadge`):** Backed by `assets/icon/app_icon_rounded.png` — a split-gate white shield set on a deep Obsidian rounded square (`borderRadius = size * 0.26`).
- **Contrast Rule:** Because the emblem's base is dark Obsidian, primary entry screens (`SplashPage` and `LoginPage`) use pure white (`#FFFFFF`) and Cool Pearl (`#F4F7FA`) canvases with a soft ambient drop shadow (`#09131F` at `14%` opacity, `20px–22px` blur, `8px–10px` Y-offset). This guarantees crisp separation with zero dark-on-dark blending.
- **Wordmark:** `PRIVAGATE` set in uppercase bold (`w800`, `26sp–30sp`, `+2.0` to `+2.2` letter-spacing) in Obsidian Ink (`#09131F`).
- **Native Launch Continuity:** Android launch resources (`drawable-v21/launch_background.xml`, `values-v31/styles.xml`, `values-night-v31/styles.xml`) lock `windowSplashScreenBackground` to `#FFFFFF` across both Light and Dark OS modes, transitioning seamlessly into Flutter's white `SplashPage` (`750 ms`) and light Cool Pearl `LoginPage`.

---

## 3. Color Palette (`lib/core/theme/app_theme.dart`)

| Token (`AppColors`) | Name | Hex | Role & Usage |
| :--- | :--- | :--- | :--- |
| `sovereignNavy` | Obsidian Ink | `#09131F` | Primary brand anchor, drawer header, primary CTA fill, headings, active level pills, bottom navbar cradle rim |
| `sovereignNavyLight` | Deep Slate Night | `#132236` | Subtle dark header gradient end, OpenCV scan viewfinder surface |
| `protectionCobalt` | Cyber Teal | `#0D9488` | Signature security accent: focus rings, upload/file icon badges, scan frame border, `Rehydrate` button, utility KPI highlight |
| `protectionCobaltSoft` | Ice Teal Mist | `#F0FDFA` | Soft icon badge containers, ready-to-scan chips, synthetic probe chips |
| `slateSurface` | Cool Pearl | `#F4F7FA` | Global scaffold canvas background |
| `slateCard` | Pure White | `#FFFFFF` | Cards, `CurvedBottomNavBar` surface, text inputs, modal bottom sheets |
| `slateBorder` | Mist Slate | `#DDE5EF` | `1px` card outlines, hairline row dividers, segmented control tracks |
| `slateInk` | Carbon Ink | `#0F172A` | Primary body copy and document text |
| `slateMuted` | Cool Gray | `#5B6B7F` | Captions, metadata, section overlines, inactive nav icons |
| `safeEmerald` / `safeEmeraldSoft` | Signal Emerald | `#059669` / `#ECFDF5` | `Compliant • Law 18-07 & 25-11`, `0 Leaks Detected`, `raw_pii: false`, Mod-97/Luhn verified badges |
| `warningAmber` / `warningAmberSoft` | Warm Amber | `#D97706` / `#FFFBEB` | Strict over-masking warnings, low-TTL (`< 3:00`) vault alerts |
| `riskCrimson` / `riskCrimsonSoft` | Muted Rose-Red | `#E11D48` / `#FFF1F2` | Destructive actions (`Purge`, `Purge All`, `Sign Out`), blocked/suspended states |

---

## 4. Typography & Bilingual RTL System (`AppTypography`)

Typography is centralized in `lib/core/theme/app_theme.dart` to support Latin (`EN`, `FR`) and Arabic (`AR`) scripts cleanly without clipping or horizontal numeral jitter:

| Token (`AppTypography`) | Spec | Features & Usage |
| :--- | :--- | :--- |
| `screenTitle` | `20sp` / `w800` / `#09131F` | Top view titles (`Vault`, `Policy & Audit`, `Zero-Leakage Audit Proof`) |
| `sectionOverline` | `11sp` / `w800` / `#5B6B7F` / `+0.75` tracking | Uppercase section headers (`PROTECTION LEVEL`, `WORKSPACE`) |
| `cardTitle` | `14.5sp` / `w700` / `#09131F` / `1.3` height | Document filenames, breakdown headers, card titles |
| `bodyDocument` | `14sp` / `w400` / `#0F172A` / `1.6` height | Document input, protected output, diff previews (extra line height accommodates Arabic diacritics) |
| `caption` | `12sp` / `w500` / `#5B6B7F` / `1.35` height | Trust cues, file metadata, protection level descriptions |
| `heroKpi` | `28sp` / `w800` / `tabularFigures()` | KPI counters (`12`, `96%`) preventing width jumps |
| `tabularMeta` | `12sp` / `w600` / `tabularFigures()` | Live 15-minute TTL countdowns (`14:40 left`), latencies (`2.4 ms`), file sizes |
| `monoCode` | `12sp` / `w700` / `monospace` / `tabularFigures()` | Always rendered `TextDirection.ltr` for `[RIB_1]`, `Cert #PG-9F4A`, UUIDs, and `IP DZ` ranges |

### Bilingual & RTL Directionality
- **App-Level Mirroring:** `MaterialApp.builder` wraps the widget tree in reactive `Directionality` (`TextDirection.rtl` for `AR`, `TextDirection.ltr` for `EN`/`FR`) driven by `LocaleController`.
- **Document-Level Detection:** `TextDirectionHelper.resolve(text)` automatically aligns Arabic customer banking texts RTL even when the app UI is set to English or French.

---

## 5. Spatial Rhythm & Shared Body Primitives

All screen bodies enforce a strict 4pt/8pt spatial grid via `AppSpacing` (`16px` horizontal screen padding, `12px` card gap, `18px` section gap, `16px` card radius, `12px` control radius) and `lib/core/widgets/privagate_body_kit.dart`:

- **`PrivagateSurfaceCard`:** Pure white card, `1px` Mist Slate border, `16px` radius, subtle ambient Obsidian shadow (`3.5%` opacity, `12px` blur, `(0, 4)` offset), with built-in `InkWell` + `HapticFeedback.selectionClick()`.
- **`PrivagateSectionHeader`:** Consistent overline label with overflow-safe trailing widget slot.
- **`PrivagateTrustBanner`:** Semantic banners (`verified`, `info`, `warning`) with guaranteed `Flexible` text wrapping across all 3 languages.
- **`PrivagatePrimaryCta`:** Enforces the **One Primary CTA per Screen (Thumb-Zone)** rule: full-width `52px` Obsidian Ink button (`14px` radius), Cyber Teal icon accent, integrated loading indicator, and `HapticFeedback.lightImpact()`.
- **`PrivagateKpiTile`:** Standardizes 2-column hero KPI presentation with tabular numerals.

---

## 6. Navigation & Signature Motion Identity

- **Curved Bottom Navigation Bar (`lib/core/widgets/curved_bottom_nav_bar.dart`):**
  - Reusable 5-tab bar (`Home`, `Shield`, `Vault`, `Policy`, `Settings`) with a `CustomPainter` semicircular concave cradle and rounded shoulder fillets.
  - High-contrast Obsidian Ink cradle rim framing a floating `54px` white circular emblem.
  - **Signature Animation:** Smooth horizontal notch slide (`Curves.easeOutCubic`, `380 ms`) paired with a clipped rise-from-bottom spring icon pop (`Curves.easeOutBack`, `320 ms`).
  - **RTL-Aware Geometry:** Mirrors `notchCenterX` horizontally (`width - ((animatedIndex + 0.5) * itemWidth)`) in Arabic RTL mode so the notch tracks right-to-left tabs accurately, with `FittedBox` labels and `Semantics` accessibility.
- **Navigation Drawer (`lib/core/widgets/privagate_drawer.dart`):**
  - Rounded directional inner corners (`28px`), clean Obsidian Ink header with brand logo, user name, and institution badge (zero rainbow accents), single-line `48 dp` touch-target 5-tab workspace items (with live active Vault count badge), Arabic-safe `letterSpacing`, compliance shortcuts, `English | Français | عربي` segmented language switcher, and pinned soft rose-red `Sign Out` footer.
- **Minimalist Curved AppBar (`lib/core/widgets/privagate_app_bar.dart`):**
  - `72 dp` height with `20 px` bottom curve, Obsidian Ink gradient, `16 dp` grid-aligned `44×44 dp` menu and notification buttons (with Signal Emerald unread dot), plus `showBackButton` / `title` / `trailing` mode for sub-pages.

---

## 7. Screen-by-Screen Visual Summary

| View | Primary Visual Signature |
| :--- | :--- |
| **Splash (`SplashPage`)** | Pure white canvas, elevated `88px` Obsidian logo badge, wide-tracked `PRIVAGATE` wordmark, thin `3px` Cyber Teal progress bar (`750 ms`). |
| **Login (`LoginPage`)** | Cool Pearl canvas, elevated `76px` logo badge, minimal white `PrivagateSurfaceCard`, Obsidian `Sign In` CTA, single-row equal-width horizontal sandbox bank buttons (`BNA-DZ`, `CPA-DZ`, `AGB-DZ`). |
| **Home (`HomeDashboardPage`)** | Obsidian greeting header, 3-tile quick actions, horizontal `Row` KPI cards (`38×38` tinted icon + tabular value + label), and recent metadata-only activity rows. |
| **Shield (`ShieldInputPage`)** | `Text \| File \| Scan` segmented switcher; Ice Teal upload dropzone & ready-to-scan file chip; dark Obsidian (`#09131F`/`#132236`) OpenCV Document Alignment viewfinder with Cyber Teal frame & live `NOM`/`CCP`/`RIB` tags; 3-level selector (`Personal`, `Financial`, `Strict`); Obsidian `Protect Document` CTA. |
| **Result & Diff (`ShieldResultPage`, `DiffInspectorPage`)** | Color-coded inline monospace placeholder pills (`[RIB_1]`, `[PERSON_1]`), `AnimatedSwitcher` `Mask / See` transitions, Mod-97/Luhn verified chips, and strict over-masking warning banners. |
| **Vault (`VaultSessionPage`)** | Soft info trust banner, tabular `15m` TTL countdowns (shifting to Warm Amber under `3:00`), Ice Teal file badges, side-by-side Cyber Teal `Rehydrate` and Rose-Red `Purge` actions. |
| **Policy & Audit (`EvaluationLabPage`, `AuditLogProofPage`)** | Signal Emerald compliance banner, 2-column tabular KPI tiles, hairline-divided `Entity Breakdown`, `0 Leaks Detected` verification card, `SHA-256` Digital Certificate card, and interactive Zero-PII live log search with Ice Teal probe chips. |
| **Settings (`GovControlPage`)** | Global `On / Off` kill-switch card, institution quota progress bars, and runtime `Hybrid \| Live \| Mock` + `BASE_URL` connectivity card. |

---

## 8. Accessibility, Haptics & Visual Trust Standards

- **Contrast Compliance:** Obsidian Ink (`#09131F`) and Carbon Ink (`#0F172A`) on Pure White (`#FFFFFF`) and Cool Pearl (`#F4F7FA`) exceed WCAG AA/AAA contrast ratios for both Latin and Arabic scripts.
- **Overflow & Small-Screen Resilience:** Every horizontal row uses `Expanded`/`Flexible` or `FittedBox` and is verified at a compact `430×932` mobile viewport across English, French, and Arabic RTL with zero `RenderFlex` overflows.
- **Tactile Feedback:** `HapticFeedback.selectionClick()` on navigation/filter/chip taps and `HapticFeedback.lightImpact()` on high-impact security actions (`Protect Document`, `Copy`, `Purge`, `Sign Out`).
- **Zero-PII Visual Cues:** Consistent micro-copy (`Max 10 MB • Local Processing`, `Auto-purge in 15m`, `raw_pii: false`) reinforces privacy-by-design at every user touchpoint.
