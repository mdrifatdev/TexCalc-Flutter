# TexCalc

Bilingual (Bangla / English) textile calculator for Android & iOS — 63 calculators across 12 categories, fully offline. Flutter rebuild of [mdrifatdev/TexCalc](https://github.com/mdrifatdev/TexCalc).

## Install

Download the latest APK from [Releases](https://github.com/mdrifatdev/TexCalc-Flutter/releases) and install it on your phone. No Play Store needed.

## What it does

- **63 calculators** — Spinning, Weaving, Knitting, Dyeing, Garments, TTQC, Finishing, Printing, IE, Spinning Prep, Weaving Prep, Converters
- **Count Converter** — Ne, Tex, Denier, Nm, all live and bidirectional
- **AQL Sampling** — ISO 2859-1, sample size + Accept/Reject verdict
- **Live results** — answers update as you type; save to history, share, copy
- **Bangla / English** — switch anytime, saved on device
- **Dark / light theme**, favourites, history, search, share — all offline

## Build it yourself

```bash
git clone https://github.com/mdrifatdev/TexCalc-Flutter.git
cd TexCalc-Flutter
flutter pub get
flutter run            # run on a connected device
flutter analyze        # check
flutter test           # run tests
flutter build apk --release --target-platform android-arm64   # release APK
```

Requires Flutter 3.35+ / Dart 3.9+. Every push to `main` auto-publishes a versioned release (version comes from `pubspec.yaml`).

## Tech

Flutter (Material 3) · Riverpod · go_router · shared_preferences · Sora font bundled offline.

## Author

**Md. Rifat Aslam** ([@mdrifatdev](https://github.com/mdrifatdev)) — Textile Engineer & Programmer
