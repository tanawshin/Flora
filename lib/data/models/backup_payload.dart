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
    this.researchConsentRecords = const [],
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
  final List<Map<String, dynamic>> researchConsentRecords;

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
        'researchConsentRecords': researchConsentRecords,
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
      researchConsentRecords: decodeList('researchConsentRecords'),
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
}
