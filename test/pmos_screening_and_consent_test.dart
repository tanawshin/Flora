import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'package:flora/core/constants/app_constants.dart';
import 'package:flora/core/errors/flora_exceptions.dart';
import 'package:flora/data/database/app_database.dart';
import 'package:flora/data/repositories/period_repository.dart';
import 'package:flora/data/repositories/pmos_repository.dart';
import 'package:flora/data/repositories/prediction_repository.dart';
import 'package:flora/data/repositories/profile_repository.dart';
import 'package:flora/data/repositories/sync_repository.dart';
import 'package:flora/pmos/pmos_models.dart';
import 'package:flora/pmos/pmos_screening_engine.dart';

void main() {
  group('PmosScreeningEngine', () {
    test('Adult pathway: persistent irregular cycles + hirsutism => Multiple Indicators Present',
        () {
      const answers = PmosScreeningAnswers(
        currentAge: 26,
        menarcheAge: 13,
        periodRegularity: PeriodRegularityAnswer.irregular,
        averageCycleLengthDays: 44,
        missedPeriods: TriStateAnswer.yes,
        irregularityPersistent: TriStateAnswer.yes,
        unwantedHair: TriStateAnswer.yes,
        unwantedHairAreas: ['Chin', 'Upper lip'],
        unwantedHairPersistent: TriStateAnswer.yes,
        hairRemovalFrequency: HairRemovalFrequency.weekly,
      );

      final result = PmosScreeningEngine.evaluate(answers);
      expect(result.pathway, ScreeningPathway.adult);
      expect(result.outcome, PmosScreeningOutcome.multipleIndicatorsPresent);
      expect(result.disclaimer, PmosScreeningEngine.screeningDisclaimer);
      expect(result.contributingPatterns.length, 2);
      expect(result.hasVirilizationNotice, isFalse);
    });

    test('Adult pathway: irregular cycles only (no unwanted hair) => Some Indicators Present',
        () {
      const answers = PmosScreeningAnswers(
        currentAge: 28,
        periodRegularity: PeriodRegularityAnswer.irregular,
        longestIntervalDays: 60,
        unwantedHair: TriStateAnswer.no,
      );

      final result = PmosScreeningEngine.evaluate(answers);
      expect(result.pathway, ScreeningPathway.adult);
      expect(result.outcome, PmosScreeningOutcome.someIndicatorsPresent);
    });

    test('Acne alone and scalp hair loss alone NEVER determine hyperandrogenism',
        () {
      const acneOnly = PmosScreeningAnswers(
        currentAge: 25,
        periodRegularity: PeriodRegularityAnswer.regular,
        averageCycleLengthDays: 29,
        unwantedHair: TriStateAnswer.no,
        hasAcne: TriStateAnswer.yes,
        acneSeverity: AcneSeverity.severe,
        acnePersistent: TriStateAnswer.yes,
      );
      final acneResult = PmosScreeningEngine.evaluate(acneOnly);
      expect(acneResult.outcome, PmosScreeningOutcome.fewProminentIndicators);

      const scalpOnly = PmosScreeningAnswers(
        currentAge: 25,
        periodRegularity: PeriodRegularityAnswer.regular,
        averageCycleLengthDays: 28,
        unwantedHair: TriStateAnswer.no,
        scalpHairChanges: TriStateAnswer.yes,
        scalpHairProgressive: TriStateAnswer.yes,
      );
      final scalpResult = PmosScreeningEngine.evaluate(scalpOnly);
      expect(scalpResult.outcome, PmosScreeningOutcome.fewProminentIndicators);
    });

    test('BMI, metabolic history, family history & lifestyle never independently trigger PMOS indicators',
        () {
      const answers = PmosScreeningAnswers(
        currentAge: 30,
        periodRegularity: PeriodRegularityAnswer.regular,
        averageCycleLengthDays: 28,
        unwantedHair: TriStateAnswer.no,
        weightKg: 95,
        heightCm: 162,
        difficultyManagingWeight: TriStateAnswer.yes,
        historyPrediabetesOrDiabetes: TriStateAnswer.yes,
        familyHistoryPmosOrPcos: TriStateAnswer.yes,
        familyPmosRelatives: ['Mother'],
        persistentFatigue: TriStateAnswer.yes,
        anxietyOrLowMood: TriStateAnswer.yes,
        sleepQuality: SleepQualityAnswer.poor,
      );

      expect(answers.computedBmi, isNotNull);
      final result = PmosScreeningEngine.evaluate(answers);
      expect(result.outcome, PmosScreeningOutcome.fewProminentIndicators);
      expect(result.supportingContext, isNotEmpty);
    });

    test('Skipped questions stay missing and are NOT assumed negative', () {
      const answers = PmosScreeningAnswers(
        currentAge: 24,
        periodRegularity: PeriodRegularityAnswer.regular,
        // unwantedHair left null (skipped)
      );

      final result = PmosScreeningEngine.evaluate(answers);
      expect(result.outcome, PmosScreeningOutcome.insufficientInformation);
      expect(
        result.missingInformation,
        contains('Unwanted facial or body hair assessment'),
      );
    });

    test('Adolescent pathway separates early post-menarche variability from adult thresholds',
        () {
      // Less than 1 year post-menarche with irregularity => does not apply adult thresholds
      const veryEarly = PmosScreeningAnswers(
        currentAge: 13,
        menarcheAge: 13,
        periodRegularity: PeriodRegularityAnswer.irregular,
        averageCycleLengthDays: 42,
        unwantedHair: TriStateAnswer.no,
      );
      final earlyRes = PmosScreeningEngine.evaluate(veryEarly);
      expect(earlyRes.pathway, ScreeningPathway.adolescent);
      expect(earlyRes.outcome, PmosScreeningOutcome.insufficientInformation);

      // >= 3 years post-menarche adolescent with persistent irregularity & hirsutism
      const laterAdolescent = PmosScreeningAnswers(
        currentAge: 17,
        menarcheAge: 12,
        periodRegularity: PeriodRegularityAnswer.irregular,
        averageCycleLengthDays: 50,
        irregularityPersistent: TriStateAnswer.yes,
        unwantedHair: TriStateAnswer.yes,
        unwantedHairAreas: ['Chin'],
        unwantedHairPersistent: TriStateAnswer.yes,
      );
      final laterRes = PmosScreeningEngine.evaluate(laterAdolescent);
      expect(laterRes.pathway, ScreeningPathway.adolescent);
      expect(laterRes.outcome, PmosScreeningOutcome.multipleIndicatorsPresent);
    });

    test('Rapid virilization signs raise clinical evaluation notice', () {
      const answers = PmosScreeningAnswers(
        currentAge: 27,
        periodRegularity: PeriodRegularityAnswer.regular,
        unwantedHair: TriStateAnswer.yes,
        suddenRapidHairGrowth: TriStateAnswer.yes,
        voiceDeepeningOrVirilization: TriStateAnswer.yes,
      );

      final result = PmosScreeningEngine.evaluate(answers);
      expect(result.hasVirilizationNotice, isTrue);
      expect(
        result.virilizationMessage,
        PmosScreeningEngine.virilizationEvaluationMessage,
      );
    });
  });

  group('Clinical Info, Research Consent & Schema v3', () {
    test('Clinical info provenance & Research Data Consent default OFF, scope, and withdrawal',
        () async {
      final db = AppDatabase.inMemory();
      final profileRepo = ProfileRepository(db);
      final predRepo = PredictionRepository(db);
      final periodRepo = PeriodRepository(db, profileRepo, predRepo);
      final pmosRepo = PmosRepository(db);

      try {
        await profileRepo.updateProfile(
          displayName: 'Maya',
          email: 'maya@example.com',
        );

        // Create historical period BEFORE consent
        await periodRepo.logDateRange(
          startDate: DateTime(2026, 8, 1),
          endDate: DateTime(2026, 8, 5),
        );

        // Save optional clinical record (including historical PCOS terminology)
        await pmosRepo.saveClinicalRecord(
          priorPmosDiagnosis: TriStateAnswer.yes,
          diagnosisTerminology: 'PCOS (recorded in 2024 clinic note)',
          doctorAssessment: 'Advised lifestyle follow-up',
          sourceType: ClinicalSourceType.clinicianConfirmed,
        );
        final clinicalList = await pmosRepo.getActiveClinicalRecords();
        expect(clinicalList.length, 1);
        expect(
          ClinicalSourceType.fromKey(clinicalList.first.sourceType),
          ClinicalSourceType.clinicianConfirmed,
        );

        // Screening remains completely independent of ClinicalRecords
        final draft = await pmosRepo.createDraftScreening();
        final screeningResult = await pmosRepo.completeScreening(
          draft.id,
          const PmosScreeningAnswers(
            currentAge: 28,
            periodRegularity: PeriodRegularityAnswer.regular,
            averageCycleLengthDays: 28,
            unwantedHair: TriStateAnswer.no,
          ),
        );
        expect(
          screeningResult.outcome,
          PmosScreeningOutcome.fewProminentIndicators,
        );

        // Consent MUST be OFF by default
        final initialConsent = await pmosRepo.getResearchConsent();
        expect(initialConsent.isConsented, isFalse);
        expect(initialConsent.scope, ResearchConsentScope.futureOnly);
        await expectLater(
          pmosRepo.buildDeIdentifiedResearchDataset,
          throwsA(isA<ResearchConsentRequiredException>()),
        );

        // Opt-in with default scope (futureOnly) at futureTimestamp AFTER existing rows
        final futureGrantTime = DateTime.now().toUtc().add(
              const Duration(seconds: 10),
            );
        await pmosRepo.grantResearchConsent(
          scope: ResearchConsentScope.futureOnly,
          timestampOverride: futureGrantTime,
        );

        final activeConsent = await pmosRepo.getResearchConsent();
        expect(activeConsent.isConsented, isTrue);
        expect(activeConsent.consentVersion, AppConstants.researchConsentVersion);
        expect(activeConsent.scope, ResearchConsentScope.futureOnly);

        // Historical records prior to futureGrantTime are excluded under futureOnly
        final futureOnlyDataset = await pmosRepo.buildDeIdentifiedResearchDataset();
        expect(futureOnlyDataset['deIdentified'], isTrue);
        expect((futureOnlyDataset['screenings'] as List), isEmpty);
        expect((futureOnlyDataset['clinicalRecords'] as List), isEmpty);
        expect((futureOnlyDataset['menstrualPeriods'] as List), isEmpty);

        // Explicit opt-in for historical data includes eligible records without name/email
        await pmosRepo.grantResearchConsent(
          scope: ResearchConsentScope.includeHistorical,
          timestampOverride: futureGrantTime.add(const Duration(seconds: 1)),
        );
        final fullDataset = await pmosRepo.buildDeIdentifiedResearchDataset();
        expect((fullDataset['screenings'] as List).length, 1);
        expect((fullDataset['clinicalRecords'] as List).length, 1);
        expect((fullDataset['menstrualPeriods'] as List).length, 1);
        expect(fullDataset.toString(), isNot(contains('maya@example.com')));

        // Withdraw consent: stops research dataset extraction WITHOUT deleting records
        await pmosRepo.withdrawResearchConsent(
          timestampOverride: futureGrantTime.add(const Duration(seconds: 5)),
        );
        final withdrawn = await pmosRepo.getResearchConsent();
        expect(withdrawn.isConsented, isFalse);
        expect(withdrawn.withdrawnAt, isNotNull);

        await expectLater(
          pmosRepo.buildDeIdentifiedResearchDataset,
          throwsA(isA<ResearchConsentRequiredException>()),
        );
        // All user records are still intact!
        expect((await periodRepo.getAllPeriodsWithDays()).length, 1);
        expect((await pmosRepo.getActiveClinicalRecords()).length, 1);
        final allScreenings = await pmosRepo.watchCompletedScreenings().first;
        expect(allScreenings.length, 1);
      } finally {
        await db.close();
      }
    });

    test('Two-device SyncRepository propagates PMOS screenings, clinical records, and research consent',
        () async {
      final dbA = AppDatabase.inMemory();
      final dbB = AppDatabase.inMemory();

      final profileA = ProfileRepository(dbA);
      final predA = PredictionRepository(dbA);
      final syncA = SyncRepository(dbA, profileA, predA);
      final pmosA = PmosRepository(dbA);

      final profileB = ProfileRepository(dbB);
      final predB = PredictionRepository(dbB);
      final syncB = SyncRepository(dbB, profileB, predB);
      final pmosB = PmosRepository(dbB);

      try {
        final draftA = await pmosA.createDraftScreening();
        await pmosA.completeScreening(
          draftA.id,
          const PmosScreeningAnswers(
            currentAge: 29,
            periodRegularity: PeriodRegularityAnswer.irregular,
            unwantedHair: TriStateAnswer.yes,
            unwantedHairPersistent: TriStateAnswer.yes,
          ),
        );
        await pmosA.saveClinicalRecord(
          priorPmosDiagnosis: TriStateAnswer.no,
          sourceType: ClinicalSourceType.medicalReport,
          hormonalTestResults: 'TSH normal',
        );
        await pmosA.saveClinicalAssessment(
          physical: const PmosPhysicalAssessmentData(
            assessedAndrogenExcess: true,
            clinicianNotes: 'Reviewed hirsutism score',
          ),
          ultrasoundExamDate: '2026-12-01',
          ultrasoundMorphologyAssessed: true,
          ultrasoundFindings: 'PCOM morphology noted by specialist',
          amhTestDate: '2026-12-02',
          amhResultValue: '5.4',
          amhUnit: 'ng/mL',
        );
        await pmosA.upsertLabTest(
          testName: 'Total testosterone',
          resultValue: '62',
          unit: 'ng/dL',
          referenceRange: '15-70',
          entrySource: LabEntrySource.fromReport,
        );
        await pmosA.grantResearchConsent(scope: ResearchConsentScope.futureOnly);

        final payload = await syncA.buildBackupPayload();
        expect(payload.schemaVersion, AppConstants.backupSchemaVersion);
        expect(payload.pmosScreenings.length, 1);
        expect(payload.clinicalRecords.length, 1);
        expect(payload.pmosClinicalAssessments.length, 1);
        expect(payload.researchConsentRecords.length, 1);

        await syncB.mergeBackupPayload(payload);

        final syncedScreenings = await pmosB.watchCompletedScreenings().first;
        final syncedClinical = await pmosB.getActiveClinicalRecords();
        final syncedStage2 = await pmosB.getClinicalAssessment();
        final syncedConsent = await pmosB.getResearchConsent();
        expect(syncedScreenings.length, 1);
        expect(syncedClinical.length, 1);
        expect(syncedStage2.physical.assessedAndrogenExcess, isTrue);
        expect(syncedStage2.ultrasoundMorphologyAssessed, isTrue);
        expect(syncedStage2.amhResultValue, '5.4');
        expect(syncedStage2.labTests.length, 1);
        expect(syncedStage2.labTests.first.testName, 'Total testosterone');
        expect(syncedConsent.isConsented, isTrue);

        // Withdraw on A and verify withdrawal propagates to B
        await pmosA.withdrawResearchConsent(
          timestampOverride: DateTime.now().toUtc().add(const Duration(seconds: 2)),
        );
        await syncB.mergeBackupPayload(await syncA.buildBackupPayload());
        expect((await pmosB.getResearchConsent()).isConsented, isFalse);
      } finally {
        await dbA.close();
        await dbB.close();
      }
    });

    test('Database v2 -> v3 migration preserves existing records and initializes v3 tables',
        () async {
      final tempDir = Directory.systemTemp.createTempSync('flora_mig_v3_');
      final dbFile = File('${tempDir.path}/flora_v2.sqlite');

      final rawDb = sqlite.sqlite3.open(dbFile.path);
      rawDb.execute('''
        CREATE TABLE user_profiles (
          id TEXT NOT NULL PRIMARY KEY,
          display_name TEXT,
          email TEXT,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          preferred_cycle_length INTEGER,
          preferred_bleeding_duration INTEGER,
          onboarding_completed INTEGER NOT NULL DEFAULT 0,
          theme_preference TEXT NOT NULL DEFAULT 'light'
        );
        CREATE TABLE menstrual_periods (
          id TEXT NOT NULL PRIMARY KEY,
          start_date TEXT NOT NULL,
          end_date TEXT,
          flow_intensity TEXT,
          notes TEXT,
          entry_method TEXT NOT NULL,
          is_ongoing INTEGER NOT NULL DEFAULT 0,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER
        );
        CREATE TABLE daily_bleeding_records (
          id TEXT NOT NULL PRIMARY KEY,
          period_id TEXT,
          date TEXT NOT NULL,
          flow_intensity TEXT,
          bleeding_status TEXT NOT NULL,
          blood_color TEXT,
          notes TEXT,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER
        );
        CREATE TABLE daily_symptoms (
          id TEXT NOT NULL PRIMARY KEY,
          date TEXT NOT NULL,
          symptom_type TEXT NOT NULL,
          severity INTEGER NOT NULL DEFAULT 3,
          notes TEXT,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER
        );
        CREATE TABLE mood_records (
          id TEXT NOT NULL PRIMARY KEY,
          date TEXT NOT NULL,
          mood TEXT NOT NULL,
          intensity INTEGER NOT NULL DEFAULT 3,
          notes TEXT,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER
        );
        CREATE TABLE daily_notes (
          id TEXT NOT NULL PRIMARY KEY,
          date TEXT NOT NULL,
          content TEXT NOT NULL,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER
        );
        CREATE TABLE prediction_histories (
          id TEXT NOT NULL PRIMARY KEY,
          generated_at INTEGER NOT NULL,
          predicted_next_period_date TEXT,
          predicted_cycle_length INTEGER,
          predicted_bleeding_duration INTEGER,
          earliest_estimated_date TEXT,
          latest_estimated_date TEXT,
          variability TEXT NOT NULL,
          confidence_level TEXT NOT NULL,
          algorithm_version TEXT NOT NULL,
          valid_cycle_count INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE sync_metadata (
          id TEXT NOT NULL PRIMARY KEY,
          device_id TEXT NOT NULL,
          last_successful_sync INTEGER,
          remote_file_id TEXT,
          remote_revision TEXT,
          local_revision INTEGER NOT NULL DEFAULT 0,
          sync_status TEXT NOT NULL,
          updated_at INTEGER NOT NULL
        );
        PRAGMA user_version = 2;
      ''');
      final nowEpoch = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
      rawDb.execute(
        "INSERT INTO menstrual_periods VALUES ('p2', '2026-10-10', '2026-10-14', 'medium', 'v2 note', 'dateRange', 0, $nowEpoch, $nowEpoch, NULL);",
      );
      rawDb.execute(
        "INSERT INTO daily_bleeding_records VALUES ('d2', 'p2', '2026-10-10', 'medium', 'actualBleeding', 'darkRed', NULL, $nowEpoch, $nowEpoch, NULL);",
      );
      rawDb.close();

      final upgradedDb = AppDatabase(NativeDatabase(dbFile));
      try {
        final periodRepo = PeriodRepository(
          upgradedDb,
          ProfileRepository(upgradedDb),
          PredictionRepository(upgradedDb),
        );
        final pmosRepo = PmosRepository(upgradedDb);

        final existingDays = await periodRepo.getAllActiveDailyRecords();
        expect(existingDays.length, 1);
        expect(existingDays.first.bloodColor, 'darkRed');

        // v3 tables work cleanly after upgrade
        expect((await pmosRepo.getResearchConsent()).isConsented, isFalse);
        await pmosRepo.saveClinicalRecord(
          priorPmosDiagnosis: TriStateAnswer.unsure,
          doctorAssessment: 'Migrated clean',
        );
        expect((await pmosRepo.getActiveClinicalRecords()).length, 1);
      } finally {
        await upgradedDb.close();
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      }
    });

    test('Stage 2 Clinical Assessment CRUD, de-identified export inclusion, and v4 -> v5 migration preserve data',
        () async {
      final tempDir = Directory.systemTemp.createTempSync('flora_mig_v5_');
      final dbFile = File('${tempDir.path}/flora_v4.sqlite');
      final rawDb = sqlite.sqlite3.open(dbFile.path);
      rawDb.execute('''
        CREATE TABLE user_profiles (
          id TEXT NOT NULL PRIMARY KEY,
          display_name TEXT,
          email TEXT,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          preferred_cycle_length INTEGER,
          preferred_bleeding_duration INTEGER,
          onboarding_completed INTEGER NOT NULL DEFAULT 0,
          theme_preference TEXT NOT NULL DEFAULT 'light'
        );
        CREATE TABLE menstrual_periods (
          id TEXT NOT NULL PRIMARY KEY,
          start_date TEXT NOT NULL,
          end_date TEXT,
          flow_intensity TEXT,
          notes TEXT,
          entry_method TEXT NOT NULL,
          is_ongoing INTEGER NOT NULL DEFAULT 0,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER
        );
        CREATE TABLE daily_bleeding_records (
          id TEXT NOT NULL PRIMARY KEY,
          period_id TEXT,
          date TEXT NOT NULL,
          flow_intensity TEXT,
          bleeding_status TEXT NOT NULL,
          blood_color TEXT,
          notes TEXT,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER
        );
        CREATE TABLE daily_symptoms (
          id TEXT NOT NULL PRIMARY KEY,
          date TEXT NOT NULL,
          symptom_type TEXT NOT NULL,
          severity INTEGER NOT NULL DEFAULT 3,
          notes TEXT,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER
        );
        CREATE TABLE pmos_screenings (
          id TEXT NOT NULL PRIMARY KEY,
          status TEXT NOT NULL,
          answers_json TEXT NOT NULL,
          result_category TEXT,
          result_summary_json TEXT,
          started_at INTEGER NOT NULL,
          completed_at INTEGER,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER
        );
        CREATE TABLE clinical_records (
          id TEXT NOT NULL PRIMARY KEY,
          prior_pmos_diagnosis TEXT,
          diagnosis_terminology TEXT,
          diagnosis_date TEXT,
          doctor_assessment TEXT,
          ultrasound_findings TEXT,
          hormonal_test_results TEXT,
          metabolic_test_results TEXT,
          medication_history TEXT,
          other_medical_history TEXT,
          source_type TEXT NOT NULL DEFAULT 'userEntered',
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER
        );
        CREATE TABLE research_consent_records (
          id TEXT NOT NULL PRIMARY KEY,
          is_consented INTEGER NOT NULL DEFAULT 0,
          scope TEXT NOT NULL DEFAULT 'futureOnly',
          consent_version TEXT NOT NULL DEFAULT 'pmos-consent-v1.0',
          granted_at INTEGER,
          withdrawn_at INTEGER,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL
        );
        PRAGMA user_version = 4;
      ''');
      final nowEpoch = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
      rawDb.execute(
        "INSERT INTO menstrual_periods VALUES ('p4', '2026-11-01', '2026-11-05', 'medium', 'v4 period', 'dateRange', 0, $nowEpoch, $nowEpoch, NULL);",
      );
      rawDb.execute(
        "INSERT INTO daily_bleeding_records VALUES ('d4', 'p4', '2026-11-01', 'medium', 'actualBleeding', 'brightRed', NULL, $nowEpoch, $nowEpoch, NULL);",
      );
      rawDb.close();

      final upgradedDb = AppDatabase(NativeDatabase(dbFile));
      try {
        final periodRepo = PeriodRepository(
          upgradedDb,
          ProfileRepository(upgradedDb),
          PredictionRepository(upgradedDb),
        );
        final pmosRepo = PmosRepository(upgradedDb);

        final existingDays = await periodRepo.getAllActiveDailyRecords();
        expect(existingDays.length, 1);
        expect(existingDays.first.bloodColor, 'brightRed');

        await pmosRepo.upsertLabTest(
          testName: 'TSH',
          resultValue: '2.1',
          unit: 'mIU/L',
          entrySource: LabEntrySource.fromReport,
        );
        await pmosRepo.saveClinicalAssessment(
          amhResultValue: '4.1',
          amhUnit: 'ng/mL',
        );
        final stage2 = await pmosRepo.getClinicalAssessment();
        expect(stage2.labTests.length, 1);
        expect(stage2.amhResultValue, '4.1');

        // De-identified research export remains blocked until consent is ON
        await expectLater(
          pmosRepo.buildDeIdentifiedResearchDataset(),
          throwsA(isA<ResearchConsentRequiredException>()),
        );
        await pmosRepo.grantResearchConsent(
          scope: ResearchConsentScope.includeHistorical,
        );
        final export = await pmosRepo.buildDeIdentifiedResearchDataset();
        expect((export['clinicalAssessments'] as List).length, 1);
      } finally {
        await upgradedDb.close();
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      }
    });
  });
}
