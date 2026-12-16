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
  - Multi-select daily symptoms & 9-mood floral tracker with batch save and daily notes (`lib/features/symptom_tracking/symptom_mood_screen.dart`, `lib/data/repositories/tracking_repository.dart`).
  - Cycle Insights with expandable Cycle Length History chart (defaulting to latest 5 cycles with full expand/scroll), bleeding duration chart, variability stats, and prediction-vs-actual comparisons (`lib/features/cycle_insights/cycle_insights_screen.dart`).
- **Phase 6 & 7 — Security, Google Account Sign-In, History JSON Import/Export & Reminders:**
  - Plain JSON history export and import without manual encryption/decryption (`exportPlaintextJson`, `importHistoryJson` in `lib/data/services/drive_sync_service.dart`, `lib/features/settings/settings_screen.dart`).
  - Interactive Google Account sign-in + OAuth JSON / Client ID setup dialog (`lib/data/services/auth_service.dart`, `lib/shared/widgets/google_sign_in_dialogs.dart`) alongside optional AES-256-GCM Google Drive `appDataFolder` sync.
  - Daily local reminder notifications scheduled 3, 2, and 1 days before predicted periods (`lib/data/services/notification_service.dart`).
- **Phase 8 — Automated Tests & Releases:**
  - Comprehensive unit, repository, sync, reminder, widget, and timezone tests (`test/period_tracking_test.dart`, `test/prediction_engine_test.dart`, `test/sync_encryption_timezone_test.dart`, `test/widget_test.dart`) — 26/26 passing.
  - `flutter analyze` — 0 issues.
  - **Android Release APK:** Built and verified at `build/app/outputs/flutter-apk/app-release.apk` (63.0 MB).
  - **Windows Release Executable:** Built and verified at `build/windows/x64/runner/Release/flora.exe`.

## Configuration Requirements

- **Google Drive Cloud Sync:** Requires user-provided OAuth Client IDs (no OAuth secrets are hardcoded). App operates fully offline without them.
- **Windows Desktop Release Compilation (`.exe`):** Requires:
  1. Visual Studio 2022 with the "Desktop development with C++" (`VCTools`) and `Microsoft.VisualStudio.Component.VC.ATL` components.
  2. Windows **Developer Mode** enabled (`Settings > System > For developers`) for Flutter plugin symlink support.

## Known Limitations

- **Live Google Drive Sync Verification:** Live Google Drive upload/download against Google servers requires valid OAuth client credentials and interactive sign-in; sync merge, tombstones, plain JSON import/export, and reminder scheduling are verified offline via automated tests.
