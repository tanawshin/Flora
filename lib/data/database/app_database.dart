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
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  /// Creates an isolated in-memory database for unit & integration tests.
  factory AppDatabase.inMemory() {
    return AppDatabase(NativeDatabase.memory());
  }

  @override
  int get schemaVersion => 2;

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
