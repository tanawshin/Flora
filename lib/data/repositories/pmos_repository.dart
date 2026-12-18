import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/flora_exceptions.dart';
import '../../core/utils/date_utils.dart';
import '../../pmos/pmos_models.dart';
import '../../pmos/pmos_screening_engine.dart';
import '../database/app_database.dart';

/// Repository managing Virtual PMOS Screening drafts/results,
/// optional Clinical Information records, and explicit Research Data Consent.
/// Enforces strict separation between ordinary menstrual data, screening data,
/// optional clinical records, and research eligibility/consent state.
class PmosRepository {
  PmosRepository(this._db);

  static const String primaryConsentId = 'primary_research_consent';
  static const String primaryClinicalAssessmentId =
      'primary_clinical_assessment';

  final AppDatabase _db;
  static const _uuid = Uuid();

  // ---------------------------------------------------------------------------
  // Virtual PMOS Screening
  // ---------------------------------------------------------------------------

  Stream<List<PmosScreening>> watchAllScreenings() {
    return (_db.select(_db.pmosScreenings)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  Stream<PmosScreening?> watchInProgressScreening() {
    return (_db.select(_db.pmosScreenings)
          ..where(
            (t) => t.deletedAt.isNull() & t.status.equals('in_progress'),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])
          ..limit(1))
        .watchSingleOrNull();
  }

  Stream<List<PmosScreening>> watchCompletedScreenings() {
    return (_db.select(_db.pmosScreenings)
          ..where(
            (t) => t.deletedAt.isNull() & t.status.equals('completed'),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.completedAt)]))
        .watch();
  }

  Future<PmosScreening> createDraftScreening({
    PmosScreeningAnswers initialAnswers = const PmosScreeningAnswers(),
  }) async {
    final now = DateTime.now().toUtc();
    final id = _uuid.v4();
    await _db.into(_db.pmosScreenings).insert(
          PmosScreeningsCompanion.insert(
            id: id,
            status: 'in_progress',
            answersJson: initialAnswers.toJsonString(),
            startedAt: now,
            createdAt: now,
            updatedAt: now,
          ),
        );
    return (_db.select(_db.pmosScreenings)
          ..where((t) => t.id.equals(id)))
        .getSingle();
  }

  Future<void> autosaveDraftScreening(
    String id,
    PmosScreeningAnswers answers,
  ) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.pmosScreenings)..where((t) => t.id.equals(id))).write(
      PmosScreeningsCompanion(
        answersJson: Value(answers.toJsonString()),
        updatedAt: Value(now),
      ),
    );
  }

  Future<PmosScreeningResult> completeScreening(
    String id,
    PmosScreeningAnswers answers,
  ) async {
    final now = DateTime.now().toUtc();
    final result = PmosScreeningEngine.evaluate(answers);
    await (_db.update(_db.pmosScreenings)..where((t) => t.id.equals(id))).write(
      PmosScreeningsCompanion(
        status: const Value('completed'),
        answersJson: Value(answers.toJsonString()),
        resultCategory: Value(result.outcome.storageKey),
        resultSummaryJson: Value(result.toJsonString()),
        completedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
    return result;
  }

  Future<void> softDeleteScreening(String id) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.pmosScreenings)..where((t) => t.id.equals(id))).write(
      PmosScreeningsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Optional Clinical Information (Never alters screening calculations)
  // ---------------------------------------------------------------------------

  Stream<List<ClinicalRecord>> watchClinicalRecords() {
    return (_db.select(_db.clinicalRecords)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  Future<List<ClinicalRecord>> getActiveClinicalRecords() {
    return (_db.select(_db.clinicalRecords)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
  }

  Future<String> saveClinicalRecord({
    String? id,
    TriStateAnswer? priorPmosDiagnosis,
    String? diagnosisTerminology,
    DateTime? diagnosisDate,
    String? doctorAssessment,
    String? ultrasoundFindings,
    String? hormonalTestResults,
    String? metabolicTestResults,
    String? medicationHistory,
    String? otherMedicalHistory,
    ClinicalSourceType sourceType = ClinicalSourceType.userEntered,
  }) async {
    final now = DateTime.now().toUtc();
    final recordId = id ?? _uuid.v4();
    String? cleanText(String? value) {
      final trimmed = value?.trim();
      if (trimmed == null || trimmed.isEmpty) return null;
      return trimmed;
    }

    final existing = id == null
        ? null
        : await (_db.select(_db.clinicalRecords)
              ..where((t) => t.id.equals(id))
              ..limit(1))
            .getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.clinicalRecords).insert(
            ClinicalRecordsCompanion.insert(
              id: recordId,
              priorPmosDiagnosis: Value(priorPmosDiagnosis?.storageKey),
              diagnosisTerminology: Value(cleanText(diagnosisTerminology)),
              diagnosisDate: Value(
                diagnosisDate != null
                    ? FloraDateUtils.toIsoDate(diagnosisDate)
                    : null,
              ),
              doctorAssessment: Value(cleanText(doctorAssessment)),
              ultrasoundFindings: Value(cleanText(ultrasoundFindings)),
              hormonalTestResults: Value(cleanText(hormonalTestResults)),
              metabolicTestResults: Value(cleanText(metabolicTestResults)),
              medicationHistory: Value(cleanText(medicationHistory)),
              otherMedicalHistory: Value(cleanText(otherMedicalHistory)),
              sourceType: Value(sourceType.storageKey),
              createdAt: now,
              updatedAt: now,
            ),
          );
    } else {
      await (_db.update(_db.clinicalRecords)
            ..where((t) => t.id.equals(recordId)))
          .write(
        ClinicalRecordsCompanion(
          priorPmosDiagnosis: Value(priorPmosDiagnosis?.storageKey),
          diagnosisTerminology: Value(cleanText(diagnosisTerminology)),
          diagnosisDate: Value(
            diagnosisDate != null
                ? FloraDateUtils.toIsoDate(diagnosisDate)
                : null,
          ),
          doctorAssessment: Value(cleanText(doctorAssessment)),
          ultrasoundFindings: Value(cleanText(ultrasoundFindings)),
          hormonalTestResults: Value(cleanText(hormonalTestResults)),
          metabolicTestResults: Value(cleanText(metabolicTestResults)),
          medicationHistory: Value(cleanText(medicationHistory)),
          otherMedicalHistory: Value(cleanText(otherMedicalHistory)),
          sourceType: Value(sourceType.storageKey),
          updatedAt: Value(now),
        ),
      );
    }
    return recordId;
  }

  Future<void> softDeleteClinicalRecord(String id) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.clinicalRecords)..where((t) => t.id.equals(id)))
        .write(
      ClinicalRecordsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Stage 2: Clinical Assessment, Labs, Ultrasound & AMH
  // ---------------------------------------------------------------------------

  PmosClinicalAssessmentModel _mapClinicalAssessmentRow(
    PmosClinicalAssessment? row,
  ) {
    if (row == null || row.deletedAt != null) {
      return const PmosClinicalAssessmentModel(id: primaryClinicalAssessmentId);
    }
    return PmosClinicalAssessmentModel(
      id: row.id,
      physical:
          PmosPhysicalAssessmentData.fromJsonString(row.physicalAssessmentsJson),
      labTests: PmosLabTestRecord.decodeList(row.labTestsJson),
      ultrasoundExamDate: row.ultrasoundExamDate,
      ultrasoundMorphologyAssessed: row.ultrasoundMorphologyAssessed,
      ultrasoundFindings: row.ultrasoundFindings,
      ultrasoundMeasurements: row.ultrasoundMeasurements,
      amhTestDate: row.amhTestDate,
      amhResultValue: row.amhResultValue,
      amhUnit: row.amhUnit,
      amhReferenceInfo: row.amhReferenceInfo,
    );
  }

  Stream<PmosClinicalAssessmentModel> watchClinicalAssessment() {
    return (_db.select(_db.pmosClinicalAssessments)
          ..where((t) => t.id.equals(primaryClinicalAssessmentId))
          ..limit(1))
        .watchSingleOrNull()
        .map(_mapClinicalAssessmentRow);
  }

  Future<PmosClinicalAssessmentModel> getClinicalAssessment() async {
    final row = await (_db.select(_db.pmosClinicalAssessments)
          ..where((t) => t.id.equals(primaryClinicalAssessmentId))
          ..limit(1))
        .getSingleOrNull();
    return _mapClinicalAssessmentRow(row);
  }

  Future<void> saveClinicalAssessment({
    PmosPhysicalAssessmentData? physical,
    List<PmosLabTestRecord>? labTests,
    String? ultrasoundExamDate,
    bool clearUltrasoundExamDate = false,
    bool? ultrasoundMorphologyAssessed,
    String? ultrasoundFindings,
    String? ultrasoundMeasurements,
    String? amhTestDate,
    bool clearAmhTestDate = false,
    String? amhResultValue,
    String? amhUnit,
    String? amhReferenceInfo,
  }) async {
    final now = DateTime.now().toUtc();
    final current = await getClinicalAssessment();
    final existing = await (_db.select(_db.pmosClinicalAssessments)
          ..where((t) => t.id.equals(primaryClinicalAssessmentId))
          ..limit(1))
        .getSingleOrNull();

    String? cleanText(String? v) {
      if (v == null) return null;
      final t = v.trim();
      return t.isEmpty ? null : t;
    }

    final nextPhysical = physical ?? current.physical;
    final nextLabs = labTests ?? current.labTests;
    final nextUsDate = clearUltrasoundExamDate
        ? null
        : (ultrasoundExamDate ?? current.ultrasoundExamDate);
    final nextUsAssessed =
        ultrasoundMorphologyAssessed ?? current.ultrasoundMorphologyAssessed;
    final nextUsFindings = ultrasoundFindings != null
        ? cleanText(ultrasoundFindings)
        : current.ultrasoundFindings;
    final nextUsMeas = ultrasoundMeasurements != null
        ? cleanText(ultrasoundMeasurements)
        : current.ultrasoundMeasurements;
    final nextAmhDate =
        clearAmhTestDate ? null : (amhTestDate ?? current.amhTestDate);
    final nextAmhVal = amhResultValue != null
        ? cleanText(amhResultValue)
        : current.amhResultValue;
    final nextAmhUnit =
        amhUnit != null ? cleanText(amhUnit) : current.amhUnit;
    final nextAmhRef = amhReferenceInfo != null
        ? cleanText(amhReferenceInfo)
        : current.amhReferenceInfo;

    if (existing == null) {
      await _db.into(_db.pmosClinicalAssessments).insert(
            PmosClinicalAssessmentsCompanion.insert(
              id: primaryClinicalAssessmentId,
              physicalAssessmentsJson: Value(nextPhysical.toJsonString()),
              labTestsJson: Value(PmosLabTestRecord.encodeList(nextLabs)),
              ultrasoundExamDate: Value(nextUsDate),
              ultrasoundMorphologyAssessed: Value(nextUsAssessed),
              ultrasoundFindings: Value(nextUsFindings),
              ultrasoundMeasurements: Value(nextUsMeas),
              amhTestDate: Value(nextAmhDate),
              amhResultValue: Value(nextAmhVal),
              amhUnit: Value(nextAmhUnit),
              amhReferenceInfo: Value(nextAmhRef),
              createdAt: now,
              updatedAt: now,
            ),
          );
    } else {
      await (_db.update(_db.pmosClinicalAssessments)
            ..where((t) => t.id.equals(primaryClinicalAssessmentId)))
          .write(
        PmosClinicalAssessmentsCompanion(
          physicalAssessmentsJson: Value(nextPhysical.toJsonString()),
          labTestsJson: Value(PmosLabTestRecord.encodeList(nextLabs)),
          ultrasoundExamDate: Value(nextUsDate),
          ultrasoundMorphologyAssessed: Value(nextUsAssessed),
          ultrasoundFindings: Value(nextUsFindings),
          ultrasoundMeasurements: Value(nextUsMeas),
          amhTestDate: Value(nextAmhDate),
          amhResultValue: Value(nextAmhVal),
          amhUnit: Value(nextAmhUnit),
          amhReferenceInfo: Value(nextAmhRef),
          updatedAt: Value(now),
          deletedAt: const Value(null),
        ),
      );
    }
  }

  Future<void> upsertLabTest({
    String? id,
    required String testName,
    required String resultValue,
    String? unit,
    String? referenceRange,
    String? testDate,
    String? laboratoryName,
    required LabEntrySource entrySource,
  }) async {
    final current = await getClinicalAssessment();
    final updated = List<PmosLabTestRecord>.from(current.labTests);
    final testId = id ?? _uuid.v4();
    String? clean(String? v) => v?.trim().isNotEmpty == true ? v!.trim() : null;

    final record = PmosLabTestRecord(
      id: testId,
      testName: testName.trim(),
      resultValue: resultValue.trim(),
      unit: clean(unit),
      referenceRange: clean(referenceRange),
      testDate: clean(testDate),
      laboratoryName: clean(laboratoryName),
      entrySource: entrySource,
    );
    final idx = updated.indexWhere((t) => t.id == testId);
    if (idx >= 0) {
      updated[idx] = record;
    } else {
      updated.insert(0, record);
    }
    await saveClinicalAssessment(labTests: updated);
  }

  Future<void> deleteLabTest(String testId) async {
    final current = await getClinicalAssessment();
    final updated = current.labTests.where((t) => t.id != testId).toList();
    await saveClinicalAssessment(labTests: updated);
  }

  // ---------------------------------------------------------------------------
  // Explicit Research Data Consent & Access Control
  // ---------------------------------------------------------------------------

  ResearchConsentState _toConsentState(ResearchConsentRecord? row) {
    if (row == null) {
      return const ResearchConsentState(
        isConsented: false,
        scope: ResearchConsentScope.futureOnly,
        consentVersion: AppConstants.researchConsentVersion,
      );
    }
    return ResearchConsentState(
      isConsented: row.isConsented,
      scope: ResearchConsentScope.fromKey(row.scope),
      consentVersion: row.consentVersion,
      grantedAt: row.grantedAt,
      withdrawnAt: row.withdrawnAt,
    );
  }

  Stream<ResearchConsentState> watchResearchConsent() {
    return (_db.select(_db.researchConsentRecords)
          ..where((t) => t.id.equals(primaryConsentId))
          ..limit(1))
        .watchSingleOrNull()
        .map(_toConsentState);
  }

  Future<ResearchConsentState> getResearchConsent() async {
    final row = await (_db.select(_db.researchConsentRecords)
          ..where((t) => t.id.equals(primaryConsentId))
          ..limit(1))
        .getSingleOrNull();
    return _toConsentState(row);
  }

  /// Explicitly grants research consent with a documented scope and timestamp.
  Future<void> grantResearchConsent({
    ResearchConsentScope scope = ResearchConsentScope.futureOnly,
    DateTime? timestampOverride,
  }) async {
    final now = (timestampOverride ?? DateTime.now()).toUtc();
    final existing = await (_db.select(_db.researchConsentRecords)
          ..where((t) => t.id.equals(primaryConsentId))
          ..limit(1))
        .getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.researchConsentRecords).insert(
            ResearchConsentRecordsCompanion.insert(
              id: primaryConsentId,
              isConsented: const Value(true),
              scope: Value(scope.storageKey),
              consentVersion: const Value(AppConstants.researchConsentVersion),
              grantedAt: Value(now),
              withdrawnAt: const Value(null),
              createdAt: now,
              updatedAt: now,
            ),
          );
    } else {
      await (_db.update(_db.researchConsentRecords)
            ..where((t) => t.id.equals(primaryConsentId)))
          .write(
        ResearchConsentRecordsCompanion(
          isConsented: const Value(true),
          scope: Value(scope.storageKey),
          consentVersion: const Value(AppConstants.researchConsentVersion),
          grantedAt: Value(now),
          withdrawnAt: const Value(null),
          updatedAt: Value(now),
        ),
      );
    }
  }

  /// Withdraws research consent immediately without deleting any user records.
  Future<void> withdrawResearchConsent({DateTime? timestampOverride}) async {
    final now = (timestampOverride ?? DateTime.now()).toUtc();
    final existing = await (_db.select(_db.researchConsentRecords)
          ..where((t) => t.id.equals(primaryConsentId))
          ..limit(1))
        .getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.researchConsentRecords).insert(
            ResearchConsentRecordsCompanion.insert(
              id: primaryConsentId,
              isConsented: const Value(false),
              scope: const Value('futureOnly'),
              consentVersion: const Value(AppConstants.researchConsentVersion),
              grantedAt: const Value(null),
              withdrawnAt: Value(now),
              createdAt: now,
              updatedAt: now,
            ),
          );
    } else {
      await (_db.update(_db.researchConsentRecords)
            ..where((t) => t.id.equals(primaryConsentId)))
          .write(
        ResearchConsentRecordsCompanion(
          isConsented: const Value(false),
          withdrawnAt: Value(now),
          updatedAt: Value(now),
        ),
      );
    }
  }

  Future<bool> isRecordEligibleForResearch(DateTime recordCreatedAt) async {
    final consent = await getResearchConsent();
    return consent.isRecordEligible(recordCreatedAt);
  }

  /// Enforces research consent and de-identifies eligible records before any
  /// research dataset extraction. Never transmits data externally.
  Future<Map<String, dynamic>> buildDeIdentifiedResearchDataset() async {
    final consent = await getResearchConsent();
    if (!consent.isConsented ||
        consent.grantedAt == null ||
        (consent.withdrawnAt != null &&
            !consent.withdrawnAt!.isBefore(consent.grantedAt!))) {
      throw const ResearchConsentRequiredException(
        'Explicit active Research Data Consent is required before accessing or extracting PMOS research data.',
      );
    }

    final screenings = (await (_db.select(_db.pmosScreenings)
              ..where(
                (t) => t.deletedAt.isNull() & t.status.equals('completed'),
              ))
            .get())
        .where((s) => consent.isRecordEligible(s.createdAt))
        .map((s) {
          final answers = PmosScreeningAnswers.fromJsonString(s.answersJson);
          final result = s.resultSummaryJson != null
              ? PmosScreeningResult.fromJsonString(s.resultSummaryJson!)
              : null;
          return {
            'recordType': 'pmos_screening',
            'completedAt': s.completedAt?.toUtc().toIso8601String(),
            'pathway': result?.pathway.storageKey,
            'outcome': s.resultCategory,
            'answers': answers.toJson(),
          };
        })
        .toList();

    final clinical = (await (_db.select(_db.clinicalRecords)
              ..where((t) => t.deletedAt.isNull()))
            .get())
        .where((c) => consent.isRecordEligible(c.createdAt))
        .map((c) => {
              'recordType': 'clinical_information',
              'priorPmosDiagnosis': c.priorPmosDiagnosis,
              'diagnosisTerminology': c.diagnosisTerminology,
              'diagnosisDate': c.diagnosisDate,
              'sourceType': c.sourceType,
              'hasDoctorAssessment': c.doctorAssessment != null,
              'hasUltrasoundFindings': c.ultrasoundFindings != null,
              'hasHormonalTests': c.hormonalTestResults != null,
              'hasMetabolicTests': c.metabolicTestResults != null,
            })
        .toList();

    final periods = (await (_db.select(_db.menstrualPeriods)
              ..where((t) => t.deletedAt.isNull()))
            .get())
        .where((p) => consent.isRecordEligible(p.createdAt))
        .map((p) => {
              'recordType': 'menstrual_period',
              'startDate': p.startDate,
              'endDate': p.endDate,
              'isOngoing': p.isOngoing,
              'entryMethod': p.entryMethod,
            })
        .toList();

    final symptoms = (await (_db.select(_db.dailySymptoms)
              ..where((t) => t.deletedAt.isNull()))
            .get())
        .where((s) => consent.isRecordEligible(s.createdAt))
        .map((s) => {
              'recordType': 'daily_symptom',
              'date': s.date,
              'symptomType': s.symptomType,
              'severity': s.severity,
            })
        .toList();

    final clinicalAssessment = await getClinicalAssessment();
    final assessmentsExport = <Map<String, dynamic>>[];
    if (clinicalAssessment.hasAnyTestsRecorded ||
        clinicalAssessment.physical.hasAnyAssessment) {
      final rawRow = await (_db.select(_db.pmosClinicalAssessments)
            ..where((t) => t.id.equals(primaryClinicalAssessmentId))
            ..limit(1))
          .getSingleOrNull();
      if (rawRow != null && consent.isRecordEligible(rawRow.createdAt)) {
        assessmentsExport.add({
          'recordType': 'pmos_clinical_assessment',
          'hasClinicianEvaluation':
              clinicalAssessment.physical.hasAnyAssessment,
          'labTestsCount': clinicalAssessment.labTests.length,
          'hasUltrasound':
              clinicalAssessment.ultrasoundMorphologyAssessed ?? false,
          'hasAmh': clinicalAssessment.amhResultValue != null,
        });
      }
    }

    return {
      'consentVersion': consent.consentVersion,
      'consentScope': consent.scope.storageKey,
      'grantedAt': consent.grantedAt?.toUtc().toIso8601String(),
      'deIdentified': true,
      'screenings': screenings,
      'clinicalRecords': clinical,
      'clinicalAssessments': assessmentsExport,
      'menstrualPeriods': periods,
      'symptoms': symptoms,
    };
  }
}
