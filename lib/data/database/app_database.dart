import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/errors/flora_exceptions.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    UserProfiles,
    MenstrualPeriods,
    DailyBleedingRecords,
    DailySymptoms,
    MoodRecords,
    DailyNotes,
    PredictionHistories,
    SyncMetadataTable,
    PmosScreenings,
    ClinicalRecords,
    PmosClinicalAssessments,
    ResearchConsentRecords,
    IntercourseEvents,
    EmergencyContraceptionRecords,
    PregnancyTestRecords,
    PregnancyAssessmentSnapshots,
    PregnancyConsentRecords,
    FertilityObservations,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  /// Creates an isolated in-memory database for unit & integration tests.
  factory AppDatabase.inMemory() {
    return AppDatabase(NativeDatabase.memory());
  }

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_periods_start ON menstrual_periods(start_date);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_daily_bleeding_date ON daily_bleeding_records(date);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_daily_bleeding_period ON daily_bleeding_records(period_id);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_daily_symptoms_date ON daily_symptoms(date);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_mood_records_date ON mood_records(date);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_daily_notes_date ON daily_notes(date);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_pmos_screenings_updated ON pmos_screenings(updated_at);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_clinical_records_updated ON clinical_records(updated_at);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_intercourse_events_date ON intercourse_events(occurred_date);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_pregnancy_tests_date ON pregnancy_test_records(test_date);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_fertility_observations_date ON fertility_observations(date);',
          );
        },
        onUpgrade: (Migrator m, int from, int to) async {
          // Non-destructive migrations only. Never silently drop user tables.
          try {
            if (from < 1) {
              await m.createAll();
            }
            if (from < 2) {
              await m.addColumn(
                dailyBleedingRecords,
                dailyBleedingRecords.bloodColor,
              );
            }
            if (from < 3) {
              await m.createTable(pmosScreenings);
              await m.createTable(clinicalRecords);
              await m.createTable(researchConsentRecords);
              await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_pmos_screenings_updated ON pmos_screenings(updated_at);',
              );
              await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_clinical_records_updated ON clinical_records(updated_at);',
              );
            }
            if (from < 4) {
              await m.createTable(intercourseEvents);
              await m.createTable(emergencyContraceptionRecords);
              await m.createTable(pregnancyTestRecords);
              await m.createTable(pregnancyAssessmentSnapshots);
              await m.createTable(pregnancyConsentRecords);
              await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_intercourse_events_date ON intercourse_events(occurred_date);',
              );
              await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_pregnancy_tests_date ON pregnancy_test_records(test_date);',
              );
            }
            if (from < 5) {
              await m.createTable(pmosClinicalAssessments);
            }
            if (from < 6) {
              await m.createTable(fertilityObservations);
              await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_fertility_observations_date ON fertility_observations(date);',
              );
            }
          } catch (e) {
            throw SyncException('Database migration failed (v$from -> v$to): $e');
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );

  /// Permanently removes all local records when the user explicitly requests deletion.
  Future<void> deleteAllPersonalData() async {
    await transaction(() async {
      await delete(dailyBleedingRecords).go();
      await delete(menstrualPeriods).go();
      await delete(dailySymptoms).go();
      await delete(moodRecords).go();
      await delete(dailyNotes).go();
      await delete(predictionHistories).go();
      await delete(pmosScreenings).go();
      await delete(clinicalRecords).go();
      await delete(pmosClinicalAssessments).go();
      await delete(researchConsentRecords).go();
      await delete(intercourseEvents).go();
      await delete(emergencyContraceptionRecords).go();
      await delete(pregnancyTestRecords).go();
      await delete(pregnancyAssessmentSnapshots).go();
      await delete(pregnancyConsentRecords).go();
      await delete(fertilityObservations).go();
      await delete(syncMetadataTable).go();
      await delete(userProfiles).go();
    });
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationSupportDirectory();
    final file = File(p.join(dbFolder.path, 'flora_health.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
