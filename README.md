# Mileage Tracker

A private, offline-first fuel and vehicle-cost tracker for Android and the web. Track Petrol and CNG separately, keep trip logs clear, and see full-tank mileage without mixing fuel units.

<p align="center">
  <a href="https://github.com/1SAMAY/Mileage-Tracker-/releases/latest/download/mileage-tracker.apk">
    <img alt="Download the latest Mileage Tracker Android APK" src="https://img.shields.io/badge/Download-Android%20APK-168A5B?style=for-the-badge&logo=android&logoColor=white">
  </a>
</p>

<p align="center"><a href="https://github.com/1SAMAY/Mileage-Tracker-/releases/latest">View all releases</a> · <a href="https://github.com/1SAMAY/Mileage-Tracker-/raw/refs/heads/main/mileage-tracker-source.zip">Download source ZIP</a> · <a href="https://github.com/1SAMAY/Mileage-Tracker-/issues">Report a problem</a></p>

## Features

- **Fuel and mileage tracking:** Log Petrol in litres and CNG in kilograms. Mileage is measured from full fill-up to full fill-up for each fuel.
- **Separate trips:** Give each odometer log its own starting reading and fill-ups.
- **Dual-fuel distance splits:** Record how many kilometres were driven on each fuel when the car uses both.
- **Careful odometer edits:** Edits must stay between neighboring readings. When a change makes a fuel split uncertain, the app marks that stretch unknown instead of guessing.
- **Dashboard and insights:** See the latest mileage, a distance-weighted usual mileage, fuel trends, monthly spending, and tracked distance.
- **Vehicle timeline:** Keep fill-ups, services, and other expenses together.
- **Useful while refuelling:** Quick-add controls, a large-text option, one-hand layout, dark/automatic/light themes, and vibration feedback on supported Android devices.
- **Your car, your data:** Add a car photo, set its profile and service reminders, and export records as CSV.
- **Offline use:** The Android app opens its bundled web app, so core tracking works without an account or internet connection.

## Download and install on Android

1. Tap the **Download Android APK** button above, or open the [latest release](https://github.com/1SAMAY/Mileage-Tracker-/releases/latest) and download `mileage-tracker.apk`.
2. Open the downloaded APK on your Android phone and follow the install prompt. Android may ask you to allow APK installation for the browser or file manager you used.
3. Open **Mileage Tracker** and add your car, starting odometer, and first fill-up.

Only install APKs from this repository's Releases page. Android's sideload warning is expected for apps installed outside Google Play.

### Updating

The published APK is a development-signed personal build. Android accepts an update only when it is signed with the same key as the installed copy. If Android reports a signature conflict, installing the new build requires removing the old app first; **uninstalling can erase that app's local records**, so export a CSV before doing so. The signing key is not part of this repository.

## How mileage is calculated

- A mileage result is recorded only between full fill-ups of the same fuel.
- Petrol results use **km/L**; CNG results use **km/kg**.
- On a dual-fuel trip, the kilometres for each stretch must be split between the fuels. The app does not estimate a split.
- If a deleted fill-up or an odometer edit makes a stretch unreliable, the affected mileage is hidden until a valid full-tank baseline and distance split are available.
- The dashboard's usual mileage is weighted by distance and fuel quantity, rather than averaging each tank equally.

These figures are for personal tracking. Check odometer and pump records when accuracy matters.

## Privacy and data

The app has no account, analytics service, or cloud sync. Trip, fill-up, service, expense, and display-preference data are saved in the app's local browser storage on that device. The web copy and Android app keep separate data. Export a CSV before clearing app/browser storage or uninstalling; uninstalling the Android app may remove its saved records.

## Run the web version

Open `app/assets/index.html` in a modern browser. Browser storage is local to that browser profile. The Android APK uses this same file bundled inside a small Android WebView shell.

## Build from source (Windows)

Requirements:

- JDK 17
- Android SDK Platform 35
- Android SDK Build Tools 36.1.0
- Node.js for the regression checks

Set `JAVA_HOME` and `ANDROID_SDK_ROOT`, then from the repository folder run:

```powershell
node tests/test-mileage.js
.\build-apk.ps1
```

The APK is written to `dist/mileage-tracker.apk`. The build script signs it with the machine's Android **debug** key (kept outside this repository). Do not commit or share a signing keystore. For a stable public release channel, use a properly managed private release key and keep its password outside the repository.

## Source package

Download [`mileage-tracker-source.zip`](https://github.com/1SAMAY/Mileage-Tracker-/raw/refs/heads/main/mileage-tracker-source.zip) for the full source tree. It contains the Android WebView wrapper, web app assets, launcher resources, build script, and regression checks.

## License

No open-source license has been selected for this project. You can download and use the APK, but public visibility of the source does not grant permission to reuse, modify, or redistribute the source. Contact the owner for permission.

## Support

If you find a calculation or installation problem, [open an issue](https://github.com/1SAMAY/Mileage-Tracker-/issues) and include the app version/build, steps to reproduce, and expected versus actual result. Please do not attach private trip data; use a small sample instead.