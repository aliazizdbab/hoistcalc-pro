# HoistCalc Pro (حاسبة ونش الحفر والترفل)

An **offline-first, industrial-grade Android application** built with Flutter for oilfield drillers and rig engineers. HoistCalc Pro calculates **Traveling Block elevation per Drawworks drum revolution** across multiple spooling layers, verifies **Drum-to-Rope ($D/d$) ratios**, simulates **Stand / Target Travel** wrap-by-wrap, and exports **Engineering PDF Sheets** with zero internet dependency.

## Key Features
- **High-Precision Math Engine:**
  - Auto-synced Bare Drum Circumference (`ft`/`m`) and Bare Drum Diameter (`in`/`mm`) via $D_{bare} = C_{bare}/\pi$.
  - Quick-select standard oilfield drilling line diameters (`1"` to `1 3/4"`) + custom (`in`/`mm`).
  - Reeving calculator supporting both **Lines Strung ($N$)** (`6–16`) and **Traveling Block Sheaves** ($N = 2 \times \text{Sheaves}$).
  - **Lebus / Helical Nested** ($\sqrt{3} \times d$) and **Smooth / Non-Nested** ($2 \times d$) spooling models.
  - **Drum-to-Rope ($D/d$) Ratio** indicator: Green ($\ge 20$), Amber ($16 \le R < 20$), Red ($< 16$).
- **Multi-Layer Breakdown Table (Layers 1–6):** Pitch diameter, fast line per wrap, block rise (`ft`, `in`, `cm`), and upper-layer speed gain vs Layer 1.
- **Interactive 2D Drum Cross-Section:** Live vector cross-section showing bare drum and stacked wire layers (including staggered Lebus nesting).
- **Stand / Target Travel Simulator:** Wrap-by-wrap spooling simulation outputting exact drum revolutions, start/end layers, and total fast line pulled.
- **Offline Rig Presets Manager:** Save, load, and delete rig configurations locally (pre-loaded with sample rigs).
- **Export & Share:** 100% offline **Engineering PDF Sheet** generation and formatted text sharing.
- **Bilingual (Arabic RTL & English LTR):** Instant toggle with accurate oilfield terminology.
- **Industrial Dark Mode:** High-contrast charcoal (`#0F1419`), engineering cyan (`#06B6D4`), and safety amber (`#F59E0B`) with monospaced tabular readouts.

## Verification & CI/CD
- Unit tests verify exact benchmark formulas (e.g., `8 ft` bare drum, `1.5"` wire, `10` lines, Lebus → Layer 1 = `0.839 ft`, Layer 2 = `0.907 ft`, Layer 3 = `0.975 ft`, Layer 4 = `1.043 ft`).
- Automated GitHub Actions workflow (`.github/workflows/build-apk.yml`) runs `flutter analyze`, `flutter test`, builds the release `.apk`, and uploads it as a downloadable artifact on every push to `main`.

## Local Development
```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```
