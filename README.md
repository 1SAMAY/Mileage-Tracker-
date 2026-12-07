# FuelTrack

Offline fuel, mileage, and vehicle expense tracking for Android.

<p align="center">

**[⬇️ Download the latest Android APK](https://github.com/1SAMAY/Mileage-Tracker-/releases/latest/download/app-release.apk)**

</p>

FuelTrack records fuel fill-ups and calculates consumption from odometer readings. Data is stored locally on the device, so trip recording works offline.

## Features

- Calculates trip distance from start and end odometer readings.
- Tracks petrol, diesel, CNG, LPG, electric, and configurable fuel units.
- Calculates mileage, fuel consumed, running cost, and distance per ₹100.
- Saves trip history and vehicles locally with SQLite.
- Shows dashboard totals and spending analytics.
- Exports trips to CSV and supports a JSON data backup.
- Includes dark and light themes.

## Install on Android

1. Open the download button above on your Android phone.
2. Download and open `app-release.apk`.
3. If Android asks, allow your browser or file manager to install unknown apps.
4. Install FuelTrack.

The APK is a test build signed with the Android debug key. It is intended for trying the app, not publishing to the Play Store.

## Build from source

Install Flutter and Android build tools, then run:

```sh
flutter pub get
flutter test
flutter build apk --release
```

Pushing to `main` runs the Android build workflow. When it succeeds, the workflow updates the APK linked above.

## Project layout

- `lib/models`: fuel calculations, vehicles, and trips
- `lib/data`: SQLite storage and backup
- `lib/screens`: dashboard, calculator, trip history, vehicles, and analytics
- `test`: fuel calculation tests

This repository currently builds the Android app. An iOS Xcode project has not been set up here yet.
