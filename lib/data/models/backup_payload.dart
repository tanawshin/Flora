import 'dart:convert';

import '../../core/constants/app_constants.dart';
import '../database/app_database.dart';

/// Serializable encrypted-backup payload containing all user health & sync data.
class BackupPayload {
  const BackupPayload({
    required this.schemaVersion,
    required this.appVersion,
    required this.userId,
    required this.exportedAt,
    required this.deviceId,
    required this.profiles,
    required this.periods,
    required this.dailyBleedingRecords,
    required this.symptoms,
    required this.moods,
    required this.notes,
    required this.predictionHistories,
    this.pmosScreenings = const [],
    this.clinicalRecords = const [],
    this.pmosClinicalAssessments = const [],
    this.researchConsentRecords = const [],
    this.intercourseEvents = const [],
    this.emergencyContraceptionRecords = const [],
    this.pregnancyTestRecords = const [],
    this.pregnancyAssessmentSnapshots = const [],
    this.pregnancyConsentRecords = const [],
    this.fertilityObservations = const [],
  });

  final int schemaVersion;
  final String appVersion;
  final String userId;
  final DateTime exportedAt;
  final String deviceId;
  final List<Map<String, dynamic>> profiles;
  final List<Map<String, dynamic>> periods;
  final List<Map<String, dynamic>> dailyBleedingRecords;
  final List<Map<String, dynamic>> symptoms;
  final List<Map<String, dynamic>> moods;
  final List<Map<String, dynamic>> notes;
  final List<Map<String, dynamic>> predictionHistories;
  final List<Map<String, dynamic>> pmosScreenings;
  final List<Map<String, dynamic>> clinicalRecords;
  final List<Map<String, dynamic>> pmosClinicalAssessments;
  final List<Map<String, dynamic>> researchConsentRecords;
  final List<Map<String, dynamic>> intercourseEvents;
  final List<Map<String, dynamic>> emergencyContraceptionRecords;
  final List<Map<String, dynamic>> pregnancyTestRecords;
  final List<Map<String, dynamic>> pregnancyAssessmentSnapshots;
  final List<Map<String, dynamic>> pregnancyConsentRecords;
  final List<Map<String, dynamic>> fertilityObservations;

  Map<String, dynamic> toJson() => {
        'schemaVersion': schemaVersion,
        'appVersion': appVersion,
        'userId': userId,
        'exportedAt': exportedAt.toUtc().toIso8601String(),
        'deviceId': deviceId,
        'profiles': profiles,
        'periods': periods,
        'dailyBleedingRecords': dailyBleedingRecords,
        'symptoms': symptoms,
        'moods': moods,
        'notes': notes,
        'predictionHistories': predictionHistories,
        'pmosScreenings': pmosScreenings,
        'clinicalRecords': clinicalRecords,
        'pmosClinicalAssessments': pmosClinicalAssessments,
        'researchConsentRecords': researchConsentRecords,
        'intercourseEvents': intercourseEvents,
        'emergencyContraceptionRecords': emergencyContraceptionRecords,
        'pregnancyTestRecords': pregnancyTestRecords,
        'pregnancyAssessmentSnapshots': pregnancyAssessmentSnapshots,
        'pregnancyConsentRecords': pregnancyConsentRecords,
        'fertilityObservations': fertilityObservations,
      };

  String toJsonString() => jsonEncode(toJson());

  factory BackupPayload.fromJsonString(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return BackupPayload.fromJson(map);
  }

  factory BackupPayload.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> decodeList(String key) {
      final list = json[key] as List<dynamic>? ?? const [];
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }

    return BackupPayload(
      schemaVersion: json['schemaVersion'] as int? ?? 1,
      appVersion: json['appVersion'] as String? ?? AppConstants.appVersion,
      userId: json['userId'] as String? ?? 'local_user',
      exportedAt: DateTime.tryParse(json['exportedAt'] as String? ?? '')
              ?.toUtc() ??
          DateTime.now().toUtc(),
      deviceId: json['deviceId'] as String? ?? 'unknown',
      profiles: decodeList('profiles'),
      periods: decodeList('periods'),
      dailyBleedingRecords: decodeList('dailyBleedingRecords'),
      symptoms: decodeList('symptoms'),
      moods: decodeList('moods'),
      notes: decodeList('notes'),
      predictionHistories: decodeList('predictionHistories'),
      pmosScreenings: decodeList('pmosScreenings'),
      clinicalRecords: decodeList('clinicalRecords'),
      pmosClinicalAssessments: decodeList('pmosClinicalAssessments'),
      researchConsentRecords: decodeList('researchConsentRecords'),
      intercourseEvents: decodeList('intercourseEvents'),
      emergencyContraceptionRecords:
          decodeList('emergencyContraceptionRecords'),
      pregnancyTestRecords: decodeList('pregnancyTestRecords'),
      pregnancyAssessmentSnapshots: decodeList('pregnancyAssessmentSnapshots'),
      pregnancyConsentRecords: decodeList('pregnancyConsentRecords'),
      fertilityObservations: decodeList('fertilityObservations'),
    );
  }

  static Map<String, dynamic> profileToMap(UserProfile p) => {
        'id': p.id,
        'displayName': p.displayName,
        'email': p.email,
        'createdAt': p.createdAt.toUtc().toIso8601String(),
        'updatedAt': p.updatedAt.toUtc().toIso8601String(),
        'preferredCycleLength': p.preferredCycleLength,
        'preferredBleedingDuration': p.preferredBleedingDuration,
        'onboardingCompleted': p.onboardingCompleted,
        'themePreference': p.themePreference,
      };

  static Map<String, dynamic> periodToMap(MenstrualPeriod p) => {
        'id': p.id,
        'startDate': p.startDate,
        'endDate': p.endDate,
        'flowIntensity': p.flowIntensity,
        'notes': p.notes,
        'entryMethod': p.entryMethod,
        'isOngoing': p.isOngoing,
        'createdAt': p.createdAt.toUtc().toIso8601String(),
        'updatedAt': p.updatedAt.toUtc().toIso8601String(),
        'deletedAt': p.deletedAt?.toUtc().toIso8601String(),
      };

  static Map<String, dynamic> dailyBleedingToMap(DailyBleedingRecord r) => {
        'id': r.id,
        'periodId': r.periodId,
        'date': r.date,
        'flowIntensity': r.flowIntensity,
        'bleedingStatus': r.bleedingStatus,
        'bloodColor': r.bloodColor,
        'notes': r.notes,
        'createdAt': r.createdAt.toUtc().toIso8601String(),
        'updatedAt': r.updatedAt.toUtc().toIso8601String(),
        'deletedAt': r.deletedAt?.toUtc().toIso8601String(),
      };

  static Map<String, dynamic> symptomToMap(DailySymptom s) => {
        'id': s.id,
        'date': s.date,
        'symptomType': s.symptomType,
        'severity': s.severity,
        'notes': s.notes,
        'createdAt': s.createdAt.toUtc().toIso8601String(),
        'updatedAt': s.updatedAt.toUtc().toIso8601String(),
        'deletedAt': s.deletedAt?.toUtc().toIso8601String(),
      };

  static Map<String, dynamic> moodToMap(MoodRecord m) => {
        'id': m.id,
        'date': m.date,
        'mood': m.mood,
        'intensity': m.intensity,
        'notes': m.notes,
        'createdAt': m.createdAt.toUtc().toIso8601String(),
        'updatedAt': m.updatedAt.toUtc().toIso8601String(),
        'deletedAt': m.deletedAt?.toUtc().toIso8601String(),
      };

  static Map<String, dynamic> noteToMap(DailyNote n) => {
        'id': n.id,
        'date': n.date,
        'content': n.content,
        'createdAt': n.createdAt.toUtc().toIso8601String(),
        'updatedAt': n.updatedAt.toUtc().toIso8601String(),
        'deletedAt': n.deletedAt?.toUtc().toIso8601String(),
      };

  static Map<String, dynamic> predictionToMap(PredictionHistory h) => {
        'id': h.id,
        'generatedAt': h.generatedAt.toUtc().toIso8601String(),
        'predictedNextPeriodDate': h.predictedNextPeriodDate,
        'predictedCycleLength': h.predictedCycleLength,
        'predictedBleedingDuration': h.predictedBleedingDuration,
        'earliestEstimatedDate': h.earliestEstimatedDate,
        'latestEstimatedDate': h.latestEstimatedDate,
        'variability': h.variability,
        'confidenceLevel': h.confidenceLevel,
        'algorithmVersion': h.algorithmVersion,
        'validCycleCount': h.validCycleCount,
      };

  static Map<String, dynamic> pmosScreeningToMap(PmosScreening s) => {
        'id': s.id,
        'status': s.status,
        'answersJson': s.answersJson,
        'resultCategory': s.resultCategory,
        'resultSummaryJson': s.resultSummaryJson,
        'startedAt': s.startedAt.toUtc().toIso8601String(),
        'completedAt': s.completedAt?.toUtc().toIso8601String(),
        'createdAt': s.createdAt.toUtc().toIso8601String(),
        'updatedAt': s.updatedAt.toUtc().toIso8601String(),
        'deletedAt': s.deletedAt?.toUtc().toIso8601String(),
      };

  static Map<String, dynamic> clinicalRecordToMap(ClinicalRecord c) => {
        'id': c.id,
        'priorPmosDiagnosis': c.priorPmosDiagnosis,
        'diagnosisTerminology': c.diagnosisTerminology,
        'diagnosisDate': c.diagnosisDate,
        'doctorAssessment': c.doctorAssessment,
        'ultrasoundFindings': c.ultrasoundFindings,
        'hormonalTestResults': c.hormonalTestResults,
        'metabolicTestResults': c.metabolicTestResults,
        'medicationHistory': c.medicationHistory,
        'otherMedicalHistory': c.otherMedicalHistory,
        'sourceType': c.sourceType,
        'createdAt': c.createdAt.toUtc().toIso8601String(),
        'updatedAt': c.updatedAt.toUtc().toIso8601String(),
        'deletedAt': c.deletedAt?.toUtc().toIso8601String(),
      };

  static Map<String, dynamic> pmosClinicalAssessmentToMap(
    PmosClinicalAssessment a,
  ) =>
      {
        'id': a.id,
        'physicalAssessmentsJson': a.physicalAssessmentsJson,
        'labTestsJson': a.labTestsJson,
        'ultrasoundExamDate': a.ultrasoundExamDate,
        'ultrasoundMorphologyAssessed': a.ultrasoundMorphologyAssessed,
        'ultrasoundFindings': a.ultrasoundFindings,
        'ultrasoundMeasurements': a.ultrasoundMeasurements,
        'amhTestDate': a.amhTestDate,
        'amhResultValue': a.amhResultValue,
        'amhUnit': a.amhUnit,
        'amhReferenceInfo': a.amhReferenceInfo,
        'createdAt': a.createdAt.toUtc().toIso8601String(),
        'updatedAt': a.updatedAt.toUtc().toIso8601String(),
        'deletedAt': a.deletedAt?.toUtc().toIso8601String(),
      };

  static Map<String, dynamic> researchConsentToMap(ResearchConsentRecord r) => {
        'id': r.id,
        'isConsented': r.isConsented,
        'scope': r.scope,
        'consentVersion': r.consentVersion,
        'grantedAt': r.grantedAt?.toUtc().toIso8601String(),
        'withdrawnAt': r.withdrawnAt?.toUtc().toIso8601String(),
        'createdAt': r.createdAt.toUtc().toIso8601String(),
        'updatedAt': r.updatedAt.toUtc().toIso8601String(),
      };

  static Map<String, dynamic> intercourseEventToMap(IntercourseEvent e) => {
        'id': e.id,
        'occurredDate': e.occurredDate,
        'approximateTime': e.approximateTime,
        'activityType': e.activityType,
        'ejaculationStatus': e.ejaculationStatus,
        'contraceptionUsed': e.contraceptionUsed,
        'contraceptiveCategory': e.contraceptiveCategory,
        'contraceptiveMethod': e.contraceptiveMethod,
        'contraceptiveDetailsJson': e.contraceptiveDetailsJson,
        'usedCorrectly': e.usedCorrectly,
        'contraceptiveFailureReported': e.contraceptiveFailureReported,
        'notes': e.notes,
        'createdAt': e.createdAt.toUtc().toIso8601String(),
        'updatedAt': e.updatedAt.toUtc().toIso8601String(),
        'deletedAt': e.deletedAt?.toUtc().toIso8601String(),
      };

  static Map<String, dynamic> emergencyContraceptionToMap(
    EmergencyContraceptionRecord r,
  ) =>
      {
        'id': r.id,
        'intercourseEventId': r.intercourseEventId,
        'method': r.method,
        'takenDate': r.takenDate,
        'approximateTime': r.approximateTime,
        'hoursElapsedSinceIntercourse': r.hoursElapsedSinceIntercourse,
        'vomitedAfterTaking': r.vomitedAfterTaking,
        'additionalUnprotectedIntercourseAfter':
            r.additionalUnprotectedIntercourseAfter,
        'notes': r.notes,
        'createdAt': r.createdAt.toUtc().toIso8601String(),
        'updatedAt': r.updatedAt.toUtc().toIso8601String(),
        'deletedAt': r.deletedAt?.toUtc().toIso8601String(),
      };

  static Map<String, dynamic> pregnancyTestToMap(PregnancyTestRecord r) => {
        'id': r.id,
        'testDate': r.testDate,
        'testType': r.testType,
        'result': r.result,
        'performedAccordingToInstructions': r.performedAccordingToInstructions,
        'notes': r.notes,
        'createdAt': r.createdAt.toUtc().toIso8601String(),
        'updatedAt': r.updatedAt.toUtc().toIso8601String(),
        'deletedAt': r.deletedAt?.toUtc().toIso8601String(),
      };

  static Map<String, dynamic> pregnancySnapshotToMap(
    PregnancyAssessmentSnapshot s,
  ) =>
      {
        'id': s.id,
        'assessedAt': s.assessedAt.toUtc().toIso8601String(),
        'latestRelevantExposureDate': s.latestRelevantExposureDate,
        'exposureClassification': s.exposureClassification,
        'contraceptiveReliability': s.contraceptiveReliability,
        'cycleTimingConfidence': s.cycleTimingConfidence,
        'ecTimeSensitive': s.ecTimeSensitive,
        'recommendedTestingDate': s.recommendedTestingDate,
        'earliestTestingDate': s.earliestTestingDate,
        'testingStatus': s.testingStatus,
        'summaryJson': s.summaryJson,
        'createdAt': s.createdAt.toUtc().toIso8601String(),
        'updatedAt': s.updatedAt.toUtc().toIso8601String(),
        'deletedAt': s.deletedAt?.toUtc().toIso8601String(),
      };

  static Map<String, dynamic> pregnancyConsentToMap(
    PregnancyConsentRecord r,
  ) =>
      {
        'id': r.id,
        'isConsented': r.isConsented,
        'scope': r.scope,
        'consentVersion': r.consentVersion,
        'grantedAt': r.grantedAt?.toUtc().toIso8601String(),
        'withdrawnAt': r.withdrawnAt?.toUtc().toIso8601String(),
        'createdAt': r.createdAt.toUtc().toIso8601String(),
        'updatedAt': r.updatedAt.toUtc().toIso8601String(),
      };

  static Map<String, dynamic> fertilityObservationToMap(
    FertilityObservation o,
  ) =>
      {
        'id': o.id,
        'date': o.date,
        'bbtValue': o.bbtValue,
        'bbtUnit': o.bbtUnit,
        'bbtMeasurementTime': o.bbtMeasurementTime,
        'cervicalMucus': o.cervicalMucus,
        'cervicalMucusCustom': o.cervicalMucusCustom,
        'ovulationTestResult': o.ovulationTestResult,
        'ovulationSymptomsJson': o.ovulationSymptomsJson,
        'notes': o.notes,
        'createdAt': o.createdAt.toUtc().toIso8601String(),
        'updatedAt': o.updatedAt.toUtc().toIso8601String(),
        'deletedAt': o.deletedAt?.toUtc().toIso8601String(),
      };
}
