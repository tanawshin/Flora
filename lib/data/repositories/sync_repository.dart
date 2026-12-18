import 'package:drift/drift.dart';

import '../../core/constants/app_constants.dart';
import '../database/app_database.dart';
import '../models/backup_payload.dart';
import 'prediction_repository.dart';
import 'profile_repository.dart';

/// Handles creating backup payloads, updating sync metadata, and performing
/// deterministic UUID-level conflict resolution & tombstone propagation across devices.
class SyncRepository {
  SyncRepository(this._db, this._profileRepo, this._predictionRepo);

  final AppDatabase _db;
  final ProfileRepository _profileRepo;
  final PredictionRepository _predictionRepo;

  Stream<SyncMetadataTableData?> watchSyncMetadata() {
    return (_db.select(_db.syncMetadataTable)..limit(1)).watchSingleOrNull();
  }

  Future<SyncMetadataTableData> getSyncMetadata() =>
      _profileRepo.ensureSyncMetadata();

  Future<void> updateSyncState({
    required SyncStatus status,
    String? remoteFileId,
    String? remoteRevision,
    DateTime? lastSuccessfulSync,
  }) async {
    final meta = await _profileRepo.ensureSyncMetadata();
    await (_db.update(_db.syncMetadataTable)..where((t) => t.id.equals(meta.id)))
        .write(
      SyncMetadataTableCompanion(
        syncStatus: Value(status.storageKey),
        remoteFileId: remoteFileId != null
            ? Value(remoteFileId)
            : const Value.absent(),
        remoteRevision: remoteRevision != null
            ? Value(remoteRevision)
            : const Value.absent(),
        lastSuccessfulSync: lastSuccessfulSync != null
            ? Value(lastSuccessfulSync.toUtc())
            : const Value.absent(),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  /// Exports all local data (including deletion tombstones) into a [BackupPayload].
  Future<BackupPayload> buildBackupPayload() async {
    final meta = await _profileRepo.ensureSyncMetadata();
    final profiles = await _db.select(_db.userProfiles).get();
    final periods = await _db.select(_db.menstrualPeriods).get();
    final dailyRecords = await _db.select(_db.dailyBleedingRecords).get();
    final symptoms = await _db.select(_db.dailySymptoms).get();
    final moods = await _db.select(_db.moodRecords).get();
    final notes = await _db.select(_db.dailyNotes).get();
    final predictions = await _db.select(_db.predictionHistories).get();
    final pmosScreenings = await _db.select(_db.pmosScreenings).get();
    final clinicalRecords = await _db.select(_db.clinicalRecords).get();
    final researchConsents = await _db.select(_db.researchConsentRecords).get();

    final primaryProfile = profiles.isNotEmpty ? profiles.first : null;
    final userId = primaryProfile?.email ?? primaryProfile?.id ?? 'local_user';

    return BackupPayload(
      schemaVersion: AppConstants.backupSchemaVersion,
      appVersion: AppConstants.appVersion,
      userId: userId,
      exportedAt: DateTime.now().toUtc(),
      deviceId: meta.deviceId,
      profiles: profiles.map(BackupPayload.profileToMap).toList(),
      periods: periods.map(BackupPayload.periodToMap).toList(),
      dailyBleedingRecords:
          dailyRecords.map(BackupPayload.dailyBleedingToMap).toList(),
      symptoms: symptoms.map(BackupPayload.symptomToMap).toList(),
      moods: moods.map(BackupPayload.moodToMap).toList(),
      notes: notes.map(BackupPayload.noteToMap).toList(),
      predictionHistories:
          predictions.map(BackupPayload.predictionToMap).toList(),
      pmosScreenings:
          pmosScreenings.map(BackupPayload.pmosScreeningToMap).toList(),
      clinicalRecords:
          clinicalRecords.map(BackupPayload.clinicalRecordToMap).toList(),
      researchConsentRecords:
          researchConsents.map(BackupPayload.researchConsentToMap).toList(),
    );
  }

  /// Merges a remote or restored [BackupPayload] into the local database using
  /// UUID keys, newest `updatedAt` resolution, deletion tombstones (`deletedAt`),
  /// and parent-child deduplication for daily bleeding records.
  Future<void> mergeBackupPayload(BackupPayload remote) async {
    await _db.transaction(() async {
      // 1. Merge profiles (newest updatedAt wins, preserving onboarding if either is true).
      for (final raw in remote.profiles) {
        final id = raw['id'] as String;
        final remoteUpdated = DateTime.parse(raw['updatedAt'] as String).toUtc();
        final local = await (_db.select(_db.userProfiles)
              ..where((t) => t.id.equals(id))
              ..limit(1))
            .getSingleOrNull();

        if (local == null || remoteUpdated.isAfter(local.updatedAt.toUtc())) {
          await _db.into(_db.userProfiles).insertOnConflictUpdate(
                UserProfilesCompanion(
                  id: Value(id),
                  displayName: Value(raw['displayName'] as String?),
                  email: Value(raw['email'] as String?),
                  createdAt: Value(
                    DateTime.parse(raw['createdAt'] as String).toUtc(),
                  ),
                  updatedAt: Value(remoteUpdated),
                  preferredCycleLength:
                      Value(raw['preferredCycleLength'] as int?),
                  preferredBleedingDuration:
                      Value(raw['preferredBleedingDuration'] as int?),
                  onboardingCompleted: Value(
                    (raw['onboardingCompleted'] as bool? ?? false) ||
                        (local?.onboardingCompleted ?? false),
                  ),
                  themePreference: Value(
                    raw['themePreference'] as String? ?? 'light',
                  ),
                ),
              );
        }
      }

      // 2. Merge MenstrualPeriods by UUID (tombstones propagate if newer).
      for (final raw in remote.periods) {
        final id = raw['id'] as String;
        final remoteUpdated = DateTime.parse(raw['updatedAt'] as String).toUtc();
        final remoteDeleted = raw['deletedAt'] != null
            ? DateTime.parse(raw['deletedAt'] as String).toUtc()
            : null;
        final local = await (_db.select(_db.menstrualPeriods)
              ..where((t) => t.id.equals(id))
              ..limit(1))
            .getSingleOrNull();

        if (local == null || _remoteWins(local.updatedAt, local.deletedAt, remoteUpdated, remoteDeleted)) {
          await _db.into(_db.menstrualPeriods).insertOnConflictUpdate(
                MenstrualPeriodsCompanion(
                  id: Value(id),
                  startDate: Value(raw['startDate'] as String),
                  endDate: Value(raw['endDate'] as String?),
                  flowIntensity: Value(raw['flowIntensity'] as String?),
                  notes: Value(raw['notes'] as String?),
                  entryMethod: Value(raw['entryMethod'] as String),
                  isOngoing: Value(raw['isOngoing'] as bool? ?? false),
                  createdAt: Value(
                    DateTime.parse(raw['createdAt'] as String).toUtc(),
                  ),
                  updatedAt: Value(remoteUpdated),
                  deletedAt: Value(remoteDeleted),
                ),
              );
        }
      }

      // 3. Merge DailyBleedingRecords by UUID + deduplicate child records on the same date.
      for (final raw in remote.dailyBleedingRecords) {
        final id = raw['id'] as String;
        final dateStr = raw['date'] as String;
        final remoteUpdated = DateTime.parse(raw['updatedAt'] as String).toUtc();
        final remoteDeleted = raw['deletedAt'] != null
            ? DateTime.parse(raw['deletedAt'] as String).toUtc()
            : null;

        final localById = await (_db.select(_db.dailyBleedingRecords)
              ..where((t) => t.id.equals(id))
              ..limit(1))
            .getSingleOrNull();

        if (localById != null) {
          if (_remoteWins(
            localById.updatedAt,
            localById.deletedAt,
            remoteUpdated,
            remoteDeleted,
          )) {
            await _db.into(_db.dailyBleedingRecords).insertOnConflictUpdate(
                  _dailyCompanionFromMap(raw, remoteUpdated, remoteDeleted),
                );
          }
          continue;
        }

        // Prevent duplicate active child records on the exact same calendar date
        // created independently on two devices for the same parent or overlapping day.
        if (remoteDeleted == null) {
          final existingActiveOnDate =
              await (_db.select(_db.dailyBleedingRecords)
                    ..where(
                      (t) => t.date.equals(dateStr) & t.deletedAt.isNull(),
                    )
                    ..limit(1))
                  .getSingleOrNull();
          if (existingActiveOnDate != null) {
            if (remoteUpdated.isAfter(existingActiveOnDate.updatedAt.toUtc())) {
              await (_db.update(_db.dailyBleedingRecords)
                    ..where((t) => t.id.equals(existingActiveOnDate.id)))
                  .write(
                DailyBleedingRecordsCompanion(
                  periodId: Value(raw['periodId'] as String?),
                  flowIntensity: Value(raw['flowIntensity'] as String?),
                  bleedingStatus: Value(raw['bleedingStatus'] as String),
                  bloodColor: Value(raw['bloodColor'] as String?),
                  notes: Value(raw['notes'] as String?),
                  updatedAt: Value(remoteUpdated),
                ),
              );
            }
            continue;
          }
        }

        await _db.into(_db.dailyBleedingRecords).insert(
              _dailyCompanionFromMap(raw, remoteUpdated, remoteDeleted),
            );
      }

      // Ensure no active daily record points to a deleted parent period.
      final deletedPeriods = await (_db.select(_db.menstrualPeriods)
            ..where((t) => t.deletedAt.isNotNull()))
          .get();
      for (final dp in deletedPeriods) {
        await (_db.update(_db.dailyBleedingRecords)
              ..where((t) => t.periodId.equals(dp.id) & t.deletedAt.isNull()))
            .write(
          DailyBleedingRecordsCompanion(
            deletedAt: Value(dp.deletedAt),
            updatedAt: Value(dp.updatedAt),
          ),
        );
      }

      // 4. Merge Symptoms.
      for (final raw in remote.symptoms) {
        final id = raw['id'] as String;
        final remoteUpdated = DateTime.parse(raw['updatedAt'] as String).toUtc();
        final remoteDeleted = raw['deletedAt'] != null
            ? DateTime.parse(raw['deletedAt'] as String).toUtc()
            : null;
        final local = await (_db.select(_db.dailySymptoms)
              ..where((t) => t.id.equals(id))
              ..limit(1))
            .getSingleOrNull();

        if (local == null ||
            _remoteWins(local.updatedAt, local.deletedAt, remoteUpdated, remoteDeleted)) {
          await _db.into(_db.dailySymptoms).insertOnConflictUpdate(
                DailySymptomsCompanion(
                  id: Value(id),
                  date: Value(raw['date'] as String),
                  symptomType: Value(raw['symptomType'] as String),
                  severity: Value(raw['severity'] as int? ?? 3),
                  notes: Value(raw['notes'] as String?),
                  createdAt: Value(
                    DateTime.parse(raw['createdAt'] as String).toUtc(),
                  ),
                  updatedAt: Value(remoteUpdated),
                  deletedAt: Value(remoteDeleted),
                ),
              );
        }
      }

      // 5. Merge Moods.
      for (final raw in remote.moods) {
        final id = raw['id'] as String;
        final remoteUpdated = DateTime.parse(raw['updatedAt'] as String).toUtc();
        final remoteDeleted = raw['deletedAt'] != null
            ? DateTime.parse(raw['deletedAt'] as String).toUtc()
            : null;
        final local = await (_db.select(_db.moodRecords)
              ..where((t) => t.id.equals(id))
              ..limit(1))
            .getSingleOrNull();

        if (local == null ||
            _remoteWins(local.updatedAt, local.deletedAt, remoteUpdated, remoteDeleted)) {
          await _db.into(_db.moodRecords).insertOnConflictUpdate(
                MoodRecordsCompanion(
                  id: Value(id),
                  date: Value(raw['date'] as String),
                  mood: Value(raw['mood'] as String),
                  intensity: Value(raw['intensity'] as int? ?? 3),
                  notes: Value(raw['notes'] as String?),
                  createdAt: Value(
                    DateTime.parse(raw['createdAt'] as String).toUtc(),
                  ),
                  updatedAt: Value(remoteUpdated),
                  deletedAt: Value(remoteDeleted),
                ),
              );
        }
      }

      // 6. Merge DailyNotes.
      for (final raw in remote.notes) {
        final id = raw['id'] as String;
        final remoteUpdated = DateTime.parse(raw['updatedAt'] as String).toUtc();
        final remoteDeleted = raw['deletedAt'] != null
            ? DateTime.parse(raw['deletedAt'] as String).toUtc()
            : null;
        final local = await (_db.select(_db.dailyNotes)
              ..where((t) => t.id.equals(id))
              ..limit(1))
            .getSingleOrNull();

        if (local == null ||
            _remoteWins(local.updatedAt, local.deletedAt, remoteUpdated, remoteDeleted)) {
          await _db.into(_db.dailyNotes).insertOnConflictUpdate(
                DailyNotesCompanion(
                  id: Value(id),
                  date: Value(raw['date'] as String),
                  content: Value(raw['content'] as String),
                  createdAt: Value(
                    DateTime.parse(raw['createdAt'] as String).toUtc(),
                  ),
                  updatedAt: Value(remoteUpdated),
                  deletedAt: Value(remoteDeleted),
                ),
              );
        }
      }

      // 7. Merge PredictionHistories (append-only by UUID).
      for (final raw in remote.predictionHistories) {
        final id = raw['id'] as String;
        final exists = await (_db.select(_db.predictionHistories)
              ..where((t) => t.id.equals(id))
              ..limit(1))
            .getSingleOrNull();
        if (exists == null) {
          await _db.into(_db.predictionHistories).insert(
                PredictionHistoriesCompanion.insert(
                  id: id,
                  generatedAt:
                      DateTime.parse(raw['generatedAt'] as String).toUtc(),
                  predictedNextPeriodDate:
                      Value(raw['predictedNextPeriodDate'] as String?),
                  predictedCycleLength:
                      Value(raw['predictedCycleLength'] as int?),
                  predictedBleedingDuration:
                      Value(raw['predictedBleedingDuration'] as int?),
                  earliestEstimatedDate:
                      Value(raw['earliestEstimatedDate'] as String?),
                  latestEstimatedDate:
                      Value(raw['latestEstimatedDate'] as String?),
                  variability: raw['variability'] as String,
                  confidenceLevel: raw['confidenceLevel'] as String,
                  algorithmVersion: raw['algorithmVersion'] as String,
                  validCycleCount: Value(raw['validCycleCount'] as int? ?? 0),
                ),
              );
        }
      }

      // 8. Merge PmosScreenings by UUID.
      for (final raw in remote.pmosScreenings) {
        final id = raw['id'] as String;
        final remoteUpdated = DateTime.parse(raw['updatedAt'] as String).toUtc();
        final remoteDeleted = raw['deletedAt'] != null
            ? DateTime.parse(raw['deletedAt'] as String).toUtc()
            : null;
        final local = await (_db.select(_db.pmosScreenings)
              ..where((t) => t.id.equals(id))
              ..limit(1))
            .getSingleOrNull();

        if (local == null ||
            _remoteWins(local.updatedAt, local.deletedAt, remoteUpdated, remoteDeleted)) {
          await _db.into(_db.pmosScreenings).insertOnConflictUpdate(
                PmosScreeningsCompanion(
                  id: Value(id),
                  status: Value(raw['status'] as String),
                  answersJson: Value(raw['answersJson'] as String? ?? '{}'),
                  resultCategory: Value(raw['resultCategory'] as String?),
                  resultSummaryJson: Value(raw['resultSummaryJson'] as String?),
                  startedAt: Value(
                    DateTime.parse(raw['startedAt'] as String).toUtc(),
                  ),
                  completedAt: Value(
                    raw['completedAt'] != null
                        ? DateTime.parse(raw['completedAt'] as String).toUtc()
                        : null,
                  ),
                  createdAt: Value(
                    DateTime.parse(raw['createdAt'] as String).toUtc(),
                  ),
                  updatedAt: Value(remoteUpdated),
                  deletedAt: Value(remoteDeleted),
                ),
              );
        }
      }

      // 9. Merge ClinicalRecords by UUID.
      for (final raw in remote.clinicalRecords) {
        final id = raw['id'] as String;
        final remoteUpdated = DateTime.parse(raw['updatedAt'] as String).toUtc();
        final remoteDeleted = raw['deletedAt'] != null
            ? DateTime.parse(raw['deletedAt'] as String).toUtc()
            : null;
        final local = await (_db.select(_db.clinicalRecords)
              ..where((t) => t.id.equals(id))
              ..limit(1))
            .getSingleOrNull();

        if (local == null ||
            _remoteWins(local.updatedAt, local.deletedAt, remoteUpdated, remoteDeleted)) {
          await _db.into(_db.clinicalRecords).insertOnConflictUpdate(
                ClinicalRecordsCompanion(
                  id: Value(id),
                  priorPmosDiagnosis:
                      Value(raw['priorPmosDiagnosis'] as String?),
                  diagnosisTerminology:
                      Value(raw['diagnosisTerminology'] as String?),
                  diagnosisDate: Value(raw['diagnosisDate'] as String?),
                  doctorAssessment: Value(raw['doctorAssessment'] as String?),
                  ultrasoundFindings:
                      Value(raw['ultrasoundFindings'] as String?),
                  hormonalTestResults:
                      Value(raw['hormonalTestResults'] as String?),
                  metabolicTestResults:
                      Value(raw['metabolicTestResults'] as String?),
                  medicationHistory:
                      Value(raw['medicationHistory'] as String?),
                  otherMedicalHistory:
                      Value(raw['otherMedicalHistory'] as String?),
                  sourceType: Value(
                    raw['sourceType'] as String? ?? 'userEntered',
                  ),
                  createdAt: Value(
                    DateTime.parse(raw['createdAt'] as String).toUtc(),
                  ),
                  updatedAt: Value(remoteUpdated),
                  deletedAt: Value(remoteDeleted),
                ),
              );
        }
      }

      // 10. Merge ResearchConsentRecords (newest explicit consent/withdrawal wins).
      for (final raw in remote.researchConsentRecords) {
        final id = raw['id'] as String;
        final remoteUpdated = DateTime.parse(raw['updatedAt'] as String).toUtc();
        final local = await (_db.select(_db.researchConsentRecords)
              ..where((t) => t.id.equals(id))
              ..limit(1))
            .getSingleOrNull();

        if (local == null || remoteUpdated.isAfter(local.updatedAt.toUtc())) {
          await _db.into(_db.researchConsentRecords).insertOnConflictUpdate(
                ResearchConsentRecordsCompanion(
                  id: Value(id),
                  isConsented: Value(raw['isConsented'] as bool? ?? false),
                  scope: Value(raw['scope'] as String? ?? 'futureOnly'),
                  consentVersion: Value(
                    raw['consentVersion'] as String? ??
                        AppConstants.researchConsentVersion,
                  ),
                  grantedAt: Value(
                    raw['grantedAt'] != null
                        ? DateTime.parse(raw['grantedAt'] as String).toUtc()
                        : null,
                  ),
                  withdrawnAt: Value(
                    raw['withdrawnAt'] != null
                        ? DateTime.parse(raw['withdrawnAt'] as String).toUtc()
                        : null,
                  ),
                  createdAt: Value(
                    DateTime.parse(raw['createdAt'] as String).toUtc(),
                  ),
                  updatedAt: Value(remoteUpdated),
                ),
              );
        }
      }
    });

    await _predictionRepo.recalculateAndSave();
  }

  bool _remoteWins(
    DateTime localUpdated,
    DateTime? localDeleted,
    DateTime remoteUpdated,
    DateTime? remoteDeleted,
  ) {
    final localEffective = (localDeleted ?? localUpdated).toUtc();
    final remoteEffective = (remoteDeleted ?? remoteUpdated).toUtc();
    if (remoteEffective.isAfter(localEffective)) return true;
    // Drift stores DateTime columns in second precision; if a deletion tombstone
    // occurs within the same second as creation/update, propagate the deletion.
    if (remoteEffective.isAtSameMomentAs(localEffective) &&
        remoteDeleted != null &&
        localDeleted == null) {
      return true;
    }
    return false;
  }

  DailyBleedingRecordsCompanion _dailyCompanionFromMap(
    Map<String, dynamic> raw,
    DateTime remoteUpdated,
    DateTime? remoteDeleted,
  ) {
    return DailyBleedingRecordsCompanion(
      id: Value(raw['id'] as String),
      periodId: Value(raw['periodId'] as String?),
      date: Value(raw['date'] as String),
      flowIntensity: Value(raw['flowIntensity'] as String?),
      bleedingStatus: Value(raw['bleedingStatus'] as String),
      bloodColor: Value(raw['bloodColor'] as String?),
      notes: Value(raw['notes'] as String?),
      createdAt: Value(DateTime.parse(raw['createdAt'] as String).toUtc()),
      updatedAt: Value(remoteUpdated),
      deletedAt: Value(remoteDeleted),
    );
  }
}
