import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/flora_exceptions.dart';
import '../../core/utils/date_utils.dart';
import '../../pmos/pmos_models.dart';
import '../../pregnancy/pregnancy_models.dart';
import '../database/app_database.dart';

/// Repository managing Pregnancy Assessment data strictly separate from PMOS:
/// - IntercourseEvents
/// - EmergencyContraceptionRecords
/// - PregnancyTestRecords
/// - PregnancyAssessmentSnapshots
/// - Independent PregnancyResearchConsent (`pregnancy_research_consent`)
class PregnancyRepository {
  PregnancyRepository(this._db);

  static const String pregnancyConsentId = 'pregnancy_research_consent';

  final AppDatabase _db;
  static const _uuid = Uuid();

  // ---------------------------------------------------------------------------
  // Intercourse Events
  // ---------------------------------------------------------------------------

  IntercourseEventModel _mapIntercourseRow(IntercourseEvent row) {
    return IntercourseEventModel(
      id: row.id,
      occurredDate: FloraDateUtils.parseIsoDate(row.occurredDate),
      approximateTime: row.approximateTime,
      activityType: SexualActivityType.fromKey(row.activityType),
      ejaculationStatus: EjaculationStatus.fromKey(row.ejaculationStatus),
      contraceptionUsed: row.contraceptionUsed,
      contraceptiveMethod: ContraceptionMethod.fromKey(row.contraceptiveMethod),
      details: ContraceptiveUsageDetails.fromJsonString(
        row.contraceptiveDetailsJson,
      ),
      usedCorrectly: row.usedCorrectly,
      contraceptiveFailureReported: row.contraceptiveFailureReported,
      notes: row.notes,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  Stream<List<IntercourseEventModel>> watchIntercourseEvents() {
    return (_db.select(_db.intercourseEvents)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm.desc(t.occurredDate),
            (t) => OrderingTerm.desc(t.updatedAt),
          ]))
        .watch()
        .map((rows) => rows.map(_mapIntercourseRow).toList());
  }

  Future<List<IntercourseEventModel>> getActiveIntercourseEvents() async {
    final rows = await (_db.select(_db.intercourseEvents)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm.desc(t.occurredDate),
            (t) => OrderingTerm.desc(t.updatedAt),
          ]))
        .get();
    return rows.map(_mapIntercourseRow).toList();
  }

  Future<String> saveIntercourseEvent({
    String? id,
    required DateTime occurredDate,
    String? approximateTime,
    required SexualActivityType activityType,
    required EjaculationStatus ejaculationStatus,
    required bool contraceptionUsed,
    ContraceptionMethod contraceptiveMethod =
        ContraceptionMethod.noContraception,
    ContraceptiveUsageDetails details = const ContraceptiveUsageDetails(),
    bool? usedCorrectly,
    bool contraceptiveFailureReported = false,
    String? notes,
  }) async {
    final now = DateTime.now().toUtc();
    final recordId = id ?? _uuid.v4();
    final cleanNotes =
        notes?.trim().isNotEmpty == true ? notes!.trim() : null;
    final cleanTime = approximateTime?.trim().isNotEmpty == true
        ? approximateTime!.trim()
        : null;
    final isoDate = FloraDateUtils.toIsoDate(occurredDate);
    final effectiveMethod = contraceptionUsed
        ? contraceptiveMethod
        : ContraceptionMethod.noContraception;
    final effectiveCategory =
        contraceptionUsed ? effectiveMethod.category.storageKey : 'none';

    final existing = id == null
        ? null
        : await (_db.select(_db.intercourseEvents)
              ..where((t) => t.id.equals(id))
              ..limit(1))
            .getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.intercourseEvents).insert(
            IntercourseEventsCompanion.insert(
              id: recordId,
              occurredDate: isoDate,
              approximateTime: Value(cleanTime),
              activityType: activityType.storageKey,
              ejaculationStatus: ejaculationStatus.storageKey,
              contraceptionUsed: Value(contraceptionUsed),
              contraceptiveCategory: Value(effectiveCategory),
              contraceptiveMethod: Value(effectiveMethod.storageKey),
              contraceptiveDetailsJson: Value(details.toJsonString()),
              usedCorrectly: Value(usedCorrectly),
              contraceptiveFailureReported: Value(contraceptiveFailureReported),
              notes: Value(cleanNotes),
              createdAt: now,
              updatedAt: now,
            ),
          );
    } else {
      await (_db.update(_db.intercourseEvents)
            ..where((t) => t.id.equals(recordId)))
          .write(
        IntercourseEventsCompanion(
          occurredDate: Value(isoDate),
          approximateTime: Value(cleanTime),
          activityType: Value(activityType.storageKey),
          ejaculationStatus: Value(ejaculationStatus.storageKey),
          contraceptionUsed: Value(contraceptionUsed),
          contraceptiveCategory: Value(effectiveCategory),
          contraceptiveMethod: Value(effectiveMethod.storageKey),
          contraceptiveDetailsJson: Value(details.toJsonString()),
          usedCorrectly: Value(usedCorrectly),
          contraceptiveFailureReported: Value(contraceptiveFailureReported),
          notes: Value(cleanNotes),
          updatedAt: Value(now),
        ),
      );
    }
    return recordId;
  }

  Future<void> softDeleteIntercourseEvent(String id) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.intercourseEvents)..where((t) => t.id.equals(id)))
        .write(
      IntercourseEventsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Emergency Contraception (Separate from regular contraceptive records)
  // ---------------------------------------------------------------------------

  EmergencyContraceptionModel _mapEcRow(EmergencyContraceptionRecord row) {
    return EmergencyContraceptionModel(
      id: row.id,
      intercourseEventId: row.intercourseEventId,
      method: EmergencyContraceptionMethod.fromKey(row.method),
      takenDate: FloraDateUtils.parseIsoDate(row.takenDate),
      approximateTime: row.approximateTime,
      hoursElapsedSinceIntercourse: row.hoursElapsedSinceIntercourse,
      vomitedAfterTaking: row.vomitedAfterTaking,
      additionalUnprotectedIntercourseAfter:
          row.additionalUnprotectedIntercourseAfter,
      notes: row.notes,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  Stream<List<EmergencyContraceptionModel>> watchEmergencyContraception() {
    return (_db.select(_db.emergencyContraceptionRecords)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm.desc(t.takenDate),
            (t) => OrderingTerm.desc(t.updatedAt),
          ]))
        .watch()
        .map((rows) => rows.map(_mapEcRow).toList());
  }

  Future<String> saveEmergencyContraception({
    String? id,
    String? intercourseEventId,
    required EmergencyContraceptionMethod method,
    required DateTime takenDate,
    String? approximateTime,
    int? hoursElapsedSinceIntercourse,
    bool? vomitedAfterTaking,
    bool additionalUnprotectedIntercourseAfter = false,
    String? notes,
  }) async {
    final now = DateTime.now().toUtc();
    final recordId = id ?? _uuid.v4();
    final cleanNotes =
        notes?.trim().isNotEmpty == true ? notes!.trim() : null;
    final cleanTime = approximateTime?.trim().isNotEmpty == true
        ? approximateTime!.trim()
        : null;
    final isoDate = FloraDateUtils.toIsoDate(takenDate);

    final existing = id == null
        ? null
        : await (_db.select(_db.emergencyContraceptionRecords)
              ..where((t) => t.id.equals(id))
              ..limit(1))
            .getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.emergencyContraceptionRecords).insert(
            EmergencyContraceptionRecordsCompanion.insert(
              id: recordId,
              intercourseEventId: Value(intercourseEventId),
              method: method.storageKey,
              takenDate: isoDate,
              approximateTime: Value(cleanTime),
              hoursElapsedSinceIntercourse: Value(hoursElapsedSinceIntercourse),
              vomitedAfterTaking: Value(vomitedAfterTaking),
              additionalUnprotectedIntercourseAfter:
                  Value(additionalUnprotectedIntercourseAfter),
              notes: Value(cleanNotes),
              createdAt: now,
              updatedAt: now,
            ),
          );
    } else {
      await (_db.update(_db.emergencyContraceptionRecords)
            ..where((t) => t.id.equals(recordId)))
          .write(
        EmergencyContraceptionRecordsCompanion(
          intercourseEventId: Value(intercourseEventId),
          method: Value(method.storageKey),
          takenDate: Value(isoDate),
          approximateTime: Value(cleanTime),
          hoursElapsedSinceIntercourse: Value(hoursElapsedSinceIntercourse),
          vomitedAfterTaking: Value(vomitedAfterTaking),
          additionalUnprotectedIntercourseAfter:
              Value(additionalUnprotectedIntercourseAfter),
          notes: Value(cleanNotes),
          updatedAt: Value(now),
        ),
      );
    }
    return recordId;
  }

  Future<void> softDeleteEmergencyContraception(String id) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.emergencyContraceptionRecords)
          ..where((t) => t.id.equals(id)))
        .write(
      EmergencyContraceptionRecordsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Pregnancy Test Records
  // ---------------------------------------------------------------------------

  PregnancyTestModel _mapTestRow(PregnancyTestRecord row) {
    return PregnancyTestModel(
      id: row.id,
      testDate: FloraDateUtils.parseIsoDate(row.testDate),
      testType: PregnancyTestType.fromKey(row.testType),
      result: PregnancyTestResult.fromKey(row.result),
      performedAccordingToInstructions: row.performedAccordingToInstructions,
      notes: row.notes,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  Stream<List<PregnancyTestModel>> watchPregnancyTests() {
    return (_db.select(_db.pregnancyTestRecords)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm.desc(t.testDate),
            (t) => OrderingTerm.desc(t.updatedAt),
          ]))
        .watch()
        .map((rows) => rows.map(_mapTestRow).toList());
  }

  Future<String> savePregnancyTest({
    String? id,
    required DateTime testDate,
    required PregnancyTestType testType,
    required PregnancyTestResult result,
    bool? performedAccordingToInstructions,
    String? notes,
  }) async {
    final now = DateTime.now().toUtc();
    final recordId = id ?? _uuid.v4();
    final cleanNotes =
        notes?.trim().isNotEmpty == true ? notes!.trim() : null;
    final isoDate = FloraDateUtils.toIsoDate(testDate);

    final existing = id == null
        ? null
        : await (_db.select(_db.pregnancyTestRecords)
              ..where((t) => t.id.equals(id))
              ..limit(1))
            .getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.pregnancyTestRecords).insert(
            PregnancyTestRecordsCompanion.insert(
              id: recordId,
              testDate: isoDate,
              testType: testType.storageKey,
              result: result.storageKey,
              performedAccordingToInstructions:
                  Value(performedAccordingToInstructions),
              notes: Value(cleanNotes),
              createdAt: now,
              updatedAt: now,
            ),
          );
    } else {
      await (_db.update(_db.pregnancyTestRecords)
            ..where((t) => t.id.equals(recordId)))
          .write(
        PregnancyTestRecordsCompanion(
          testDate: Value(isoDate),
          testType: Value(testType.storageKey),
          result: Value(result.storageKey),
          performedAccordingToInstructions:
              Value(performedAccordingToInstructions),
          notes: Value(cleanNotes),
          updatedAt: Value(now),
        ),
      );
    }
    return recordId;
  }

  Future<void> softDeletePregnancyTest(String id) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.pregnancyTestRecords)..where((t) => t.id.equals(id)))
        .write(
      PregnancyTestRecordsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Assessment Snapshots History
  // ---------------------------------------------------------------------------

  Stream<List<PregnancyAssessmentSnapshot>> watchAssessmentSnapshots() {
    return (_db.select(_db.pregnancyAssessmentSnapshots)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.assessedAt)]))
        .watch();
  }

  Future<String> saveAssessmentSnapshot(
    PregnancyAssessmentReport report,
  ) async {
    final now = DateTime.now().toUtc();
    final id = _uuid.v4();
    await _db.into(_db.pregnancyAssessmentSnapshots).insert(
          PregnancyAssessmentSnapshotsCompanion.insert(
            id: id,
            assessedAt: report.assessedAt.toUtc(),
            latestRelevantExposureDate: Value(
              report.latestRelevantExposureDate != null
                  ? FloraDateUtils.toIsoDate(report.latestRelevantExposureDate!)
                  : null,
            ),
            exposureClassification: report.overallExposure.storageKey,
            contraceptiveReliability: report.overallReliability.storageKey,
            cycleTimingConfidence: report.cycleSummary.timingConfidence.storageKey,
            ecTimeSensitive: Value(report.ecTimeSensitive),
            recommendedTestingDate: Value(
              report.finalRecommendedTestingDate != null
                  ? FloraDateUtils.toIsoDate(report.finalRecommendedTestingDate!)
                  : null,
            ),
            earliestTestingDate: Value(
              report.earliestRecommendedTestingDate != null
                  ? FloraDateUtils.toIsoDate(
                      report.earliestRecommendedTestingDate!,
                    )
                  : null,
            ),
            testingStatus: report.testingStatus.storageKey,
            summaryJson: jsonEncode(report.toSummaryJson()),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  }

  Future<void> softDeleteSnapshot(String id) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.pregnancyAssessmentSnapshots)
          ..where((t) => t.id.equals(id)))
        .write(
      PregnancyAssessmentSnapshotsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  /// Soft-deletes all pregnancy assessment history records while preserving
  /// Flora menstrual cycles, PMOS data, and account settings.
  Future<void> deleteAllPregnancyHistory() async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      await (_db.update(_db.intercourseEvents)
            ..where((t) => t.deletedAt.isNull()))
          .write(
        IntercourseEventsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
        ),
      );
      await (_db.update(_db.emergencyContraceptionRecords)
            ..where((t) => t.deletedAt.isNull()))
          .write(
        EmergencyContraceptionRecordsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
        ),
      );
      await (_db.update(_db.pregnancyTestRecords)
            ..where((t) => t.deletedAt.isNull()))
          .write(
        PregnancyTestRecordsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
        ),
      );
      await (_db.update(_db.pregnancyAssessmentSnapshots)
            ..where((t) => t.deletedAt.isNull()))
          .write(
        PregnancyAssessmentSnapshotsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
        ),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Independent Pregnancy Research Data Consent (NEVER authorized by PMOS consent)
  // ---------------------------------------------------------------------------

  PregnancyConsentState _toConsentState(PregnancyConsentRecord? row) {
    if (row == null) {
      return const PregnancyConsentState(
        isConsented: false,
        scope: ResearchConsentScope.futureOnly,
        consentVersion: AppConstants.pregnancyResearchConsentVersion,
      );
    }
    return PregnancyConsentState(
      isConsented: row.isConsented,
      scope: ResearchConsentScope.fromKey(row.scope),
      consentVersion: row.consentVersion,
      grantedAt: row.grantedAt,
      withdrawnAt: row.withdrawnAt,
    );
  }

  Stream<PregnancyConsentState> watchPregnancyConsent() {
    return (_db.select(_db.pregnancyConsentRecords)
          ..where((t) => t.id.equals(pregnancyConsentId))
          ..limit(1))
        .watchSingleOrNull()
        .map(_toConsentState);
  }

  Future<PregnancyConsentState> getPregnancyConsent() async {
    final row = await (_db.select(_db.pregnancyConsentRecords)
          ..where((t) => t.id.equals(pregnancyConsentId))
          ..limit(1))
        .getSingleOrNull();
    return _toConsentState(row);
  }

  Future<void> grantPregnancyResearchConsent({
    ResearchConsentScope scope = ResearchConsentScope.futureOnly,
    DateTime? timestampOverride,
  }) async {
    final now = (timestampOverride ?? DateTime.now()).toUtc();
    final existing = await (_db.select(_db.pregnancyConsentRecords)
          ..where((t) => t.id.equals(pregnancyConsentId))
          ..limit(1))
        .getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.pregnancyConsentRecords).insert(
            PregnancyConsentRecordsCompanion.insert(
              id: pregnancyConsentId,
              isConsented: const Value(true),
              scope: Value(scope.storageKey),
              consentVersion: const Value(
                AppConstants.pregnancyResearchConsentVersion,
              ),
              grantedAt: Value(now),
              withdrawnAt: const Value(null),
              createdAt: now,
              updatedAt: now,
            ),
          );
    } else {
      await (_db.update(_db.pregnancyConsentRecords)
            ..where((t) => t.id.equals(pregnancyConsentId)))
          .write(
        PregnancyConsentRecordsCompanion(
          isConsented: const Value(true),
          scope: Value(scope.storageKey),
          consentVersion: const Value(
            AppConstants.pregnancyResearchConsentVersion,
          ),
          grantedAt: Value(now),
          withdrawnAt: const Value(null),
          updatedAt: Value(now),
        ),
      );
    }
  }

  Future<void> withdrawPregnancyResearchConsent({
    DateTime? timestampOverride,
  }) async {
    final now = (timestampOverride ?? DateTime.now()).toUtc();
    final existing = await (_db.select(_db.pregnancyConsentRecords)
          ..where((t) => t.id.equals(pregnancyConsentId))
          ..limit(1))
        .getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.pregnancyConsentRecords).insert(
            PregnancyConsentRecordsCompanion.insert(
              id: pregnancyConsentId,
              isConsented: const Value(false),
              scope: const Value('futureOnly'),
              consentVersion: const Value(
                AppConstants.pregnancyResearchConsentVersion,
              ),
              grantedAt: const Value(null),
              withdrawnAt: Value(now),
              createdAt: now,
              updatedAt: now,
            ),
          );
    } else {
      await (_db.update(_db.pregnancyConsentRecords)
            ..where((t) => t.id.equals(pregnancyConsentId)))
          .write(
        PregnancyConsentRecordsCompanion(
          isConsented: const Value(false),
          withdrawnAt: Value(now),
          updatedAt: Value(now),
        ),
      );
    }
  }

  /// Strict consent gate exclusively for Pregnancy Assessment research data.
  /// PMOS consent NEVER authorizes pregnancy/intercourse data.
  Future<Map<String, dynamic>> buildDeIdentifiedPregnancyResearchDataset() async {
    final consent = await getPregnancyConsent();
    if (!consent.isConsented ||
        consent.grantedAt == null ||
        (consent.withdrawnAt != null &&
            !consent.withdrawnAt!.isBefore(consent.grantedAt!))) {
      throw const PregnancyResearchConsentRequiredException(
        'Explicit active Pregnancy Research Data Consent is required before accessing pregnancy assessment research data.',
      );
    }

    final events = (await (_db.select(_db.intercourseEvents)
              ..where((t) => t.deletedAt.isNull()))
            .get())
        .where((e) => consent.isRecordEligible(e.createdAt))
        .map((e) => {
              'recordType': 'intercourse_event',
              'occurredDate': e.occurredDate,
              'activityType': e.activityType,
              'ejaculationStatus': e.ejaculationStatus,
              'contraceptionUsed': e.contraceptionUsed,
              'contraceptiveMethod': e.contraceptiveMethod,
              'contraceptiveFailureReported': e.contraceptiveFailureReported,
            })
        .toList();

    final ec = (await (_db.select(_db.emergencyContraceptionRecords)
              ..where((t) => t.deletedAt.isNull()))
            .get())
        .where((r) => consent.isRecordEligible(r.createdAt))
        .map((r) => {
              'recordType': 'emergency_contraception',
              'method': r.method,
              'takenDate': r.takenDate,
              'hoursElapsed': r.hoursElapsedSinceIntercourse,
            })
        .toList();

    final tests = (await (_db.select(_db.pregnancyTestRecords)
              ..where((t) => t.deletedAt.isNull()))
            .get())
        .where((t) => consent.isRecordEligible(t.createdAt))
        .map((t) => {
              'recordType': 'pregnancy_test',
              'testDate': t.testDate,
              'testType': t.testType,
              'result': t.result,
            })
        .toList();

    return {
      'consentVersion': consent.consentVersion,
      'consentScope': consent.scope.storageKey,
      'deIdentified': true,
      'intercourseEvents': events,
      'emergencyContraceptionRecords': ec,
      'pregnancyTestRecords': tests,
    };
  }
}
