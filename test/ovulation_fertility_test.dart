import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'package:flora/core/constants/app_constants.dart';
import 'package:flora/data/database/app_database.dart';
import 'package:flora/data/models/period_with_days.dart';
import 'package:flora/data/repositories/fertility_repository.dart';
import 'package:flora/data/repositories/period_repository.dart';
import 'package:flora/data/repositories/prediction_repository.dart';
import 'package:flora/data/repositories/profile_repository.dart';
import 'package:flora/data/repositories/sync_repository.dart';
import 'package:flora/fertility/fertility_estimator.dart';
import 'package:flora/fertility/fertility_models.dart';
import 'package:flora/prediction/prediction_engine.dart';

PeriodWithDays _makePeriod(String id, DateTime start, {int durationDays = 5}) {
  final now = DateTime.utc(2026, 12, 1);
  final end = start.add(Duration(days: durationDays - 1));
  return PeriodWithDays(
    period: MenstrualPeriod(
      id: id,
      startDate:
          '${start.year}-${start.month.toString().padLeft(2, '0')}-${start.day.toString().padLeft(2, '0')}',
      endDate:
          '${end.year}-${end.month.toString().padLeft(2, '0')}-${end.day.toString().padLeft(2, '0')}',
      flowIntensity: 'medium',
      notes: null,
      entryMethod: 'dateRange',
      isOngoing: false,
      createdAt: now,
      updatedAt: now,
      deletedAt: null,
    ),
    days: const [],
  );
}

FertilityObservationModel _obs(
  DateTime date, {
  double? bbt,
  BbtUnit unit = BbtUnit.celsius,
  CervicalMucusType? mucus,
  OvulationTestResult? lh,
}) {
  final now = DateTime.utc(2026, 12, 1);
  return FertilityObservationModel(
    id: 'obs_${date.toIso8601String()}',
    date: date,
    bbtValue: bbt,
    bbtUnit: unit,
    cervicalMucus: mucus,
    ovulationTestResult: lh,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('FertilityEstimator — Scientific & Non-Diagnostic Safeguards', () {
    test('Empty state when menstrual records are missing never fabricates ovulation dates', () {
      final prediction = PredictionEngine.predictNextPeriod(const []);
      final estimate = FertilityEstimator.estimate(
        periods: const [],
        prediction: prediction,
        observations: const [],
        todayOverride: DateTime(2026, 12, 10),
      );

      expect(estimate.insufficientData, isTrue);
      expect(estimate.currentPhase, ReproductivePhase.insufficient);
      expect(estimate.estimatedOvulationDate, isNull);
      expect(estimate.fertileWindowStart, isNull);
      expect(estimate.scientificLimitationNotice, contains('contraception'));
    });

    test('Longer (36d) and shorter (24d) regular cycles do NOT hardcode ovulation at cycle day 14', () {
      final pLong = [
        _makePeriod('l1', DateTime(2026, 9, 1)),
        _makePeriod('l2', DateTime(2026, 10, 7)), // 36d
        _makePeriod('l3', DateTime(2026, 11, 12)), // 36d
      ];
      final predLong = PredictionEngine.predictNextPeriod(
        pLong.map((e) => e.toPredictionInput()).toList(),
      );
      final estLong = FertilityEstimator.estimate(
        periods: pLong,
        prediction: predLong,
        observations: const [],
        todayOverride: DateTime(2026, 11, 25),
      );
      // 36 - 14 = 22 days after Nov 12 -> Dec 4 (cycle day 23, NOT day 14 = Nov 26)
      expect(estLong.insufficientData, isFalse);
      expect(
        estLong.estimatedOvulationDate!.difference(DateTime(2026, 11, 12)).inDays,
        greaterThan(18),
      );

      final pShort = [
        _makePeriod('s1', DateTime(2026, 9, 1)),
        _makePeriod('s2', DateTime(2026, 9, 25)), // 24d
        _makePeriod('s3', DateTime(2026, 10, 19)), // 24d
      ];
      final predShort = PredictionEngine.predictNextPeriod(
        pShort.map((e) => e.toPredictionInput()).toList(),
      );
      final estShort = FertilityEstimator.estimate(
        periods: pShort,
        prediction: predShort,
        observations: const [],
        todayOverride: DateTime(2026, 10, 25),
      );
      // 24 - 12 = 12 days after Oct 19 (cycle day 13, earlier than day 14!)
      expect(
        estShort.estimatedOvulationDate!.difference(DateTime(2026, 10, 19)).inDays,
        lessThanOrEqualTo(12),
      );
    });

    test('Irregular cycles widen uncertainty window and surface high variability clearly', () {
      final periods = [
        _makePeriod('i1', DateTime(2026, 7, 1)),
        _makePeriod('i2', DateTime(2026, 7, 24)), // 23d
        _makePeriod('i3', DateTime(2026, 9, 4)), // 42d
        _makePeriod('i4', DateTime(2026, 10, 2)), // 28d
        _makePeriod('i5', DateTime(2026, 11, 15)), // 44d
      ];
      final pred = PredictionEngine.predictNextPeriod(
        periods.map((e) => e.toPredictionInput()).toList(),
      );
      final est = FertilityEstimator.estimate(
        periods: periods,
        prediction: pred,
        observations: const [],
        todayOverride: DateTime(2026, 11, 28),
      );

      expect(est.uncertaintyLevel, FertilityUncertaintyLevel.high);
      expect(
        est.fertileWindowEnd!.difference(est.fertileWindowStart!).inDays,
        greaterThanOrEqualTo(8),
      );
    });

    test('Single isolated BBT spike NEVER detects ovulation; 3-over-6 shift separates retrospective from prediction', () {
      final singleSpike = [
        _obs(DateTime(2026, 11, 10), bbt: 36.25),
        _obs(DateTime(2026, 11, 11), bbt: 36.95), // isolated spike!
        _obs(DateTime(2026, 11, 12), bbt: 36.28),
      ];
      final spikeSummary = FertilityEstimator.analyzeBbtThermalShift(singleSpike);
      expect(spikeSummary.shiftDetected, isFalse);

      // 6 baseline lows + 3 elevated highs (>= +0.20°C), including °F conversion check
      final thermalShiftObs = [
        _obs(DateTime(2026, 11, 10), bbt: 36.20),
        _obs(DateTime(2026, 11, 11), bbt: 36.25),
        _obs(DateTime(2026, 11, 12), bbt: 36.18),
        _obs(DateTime(2026, 11, 13), bbt: 36.22),
        _obs(DateTime(2026, 11, 14), bbt: 36.26),
        _obs(
          DateTime(2026, 11, 15),
          bbt: 36.24,
          mucus: CervicalMucusType.eggWhite,
          lh: OvulationTestResult.positive,
        ),
        _obs(DateTime(2026, 11, 16), bbt: 97.70, unit: BbtUnit.fahrenheit), // 36.50°C
        _obs(DateTime(2026, 11, 17), bbt: 36.58),
        _obs(DateTime(2026, 11, 18), bbt: 36.62),
      ];
      final shiftSummary =
          FertilityEstimator.analyzeBbtThermalShift(thermalShiftObs);
      expect(shiftSummary.shiftDetected, isTrue);
      expect(shiftSummary.shiftDate, DateTime(2026, 11, 16));

      final periods = [
        _makePeriod('p1', DateTime(2026, 9, 10)),
        _makePeriod('p2', DateTime(2026, 10, 10)),
        _makePeriod('p3', DateTime(2026, 11, 1)),
      ];
      final pred = PredictionEngine.predictNextPeriod(
        periods.map((e) => e.toPredictionInput()).toList(),
      );
      final est = FertilityEstimator.estimate(
        periods: periods,
        prediction: pred,
        observations: thermalShiftObs,
        todayOverride: DateTime(2026, 11, 19),
      );
      expect(est.retrospectivePossibleOvulationDate, DateTime(2026, 11, 15));
      expect(est.recentPositiveLhDate, DateTime(2026, 11, 15));
      expect(est.recentPeakMucusDate, DateTime(2026, 11, 15));
    });
  });

  group('FertilityRepository, SyncRepository & v5->v6 Migration', () {
    test('Fertility observation CRUD preserves period predictions untouched', () async {
      final db = AppDatabase.inMemory();
      final profileRepo = ProfileRepository(db);
      final predRepo = PredictionRepository(db);
      final periodRepo = PeriodRepository(db, profileRepo, predRepo);
      final fertilityRepo = FertilityRepository(db);

      try {
        await periodRepo.logDateRange(
          startDate: DateTime(2026, 10, 1),
          endDate: DateTime(2026, 10, 5),
        );
        await periodRepo.logDateRange(
          startDate: DateTime(2026, 10, 30),
          endDate: DateTime(2026, 11, 3),
        );
        final beforePred = predRepo.computeFromPeriods(
          await periodRepo.getAllPeriodsWithDays(),
        );

        final saved = await fertilityRepo.saveObservation(
          date: DateTime(2026, 11, 13),
          bbtValue: 36.42,
          bbtUnit: BbtUnit.celsius,
          bbtMeasurementTime: '06:30',
          cervicalMucus: CervicalMucusType.watery,
          ovulationTestResult: OvulationTestResult.negative,
          ovulationSymptoms: [OvulationSymptomType.bloating],
          notes: 'Baseline morning temp',
        );
        expect(saved.bbtValue, closeTo(36.42, 0.001));
        expect(saved.cervicalMucus, CervicalMucusType.watery);

        final updated = await fertilityRepo.saveObservation(
          id: saved.id,
          date: DateTime(2026, 11, 13),
          bbtValue: 36.68,
          bbtUnit: BbtUnit.celsius,
          cervicalMucus: CervicalMucusType.eggWhite,
          ovulationTestResult: OvulationTestResult.positive,
          notes: 'Updated with LH surge',
        );
        expect((await fertilityRepo.getAllObservations()).length, 1);
        expect(updated.ovulationTestResult, OvulationTestResult.positive);

        // Existing menstrual prediction must be 100% identical after fertility logs
        final afterPred = predRepo.computeFromPeriods(
          await periodRepo.getAllPeriodsWithDays(),
        );
        expect(
          afterPred.predictedNextPeriodDate,
          beforePred.predictedNextPeriodDate,
        );
        expect(afterPred.predictedCycleLength, beforePred.predictedCycleLength);

        await fertilityRepo.deleteObservation(updated.id);
        expect((await fertilityRepo.getAllObservations()), isEmpty);
      } finally {
        await db.close();
      }
    });

    test('Two-device SyncRepository propagates fertility observations and tombstones', () async {
      final dbA = AppDatabase.inMemory();
      final dbB = AppDatabase.inMemory();

      final syncA = SyncRepository(
        dbA,
        ProfileRepository(dbA),
        PredictionRepository(dbA),
      );
      final fertA = FertilityRepository(dbA);

      final syncB = SyncRepository(
        dbB,
        ProfileRepository(dbB),
        PredictionRepository(dbB),
      );
      final fertB = FertilityRepository(dbB);

      try {
        final obs = await fertA.saveObservation(
          date: DateTime(2026, 12, 2),
          bbtValue: 97.8,
          bbtUnit: BbtUnit.fahrenheit,
          cervicalMucus: CervicalMucusType.custom,
          cervicalMucusCustom: 'Stretchy and clear',
          ovulationTestResult: OvulationTestResult.positive,
        );

        final payload = await syncA.buildBackupPayload();
        expect(payload.schemaVersion, AppConstants.backupSchemaVersion);
        expect(payload.fertilityObservations.length, 1);

        await syncB.mergeBackupPayload(payload);
        final syncedB = await fertB.getAllObservations();
        expect(syncedB.length, 1);
        expect(syncedB.first.bbtUnit, BbtUnit.fahrenheit);
        expect(syncedB.first.cervicalMucusDisplay, 'Stretchy and clear');

        // Delete on A -> tombstone syncs to B
        await Future<void>.delayed(const Duration(milliseconds: 1100));
        await fertA.deleteObservation(obs.id);
        await syncB.mergeBackupPayload(await syncA.buildBackupPayload());
        expect(await fertB.getAllObservations(), isEmpty);
      } finally {
        await dbA.close();
        await dbB.close();
      }
    });

    test('Database v5 -> v6 migration preserves v5 records and initializes fertility_observations table', () async {
      final tempDir = Directory.systemTemp.createTempSync('flora_mig_v6_');
      final dbFile = File('${tempDir.path}/flora_v5.sqlite');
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
        CREATE TABLE pmos_clinical_assessments (
          id TEXT NOT NULL PRIMARY KEY,
          physical_assessments_json TEXT NOT NULL DEFAULT '{}',
          lab_tests_json TEXT NOT NULL DEFAULT '[]',
          ultrasound_exam_date TEXT,
          ultrasound_morphology_assessed INTEGER,
          ultrasound_findings TEXT,
          ultrasound_measurements TEXT,
          amh_test_date TEXT,
          amh_result_value TEXT,
          amh_unit TEXT,
          amh_reference_info TEXT,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER
        );
        PRAGMA user_version = 5;
      ''');
      final nowEpoch = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
      rawDb.execute(
        "INSERT INTO menstrual_periods VALUES ('p5', '2026-11-10', '2026-11-14', 'medium', 'v5 preserved', 'dateRange', 0, $nowEpoch, $nowEpoch, NULL);",
      );
      rawDb.execute(
        "INSERT INTO daily_bleeding_records VALUES ('d5', 'p5', '2026-11-10', 'medium', 'actualBleeding', 'darkRed', NULL, $nowEpoch, $nowEpoch, NULL);",
      );
      rawDb.close();

      final upgradedDb = AppDatabase(NativeDatabase(dbFile));
      try {
        final periodRepo = PeriodRepository(
          upgradedDb,
          ProfileRepository(upgradedDb),
          PredictionRepository(upgradedDb),
        );
        final fertilityRepo = FertilityRepository(upgradedDb);

        final existingDays = await periodRepo.getAllActiveDailyRecords();
        expect(existingDays.length, 1);
        expect(existingDays.first.bloodColor, 'darkRed');

        final saved = await fertilityRepo.saveObservation(
          date: DateTime(2026, 12, 1),
          bbtValue: 36.55,
          cervicalMucus: CervicalMucusType.creamy,
        );
        expect(saved.bbtValue, closeTo(36.55, 0.001));
      } finally {
        await upgradedDb.close();
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      }
    });
  });
}
