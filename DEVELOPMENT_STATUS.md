# Flora Development Status

Last Updated: 2026-12-16

## Completed Features

- **Phase 1 — Project Initialization & Design System:**
  - Single shared Flutter codebase targeting Android and Windows (`lib/app.dart`, `lib/main.dart`).
  - Flora Material 3 theme (`lib/core/theme/flora_theme.dart`), purple-dominant color palette (`lib/core/constants/flora_colors.dart`), Nunito typography, and custom-painted botanical artwork (`lib/shared/widgets/flora_botanical_art.dart`).
  - Responsive adaptive shell (`NavigationBar` on mobile, `NavigationRail` on Windows/wide screens) via GoRouter (`lib/shared/widgets/flora_scaffold.dart`).
- **Phase 2 — Local Database & Repositories:**
  - Drift SQLite schema (`lib/data/database/tables.dart`, `lib/data/database/app_database.dart`) with 8 tables: `UserProfiles`, `MenstrualPeriods`, `DailyBleedingRecords`, `DailySymptoms`, `MoodRecords`, `DailyNotes`, `PredictionHistories`, `SyncMetadataTable`.
  - Timezone- and DST-safe `YYYY-MM-DD` date persistence (`lib/core/utils/date_utils.dart`).
  - Repositories (`profile_repository.dart`, `period_repository.dart`, `tracking_repository.dart`, `prediction_repository.dart`, `sync_repository.dart`).
- **Phase 3 — Menstrual Tracking & Calendar:**
  - Individual Days entry (Method A) with automatic consecutive-day grouping, duplicate prevention, gap confirmation prompts, and spotting separation.
  - Date Range entry (Method B) with automatic daily bleeding generation, ongoing-period support, overlap detection, and explicit Merge / Edit Existing / Cancel dialogs.
  - Interactive monthly `TableCalendar` (`lib/features/calendar/calendar_screen.dart`) with period, predicted, spotting, today, and symptom/mood indicators.
- **Phase 4 — Prediction Engine:**
  - Independent offline `predictNextPeriod` engine (`lib/prediction/`) implementing Weighted Moving Average, variability analysis (sample SD), confidence levels, uncertainty windows, bleeding duration prediction, and cycle phase estimation.
- **Phase 5 — Onboarding, Dashboard, Trackers & Insights:**
  - Welcome & onboarding flow with multi-period Historical Data Import (both Individual Days and Date Ranges) (`lib/features/onboarding/onboarding_screen.dart`).
  - Home Dashboard with flower-themed prediction card and honest empty states (`lib/features/dashboard/dashboard_screen.dart`).
  - Multi-symptom, 9-mood floral tracker, and daily notes (`lib/features/symptom_tracking/symptom_mood_screen.dart`).
  - Cycle Insights with `fl_chart` cycle length & bleeding duration charts, variability stats, and prediction-vs-actual comparisons (`lib/features/cycle_insights/cycle_insights_screen.dart`).
- **Phase 6 & 7 — Security, Encryption & Google Drive Sync:**
  - AES-256-GCM encryption with unique nonces, authentication tag verification, and PBKDF2-HMAC-SHA256 recovery passphrases (`lib/core/security/encryption_service.dart`).
  - Platform-aware secure storage (`lib/core/security/secure_storage_service.dart`).
  - Android (`google_sign_in`) and Windows (loopback PKCE OAuth 2.0) authentication (`lib/data/services/auth_service.dart`) and Drive v3 `appDataFolder` sync (`lib/data/services/drive_sync_service.dart`).
  - Manual encrypted backup/restore, JSON export, and full local deletion (`lib/features/settings/settings_screen.dart`).
- **Phase 8 — Automated Tests & Releases:**
  - Comprehensive unit, repository, sync, encryption, timezone, and widget tests (`test/period_tracking_test.dart`, `test/prediction_engine_test.dart`, `test/sync_encryption_timezone_test.dart`, `test/widget_test.dart`) — 21/21 passing.
  - `flutter analyze` — 0 issues.
  - **Android Release APK:** Built and verified at `build/app/outputs/flutter-apk/app-release.apk` (62.2 MB).

## Configuration Requirements

- **Google Drive Cloud Sync:** Requires user-provided OAuth Client IDs (no OAuth secrets are hardcoded). App operates fully offline without them.
- **Windows Desktop Release Compilation (`.exe`):** Requires:
  1. Visual Studio 2022 with the "Desktop development with C++" (`VCTools`) workload installed from an elevated Administrator session.
  2. Windows **Developer Mode** enabled (`Settings > System > For developers`) for Flutter plugin symlink support.

## Known Limitations

- **Windows `.exe` Build Blocked in Non-Elevated Session:** Installing Visual Studio 2022 Build Tools failed with `winget` exit code `1602` (`ERROR_INSTALL_USEREXIT`) and `Start-Process -Verb RunAs` returned `The request is not supported` because this environment runs without Administrator UAC elevation, and Windows Developer Mode is disabled. Once Visual Studio 2022 Build Tools (`VCTools`) and Developer Mode are enabled on the machine, run `flutter build windows --release` to generate `build\windows\x64\runner\Release\flora.exe`.
- **Live Google Drive Sync Verification:** Live Google Drive upload/download against Google servers requires valid OAuth client credentials and interactive sign-in; sync merge, tombstones, and AES-256-GCM encryption are verified offline via automated tests.
