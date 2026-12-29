# Flora Development Status

Last Updated: 2026-12-19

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
  - Interactive monthly `TableCalendar` (`lib/features/calendar/calendar_screen.dart`) displaying read-only recorded daily `BloodColor`, flow intensity, symptoms, moods, and notes alongside a balanced 3-card quick-action bar (`Ovulation & Fertility`, `Log Symptoms`, `Log Mood or Note`) directly beneath the calendar; blood flow and blood colour editing live exclusively in `LogPeriodScreen` (`Log` tab).
- **Phase 4 — Prediction Engine:**
  - Independent offline `predictNextPeriod` engine (`lib/prediction/`) implementing Weighted Moving Average, variability analysis (sample SD), confidence levels, uncertainty windows, bleeding duration prediction, and cycle phase estimation (untouched by PMOS screening or clinical records).
- **Phase 5 — PMOS Assessment Support, Pink Theme & Research Data Consent (`flora_v2.2`):**
  - Independent **PMOS Pink** light (`#FFF1F5`) & dark (`#1D171D`) Material 3 theme (`lib/pmos/pmos_theme_config.dart`, `PmosThemeScope`) isolated exclusively to `PmosScreeningScreen`, `ClinicalAssessmentScreen`, and `ClinicalInfoScreen` without affecting Flora Warm Lavender/Twilight Violet or Pregnancy Assessment Sage & Ivory.
  - **Stage 1 (Preliminary Symptom Assessment):** optional `PMOS Assessment` module (`lib/pmos/`, `lib/features/pmos/pmos_screening_screen.dart`) accessible from Home without mandatory onboarding or home warnings: introduction screen, 6-step adaptive questionnaire with autosave/resume, pre-filled menstrual history review, optional 9-area mFG self-assessment, automatic BMI calculation, adult vs. adolescent pathways, virilization evaluation notice, non-diagnostic outcomes (`Limited Indicators Reported`, `Some Indicators Reported`, `Relevant Symptoms Reported`, `Insufficient Information`), and assessment history.
  - **Stage 2 (Clinical Assessment & Medical Evidence):** dedicated `/pmos/clinical-assessment` screen (`lib/features/pmos/clinical_assessment_screen.dart`) plus Drift table `PmosClinicalAssessments` (`schemaVersion = 5`, `BackupPayload` v5): physical clinical assessment flags, hormone/metabolic lab tests CRUD (`Total testosterone`, `Free testosterone`, `SHBG`, `Free androgen index`, `TSH`, `Prolactin`, `17-hydroxyprogesterone`, `FSH`, `Other`), pelvic ultrasound morphology/findings, and AMH records with non-diagnostic safeguards and adolescent PCOM/AMH protections.
  - Explicit **Clinical Information Status** indicators (`Symptoms Reported`, `Tests Recorded`, `Clinical Evaluation Recorded`, `Previous Diagnosis Recorded`, `Diagnosis Not Established in Flora`) distinguishing user-reported symptoms from healthcare-recorded tests/evaluations without ever confirming PMOS.
  - Separate, optional `My Clinical Information` section (`lib/features/pmos/clinical_info_screen.dart`) with source provenance badges (`User-entered`, `From medical report`, `Clinician-confirmed`) that never auto-alters Stage 1 symptom results.
  - Independent `Research Data Consent` section under `Settings & Privacy` (`lib/features/settings/settings_screen.dart`) with default-OFF consent toggle, full 6-part informed consent notice, consent scope selection (`futureOnly` default vs. explicit `includeHistorical` opt-in), versioned timestamped audit records, accessible consent withdrawal preserving all local records, and strict `PmosRepository.buildDeIdentifiedResearchDataset()` consent gate.
- **Phase 6 — Virtual Pregnancy Assessment & Independent Sage & Ivory Theme (`flora_v2.1` → `v2.3`):**
  - Completely independent **Sage & Ivory** light/dark palette and Material 3 theme (`lib/pregnancy/pregnancy_theme_config.dart`) isolated to the Pregnancy Assessment module without leaking into Flora purple or PMOS.
  - Pregnancy Control navbar (`PregnancyBottomNavBar` / `PregnancyShellScaffold`) shares Flora's exact `FloraSlidingPillNavBar` moving-pill animation mechanics (`280ms`, `Curves.easeOutCubic`, `AnimatedPositioned`, `AnimatedScale`, `AnimatedDefaultTextStyle`) across a persistent `ShellRoute`, while strictly preserving its independent **Sage & Ivory** light/dark palette.
  - All 7 dedicated module pages (`lib/features/pregnancy/`): `PregnancyAssessmentPage`, `IntercourseTrackerPage`, `IntercourseEntryPage`, `ContraceptionEntryPage`, `PregnancyResultsPage`, `PregnancyTestTrackerPage`, and `PregnancyAssessmentHistoryPage`.
  - Deterministic rule-based clinical decision-support engine (`lib/pregnancy/pregnancy_models.dart`, `pregnancy_risk_rules.dart`, `pregnancy_test_scheduler.dart`, `pregnancy_assessment_service.dart`).
- **Phase 7 — Ovulation & Fertility Tracking & Independent Peach & Terracotta Theme (`flora_v2.3` → `v2.4`):**
  - Preserves Flora's existing menstrual tracking and `lib/prediction/` period prediction algorithm completely untouched.
  - Independent **Peach & Terracotta** light (`#FFF7F0`) & dark (`#211A19`) Material 3 theme (`lib/fertility/fertility_theme_config.dart`, `FertilityColors`, `FertilityThemeConfig`, `FertilityThemeScope`) plus scoped `FertilityCard`, `FertilityDialog`, `FertilityBottomNavBar` (`Overview`, `Log`, `Phases`, `History` using `FloraSlidingPillNavBar`), `showFertilityDatePicker`, and `showFertilityTimePicker` without leaking into Flora purple, PMOS pink, or Pregnancy Sage & Ivory.
  - Adds **Ovulation & Fertility** under **Reproductive Health** (`lib/features/fertility/ovulation_fertility_screen.dart`), linked from Home (`DashboardScreen`) and `Cycle Calendar` (`CalendarScreen`).
  - Scientifically grounded `FertilityEstimator` (`lib/fertility/fertility_estimator.dart`, `fertility_models.dart`): individualized cycle-length estimation (never hardcodes Cycle Day 14), cycle variability/uncertainty windows, separate **retrospective possible ovulation** via 3-over-6 BBT thermal shift + peak mucus/LH test (never from 1 isolated BBT spike), explicit non-contraception and non-confirmation disclaimers, and empty states when cycle history is insufficient.
  - Full offline-first CRUD (`FertilityRepository`, Drift SQLite schema v6 `FertilityObservations`, `BackupPayload` v6 & `SyncRepository` step 17) for BBT (°C / °F + time), cervical mucus (`Dry`, `Sticky`, `Creamy`, `Watery`, `Egg-White`, `Custom`), optional LH test results, ovulation symptoms, and notes.
  - Calendar indicators (`CalendarScreen`) integrate Peach & Terracotta visual treatments for predicted ovulation, fertile window, follicular phase, luteal phase, BBT readings, cervical mucus observations, and LH test results without any green colors or changes to existing period indicators.
- **Phase 8 — Calendar Tab Reorganization & Homepage Feature Icon Theme (`flora_v2.5`):**
  - Kept blood flow intensity and `BloodColor` logging controls exclusively in `LogPeriodScreen` (`Log` tab), removing duplicate flow chips and colour pickers from `CalendarScreen` while preserving stored records and read-only Calendar display (`BloodColorBadge`).
  - Added an equal-width, equal-height, top-aligned 3-card quick-action row directly beneath the calendar (`Ovulation & Fertility`, `Log Symptoms`, `Log Mood or Note`) with section-targeted `/track` routing (`TrackSection.symptoms` / `TrackSection.mood`).
  - Styled Homepage (`DashboardScreen`) `PMOS Assessment` and `Pregnancy Assessment` circular icon badges (`radius: 20`, `size: 22`) with muted pastel pink (`PmosColors.lightBorder` / `darkUnselectedState`) and muted pastel green (`PregnancyColors.lightBorder` / `darkBorder`) fills matching `Ovulation & Fertility`'s subtle treatment, with pink (`PmosColors.lightAccessibleButtonPink` / `darkPrimaryAccent`) and green (`PregnancyColors.lightDarkAccent` / `darkPrimaryAccent`) icons (`flora_v2.5.1`).
- **Phase 9 — Smart Cycle Tracking, Calendar Quick Logging, Personalised Insights & About Flora (`flora_v2.6`):**
  - Added `CalendarQuickLogSheet` (`lib/features/calendar/widgets/calendar_quick_log_sheet.dart`) opening directly when tapping today or any past calendar date (`"Logging for <Date>"`) with one-tap Menstruation, multi-select Symptoms (+ custom Other), multi-select Mood, and Additional Notes, pre-populated on reopen with single-tap `Save` and `Clear Day`.
  - Enforced strict future-date logging restrictions in both UI (`CalendarScreen` subtle notice + disabled future actions) and repositories (`PeriodRepository`, `TrackingRepository`, `FertilityRepository` throwing `FutureDateNotAllowedException`).
  - Added deterministic, non-diagnostic `PersonalizedInsightsEngine` (`lib/insights/personalized_insights_engine.dart`) and `personalizedInsightsProvider`, surfaced alongside **Ovulation & Fertility Snapshot** and **Recently Recorded Symptoms** on `DashboardScreen`.
  - Replaced `Privacy & About Flora` with **About Flora** and the exact required `About Flora & Your Privacy` text in `SettingsScreen`.
- **Phase 10 — Interactive Dynamic Menstrual Cycle Dial (`flora_v2.7`):**
  - Replaced the conventional Homepage cycle-day status in `DashboardScreen` with `MenstrualCycleDial` (`lib/features/dashboard/widgets/menstrual_cycle_dial.dart`) powered by `CycleDialCalculator` consuming Flora's untouched `PredictionEngine` and `FertilityEstimator` outputs.
  - Dynamically adapts circumference, tick marks, day-number spacing, and 4 phase segments (Menstrual, Follicular, Ovulation in Peach & Terracotta `FertilityColors`, Luteal) to any user cycle length (24d, 28d, 32d, 35d, etc.) with smooth animated glowing current-day indicator, interactive phase explanation chips, and explicit uncertainty/insufficient-data handling.
- **Phase 11 — Supabase Consent-Based Research Data Collection (`flora_v3.0`):**
  - Added Supabase PostgreSQL research schema & strict Row Level Security (`supabase/migrations/20261229000001_flora_research_schema.sql`) with pseudonymized participants, independent `PERIOD` / `PMOS` / `PREGNANCY` consents, append-only consent audit log, category-isolated tables, and metadata-only sync logs.
  - Added 6 authenticated Supabase Edge Functions (`supabase/functions/`) enforcing JWT auth, server-side consent & historical scope checks, field whitelisting, idempotency, withdrawal, and category deletion.
  - Added centralized Flutter `ResearchContributionService` (`lib/research/`), extended Settings with independent **Period / Menstrual Tracking Research Consent** (all 3 categories default OFF, separate from Google Drive backup), and documented deployment in `docs/SUPABASE_RESEARCH_DEPLOYMENT.md`.
- **Phase 12 — Automated Tests & Releases:**
  - Comprehensive unit, repository, migration (`v1->v2->v3->v4->v5->v6`), sync, PMOS Stage 1 & Stage 2 assessment, Pregnancy Assessment (all 20 scenarios), Pregnancy sliding-pill navbar animation, Ovulation & Fertility estimator/CRUD/UI, dialog layout, contrast, widget, and timezone tests.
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
