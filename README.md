# 🧵 TexCalc — Flutter

**Next-Gen Industry Standard Calculator for Textile Engineers — now as a native Android & iOS app.**

TexCalc is a bilingual (Bangla / English) textile engineering calculator with 20+ working calculators across 7 sections. This is the Flutter rebuild of the original React web app ([mdrifatdev/TexCalc](https://github.com/mdrifatdev/TexCalc)) — one codebase, installable on Android and iOS, fast and fully offline.

![Status](https://img.shields.io/badge/Status-Working_Build-green)
![Version](https://img.shields.io/badge/Version-1.0.0-blue)
![Tech Stack](https://img.shields.io/badge/Tech-Flutter_%7C_Dart_%7C_Riverpod-blue)

## ✨ Features

- **20+ working calculators** — every formula ported 1:1 from the React app (`src/utils/formulas.js`), verified by unit tests
- **Bidirectional Count Converter** — type in Ne, Tex, Denier or Nm, the other three update live
- **AQL Sampling (ISO 2859-1)** — lot size + AQL level + inspection level (G1/G2/G3) → sample size, Accept/Reject, Pass/Fail verdict
- **Unit Converter** — length, weight, temperature
- **Bilingual** — Bangla (default) / English toggle, persisted
- **Dark / Light theme** — persisted, accent `#f59e0b`
- **Favourites** — star any calculator, shown on Home
- **History** — last 10 calculations, persisted, tap to reopen
- **Search** — bilingual search across all calculators
- **Fully offline** — all calculations run on-device, no server needed

## 🧮 Calculators

| Category | Working calculators |
|---|---|
| Spinning | Count Conversion, Twist (TPI & TF), Strength (RKM & CSP), Production & Hank, Draft / Blend / Waste |
| Weaving | GSM & Cover Factor, Warp / Weft & Dimensions, Efficiency & Production |
| Knitting | GSM & Stitch Length, Production & Consumption, Single Jersey Production, Fabric Properties |
| Dyeing | Liquor Ratio & Salt, Chemical Dosing, Recipe Scaling & Batch |
| Garments | Line & Operator Efficiency, Fabric Consumption & Marker, Targets / Cost / WIP |
| TTQC | AQL Sampling, Defect Metrics (DHU, Weighted DHU), Quality Metrics (DPMO, FPY, CpK), Fabric Tests (4-Point, Shrinkage) |
| Converter | Unit Converter (length, weight, temperature) + Count Converter |

## 🛠️ Tech Stack

| Layer | Choice |
|---|---|
| Language | Dart |
| Framework | Flutter (Material 3) |
| State | Riverpod (`flutter_riverpod`) — theme, locale, favourites, history |
| Navigation | go_router |
| Storage | shared_preferences (keys match the web app: `texcalc-theme`, `texcalc-lang`, `texcalc-history`, `texcalc-favorites`) |
| Fonts | Sora via google_fonts |
| Localisation | `flutter_localizations` + built-in Bangla/English string tables (`lib/core/localization.dart`) |

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel, 3.24+)
- Android Studio (for Android) / Xcode on macOS (for iOS)
- Dart 3.5+

### Run

```bash
git clone https://github.com/mdrifatdev/TexCalc-Flutter.git
cd TexCalc-Flutter
flutter pub get
flutter run
```

### Analyse & test

```bash
flutter analyze
flutter test
```

### Build

```bash
flutter build apk --debug     # Android APK (debug)
flutter build apk --release   # Android APK (release)
flutter build appbundle       # Play Store bundle (AAB)
flutter build ipa             # iOS (macOS + Xcode only)
```

## 📁 Project Structure

```
lib/
├── main.dart                  # App entry, GoRouter, providers, theme/locale setup
├── core/
│   ├── formulas.dart          # All formulas, ported 1:1 from formulas.js
│   ├── aql.dart               # AQL tables (ISO 2859-1) + getAqlResult()
│   ├── calculators.dart       # Calculator registry (ids, names, inputs, compute)
│   ├── localization.dart      # Bangla/English strings
│   └── providers.dart         # Riverpod: theme, locale, favourites, history
├── pages/
│   ├── home_page.dart         # Hero, search, categories, favourites, history
│   ├── category_page.dart     # Calculator list per category
│   └── calculator_page.dart   # Generic calculator + Count/AQL/Unit special pages
└── widgets/
    └── widgets.dart           # InputField, ResultCard, FormulaBox
test/
└── formulas_test.dart         # Unit tests for the ported formulas & AQL
```

## 🔁 Porting Notes (React → Flutter)

- **Formulas:** every function in `src/utils/formulas.js` was ported with identical constants and math, including the AQL tables in `getAQLResult()`. `test/formulas_test.dart` pins the key values (e.g. Ne 30 → Tex 19.68, lot 1000 / AQL 2.5 / G2 → sample 80, Ac 5, Re 6).
- **Calculator registry:** `src/utils/calculators.js` (`ALL_CALCULATORS`) became `lib/core/calculators.dart`. The React app's tab groups became individual calculators so each one is directly searchable and favouritable.
- **State:** React Contexts (`ThemeContext`, `LangContext`, `AppContext`) became Riverpod notifiers; `localStorage` became `shared_preferences` with the same keys.
- **Routing:** React Router `HashRouter` became `go_router` (`/`, `/category/:id`, `/calc/:id`).
- **UI:** Tailwind Glassmorphism styling became Material 3 cards with the same amber accent (`#f59e0b`) and Sora font.

## 👨‍💻 Author

**Md. Rifat Aslam (@mdrifatdev)** — *Textile Engineer & Programmer*

---

*Built to make complex textile calculations fast, accurate, and visually stunning — now in your pocket.*
