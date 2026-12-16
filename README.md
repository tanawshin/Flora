# Flora

**Grow with your rhythm.**

Flora is a private, offline-first menstrual health & cycle prediction companion built with Flutter for **Android** and **Windows Desktop**.

## Key Features

- **Flexible Menstrual History Entry:** Log periods **one day at a time (Individual Days)** with optional flow intensity, or as a **complete Date Range** and adjust day-by-day flow directly on the Calendar. Consecutive individual days automatically group into one menstrual episode, and both methods produce identical prediction inputs.
- **Period Arrival Reminders:** Schedules daily notifications for 3 days before your predicted period (`"Your period will arrive after {number} days."`).
- **Duplicate, Gap & Overlap Protection:** Prevents duplicate entries, detects overlapping date ranges with explicit **Merge / Edit Existing / Cancel** choices, distinguishes **spotting** from actual menstrual bleeding, supports **ongoing periods**, and never fabricates unlogged dates.
- **On-Device Prediction Engine:** Offline Weighted Moving Average over the most recent 6 valid cycle intervals (`[0.05, 0.10, 0.15, 0.20, 0.22, 0.28]`), sample standard deviation variability classification, estimated prediction windows, bleeding duration prediction, and prediction history tracking.
- **Daily Symptoms, Mood & Notes:** Multi-symptom tracking with severity ratings, 9 floral-themed mood options, and private daily notes.
- **Cycle Insights & Calendar:** Interactive monthly calendar with day-by-day flow controls, cycle length & bleeding duration charts, and prediction-vs-actual comparisons.
- **Local-First History Export/Import & Optional Drive Sync:** Drift/SQLite local persistence on Android and Windows (`sqlite3` FFI), plain JSON history export & import in Settings, and optional Google Drive `appDataFolder` sync.

## Setup & Configuration

### Prerequisites
- Flutter SDK (`3.50.3` / Dart `3.14.3` or newer)
- Android SDK (API 35/36) and JDK 17/21 for Android builds
- Visual Studio 2022 with **Desktop development with C++** (`VCTools`) for Windows Desktop builds

### Install Dependencies & Generate Code
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

### Optional Google Drive Sync Configuration
Flora works completely offline without Google sign-in. No OAuth secrets are hardcoded in the repository.

- **Android (`google_sign_in`):** Configure an Android OAuth 2.0 client ID in Google Cloud Console matching `com.flora.flora` and your signing SHA-1. Optionally pass `--dart-define=FLORA_ANDROID_SERVER_CLIENT_ID=...`.
- **Windows Desktop (OAuth 2.0 Loopback + PKCE):** Create a Desktop OAuth 2.0 Client ID in Google Cloud Console with the `https://www.googleapis.com/auth/drive.appdata` scope. Pass it via:
  ```bash
  flutter run -d windows --dart-define=FLORA_WINDOWS_OAUTH_CLIENT_ID=your-client-id.apps.googleusercontent.com
  ```
  Or enter it inside **Settings > OAuth Client ID**.

## Testing & Verification

```bash
flutter analyze
flutter test -r expanded
```

## Building Releases

### Android APK
```bash
flutter build apk --release
```

### Windows Desktop
```bash
flutter build windows --release
```

## Privacy & Medical Disclaimer

All health records live locally in an on-device SQLite database. Flora includes zero advertising or analytics SDKs. Optional cloud backups are encrypted on-device using AES-256-GCM before upload to Google Drive's hidden `appDataFolder`. Flora is a personal tracking companion and is not a certified medical device.
