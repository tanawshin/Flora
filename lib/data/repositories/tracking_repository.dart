import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../database/app_database.dart';
import 'profile_repository.dart';

/// Repository for daily symptoms, daily moods, and daily notes.
class TrackingRepository {
  TrackingRepository(this._db, this._profileRepo);

  final AppDatabase _db;
  final ProfileRepository _profileRepo;
  static const _uuid = Uuid();

  Stream<List<DailySymptom>> watchSymptomsForDate(DateTime date) {
    final iso = FloraDateUtils.toIsoDate(date);
    return (_db.select(_db.dailySymptoms)
          ..where((t) => t.date.equals(iso) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .watch();
  }

  Stream<List<DailySymptom>> watchAllActiveSymptoms() {
    return (_db.select(_db.dailySymptoms)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .watch();
  }

  Future<void> addSymptom({
    required DateTime date,
    required SymptomType symptomType,
    int severity = 3,
    String? notes,
  }) async {
    final now = DateTime.now().toUtc();
    await _db.into(_db.dailySymptoms).insert(
          DailySymptomsCompanion.insert(
            id: _uuid.v4(),
            date: FloraDateUtils.toIsoDate(date),
            symptomType: symptomType.storageKey,
            severity: Value(severity.clamp(1, 5)),
            notes: Value(notes?.trim().isEmpty == true ? null : notes?.trim()),
            createdAt: now,
            updatedAt: now,
          ),
        );
    await _profileRepo.bumpLocalRevision();
  }

  Future<void> updateSymptom({
    required String id,
    SymptomType? symptomType,
    int? severity,
    String? notes,
  }) async {
    await (_db.update(_db.dailySymptoms)..where((t) => t.id.equals(id))).write(
      DailySymptomsCompanion(
        symptomType: symptomType != null
            ? Value(symptomType.storageKey)
            : const Value.absent(),
        severity: severity != null
            ? Value(severity.clamp(1, 5))
            : const Value.absent(),
        notes: notes != null
            ? Value(notes.trim().isEmpty ? null : notes.trim())
            : const Value.absent(),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
    await _profileRepo.bumpLocalRevision();
  }

  Future<void> deleteSymptom(String id) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.dailySymptoms)..where((t) => t.id.equals(id))).write(
      DailySymptomsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
    await _profileRepo.bumpLocalRevision();
  }

  Stream<List<MoodRecord>> watchMoodsForDate(DateTime date) {
    final iso = FloraDateUtils.toIsoDate(date);
    return (_db.select(_db.moodRecords)
          ..where((t) => t.date.equals(iso) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Stream<List<MoodRecord>> watchAllActiveMoods() {
    return (_db.select(_db.moodRecords)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .watch();
  }

  Future<void> logMood({
    required DateTime date,
    required MoodType mood,
    int intensity = 3,
    String? notes,
  }) async {
    final now = DateTime.now().toUtc();
    await _db.into(_db.moodRecords).insert(
          MoodRecordsCompanion.insert(
            id: _uuid.v4(),
            date: FloraDateUtils.toIsoDate(date),
            mood: mood.storageKey,
            intensity: Value(intensity.clamp(1, 5)),
            notes: Value(notes?.trim().isEmpty == true ? null : notes?.trim()),
            createdAt: now,
            updatedAt: now,
          ),
        );
    await _profileRepo.bumpLocalRevision();
  }

  Future<void> deleteMood(String id) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.moodRecords)..where((t) => t.id.equals(id))).write(
      MoodRecordsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
    await _profileRepo.bumpLocalRevision();
  }

  Stream<List<DailyNote>> watchNotesForDate(DateTime date) {
    final iso = FloraDateUtils.toIsoDate(date);
    return (_db.select(_db.dailyNotes)
          ..where((t) => t.date.equals(iso) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  Stream<List<DailyNote>> watchAllActiveNotes() {
    return (_db.select(_db.dailyNotes)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .watch();
  }

  Future<void> saveNote({
    required DateTime date,
    required String content,
    String? existingId,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return;

    final now = DateTime.now().toUtc();
    if (existingId != null) {
      await (_db.update(_db.dailyNotes)..where((t) => t.id.equals(existingId)))
          .write(
        DailyNotesCompanion(
          content: Value(trimmed),
          updatedAt: Value(now),
        ),
      );
    } else {
      await _db.into(_db.dailyNotes).insert(
            DailyNotesCompanion.insert(
              id: _uuid.v4(),
              date: FloraDateUtils.toIsoDate(date),
              content: trimmed,
              createdAt: now,
              updatedAt: now,
            ),
          );
    }
    await _profileRepo.bumpLocalRevision();
  }

  Future<void> deleteNote(String id) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.dailyNotes)..where((t) => t.id.equals(id))).write(
      DailyNotesCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
    await _profileRepo.bumpLocalRevision();
  }
}
