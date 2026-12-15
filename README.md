**English** | [Русский](README.ru.md)

# DoItVac

A minimal goal progress tracker for Android, built with Flutter. Add a goal, log what you did today, see how it adds up.

No accounts, no backend, no ads. All data stays on the device.

<p align="center">
  <img src="docs/screenshots/home.png" width="200" alt="Goal list">
  <img src="docs/screenshots/goal.png" width="200" alt="Goal progress and daily history">
  <img src="docs/screenshots/edit.png" width="200" alt="Goal settings">
  <img src="docs/screenshots/light.png" width="200" alt="Light theme">
</p>

## Features

- Goals in pages, km, hours or your own unit, with or without a finish line
- Today, last 7 days and daily average
- Projected finish date, and how much you need per day to make a deadline
- Starting value for goals you began before installing the app
- Day-by-day history grid; tap any day to edit or backfill it
- Daily reminder at a time you choose
- A color per goal: presets or any custom color
- Dark, light, system or custom theme

## Stack

| | |
|---|---|
| UI | Flutter |
| State | Riverpod |
| Database | drift (SQLite) |
| Reminders | flutter_local_notifications |
| Preferences | shared_preferences |

## Getting started

Requires Flutter 3.50+ and the Android SDK.

```bash
git clone https://github.com/kais-blkc/doitvac.git
cd doitvac
flutter pub get
flutter run
```

Release build:

```bash
# universal APK, ~62 MB
flutter build apk --release

# arm64 only (most modern phones), ~22 MB
flutter build apk --release --target-platform android-arm64
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. Release builds are currently signed with the debug key; set up your own signing config before publishing.

## Project structure

```
lib/
├── main.dart          entry point
├── theme.dart         palettes and text styles
├── data/              drift tables and queries
├── logic/             stats, units, providers, settings
├── services/          reminders
└── screens/           screens and widgets
```

## Development

```bash
flutter test                  # run tests
dart run build_runner build   # regenerate code after changing the DB schema
```
