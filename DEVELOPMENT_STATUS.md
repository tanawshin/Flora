# Flora Development Status

Last Updated: 2026-12-18

## Completed Features

- **Phase 1 — Project Initialization & Design System:**
  - Single shared Flutter codebase targeting Android and Windows (`lib/app.dart`, `lib/main.dart`).
  - Flora Material 3 Warm Lavender (`#E3D1FF`) light theme & Twilight Violet (`#1B1423`) dark theme (`lib/core/theme/flora_theme.dart`), purple-dominant palette (`lib/core/constants/flora_colors.dart`), Nunito typography, and botanical logo artwork (`lib/shared/widgets/flora_botanical_art.dart`).
  - High-contrast centralized `SwitchThemeData` in both light and dark themes ensuring OFF toggles are clearly visible (`lib/core/theme/flora_theme.dart`).
  - Shared non-overlapping vertical confirmation dialog (`FloraDialog` in `lib/shared/widgets/flora_dialogs.dart`) used app-wide, including `Gap Between Bleeding Days`, period overlap/duplicate dialogs, edit/delete confirmations, OAuth setup, and research consent dialogs.
  - Responsive adaptive shell (custom animated `FloraBottomNavBar` in `#E3D1FF` Warm Lavender on mobile, `NavigationRail` on Windows/wide screens) via GoRouter (`lib/shared/widgets/flora_bottom_nav_bar.dart`, `lib/shared/widgets/flora_scaffold.dart`).
- **Phase 2 — Local Database & Repositories:**
  - Drift SQLite schema v3 (`lib/data/database/tables.dart`, `lib/data/database/app_database.dart`) with non-destructive v1 → v2 → v3 migrations preserving all existing user data across 11 tables: `UserProfiles`, `MenstrualPeriods`, `DailyBleedingRecords`, `DailySymptoms`, `MoodRecords`, `DailyNotes`, `PredictionHistories`, `SyncMetadataTable`, `PmosScreenings`, `ClinicalRecords`, and `ResearchConsentRecords`.
  - Timezone- and DST-safe `YYYY-MM-DD` date persistence (`lib/core/utils/date_utils.dart`).
  - Repositories (`profile_repository.dart`, `period_repository.dart`, `tracking_repository.dart`, `prediction_repository.dart`, `sync_repository.dart`, `pmos_repository.dart`).
- **Phase 3 — Menstrual & Blood Colour Tracking + Calendar:**
  - Individual Days entry (Method A) with automatic consecutive-day grouping, duplicate prevention, gap confirmation prompts, spotting separation, and per-day optional `BloodColor` selection (`lib/shared/widgets/blood_color_picker.dart`).
  - Date Range entry (Method B) with automatic daily bleeding generation, optional range blood colour, ongoing-period support, overlap detection, explicit Merge / Edit Existing / Cancel dialogs, and confirmation before overwriting customized daily colours.
  - Interactive monthly `TableCalendar` (`lib/features/calendar/calendar_screen.dart`) displaying recorded daily `BloodColor`, flow intensity, symptoms, moods, and notes with independent per-day editing.
- **Phase 4 — Prediction Engine:**
  - Independent offline `predictNextPeriod` engine (`lib/prediction/`) implementing Weighted Moving Average, variability analysis (sample SD), confidence levels, uncertainty windows, bleeding duration prediction, and cycle phase estimation (untouched by PMOS screening or clinical records).
- **Phase 5 — Virtual PMOS Screening, Optional Clinical Information & Research Data Consent:**
  - Optional `PMOS Screening` module (`lib/pmos/`, `lib/features/pmos/pmos_screening_screen.dart`) accessible from Home without mandatory onboarding or home warnings: introduction screen, 6-step adaptive questionnaire with autosave/resume, pre-filled menstrual history review, optional 9-area mFG self-assessment, automatic BMI calculation, adult vs. adolescent screening pathways, virilization evaluation notice, non-diagnostic outcomes (`Few Prominent Indicators`, `Some Indicators Present`, `Multiple Indicators Present`, `Insufficient Information`), and screening history.
  - Separate, optional `My Clinical Information` section (`lib/features/pmos/clinical_info_screen.dart`) with explicit source provenance badges (`User-entered`, `From medical report`, `Clinician-confirmed`) that never auto-alters Virtual PMOS Screening results.
  - Independent `Research Data Consent` section under `Settings & Privacy` (`lib/features/settings/settings_screen.dart`) with default-OFF consent toggle, full 6-part informed consent notice, consent scope selection (`futureOnly` default vs. explicit `includeHistorical` opt-in), versioned timestamped audit records, accessible consent withdrawal preserving all local records, strict `PmosRepository.buildDeIdentifiedResearchDataset()` consent gate, and cross-device sync via `BackupPayload` v3 (`lib/data/models/backup_payload.dart`).
- **Phase 6 & 7 — Security, Google Account Sign-In, History JSON Import/Export & Reminders:**
  - Plain JSON history export and import without manual encryption/decryption (`exportPlaintextJson`, `importHistoryJson` in `lib/data/services/drive_sync_service.dart`, `lib/features/settings/settings_screen.dart`).
  - Interactive Google Account sign-in + OAuth JSON / Client ID setup dialog (`lib/data/services/auth_service.dart`, `lib/shared/widgets/google_sign_in_dialogs.dart`) alongside optional AES-256-GCM Google Drive `appDataFolder` sync.
  - Daily local reminder notifications scheduled 3, 2, and 1 days before predicted periods (`lib/data/services/notification_service.dart`).
- **Phase 8 — Automated Tests & Releases (`flora_v2.0`):**
  - Comprehensive unit, repository, migration, sync, PMOS screening, clinical record, research consent, reminder, navigation, contrast, dialog layout, widget, and timezone tests (`test/period_tracking_test.dart`, `test/prediction_engine_test.dart`, `test/sync_encryption_timezone_test.dart`, `test/pmos_screening_and_consent_test.dart`, `test/widget_test.dart`).
  - `flutter analyze` — 0 issues.
  - **Android Release APK:** `build/app/outputs/flutter-apk/app-release.apk`.
  - **Windows Release Executable:** `build/windows/x64/runner/Release/flora.exe`.

## Configuration Requirements

- **Google Drive Cloud Sync:** Requires user-provided OAuth Client IDs (no OAuth secrets are hardcoded). App operates fully offline without them.
- **Windows Desktop Release Compilation (`.exe`):** Requires:
  1. Visual Studio 2022 with the "Desktop development with C++" (`VCTools`) and `Microsoft.VisualStudio.Component.VC.ATL` components.
  2. Windows **Developer Mode** enabled (`Settings > System > For developers`) for Flutter plugin symlink support.

## Known Limitations

- **Live Google Drive Sync Verification:** Live Google Drive upload/download against Google servers requires valid OAuth client credentials and interactive sign-in; sync merge, tombstones, plain JSON import/export, and reminder scheduling are verified offline via automated tests.
