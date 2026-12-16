import '../core/utils/date_utils.dart';

enum CycleVariability {
  insufficient('Insufficient Data', 'Not enough cycles yet'),
  consistent('Consistent', 'Relatively consistent (SD < 3 days)'),
  moderate('Moderate', 'Moderately variable (SD 3–7 days)'),
  high('High', 'Highly variable (SD > 7 days)');

  const CycleVariability(this.shortLabel, this.description);
  final String shortLabel;
  final String description;

  static CycleVariability fromLabel(String label) {
    return CycleVariability.values.firstWhere(
      (v) => v.shortLabel == label,
      orElse: () => CycleVariability.insufficient,
    );
  }
}

enum PredictionConfidence {
  insufficient('Insufficient'),
  low('Low'),
  medium('Medium'),
  high('High');

  const PredictionConfidence(this.label);
  final String label;

  static PredictionConfidence fromLabel(String label) {
    return PredictionConfidence.values.firstWhere(
      (c) => c.label == label,
      orElse: () => PredictionConfidence.low,
    );
  }
}

enum CyclePhase {
  menstrual('Menstrual Phase', 'Your body is shedding the uterine lining. Rest and stay hydrated.'),
  follicular('Follicular Phase', 'Energy often rises gradually as a new follicle matures.'),
  ovulatory('Estimated Ovulatory Window', 'Mid-cycle transition window based on your historical cycle pattern.'),
  luteal('Luteal Phase', 'Progesterone rises as your cycle prepares for the next phase.');

  const CyclePhase(this.title, this.subtitle);
  final String title;
  final String subtitle;
}

/// Pure domain input for the prediction engine, independent of database/UI classes.
class MenstrualRecordInput {
  const MenstrualRecordInput({
    required this.id,
    required this.startDate,
    this.endDate,
    this.isSpottingOnly = false,
    this.isOngoing = false,
  });

  final String id;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isSpottingOnly;
  final bool isOngoing;

  int? get completedBleedingDuration {
    if (endDate == null || isOngoing || isSpottingOnly) return null;
    final days = FloraDateUtils.daysBetween(startDate, endDate!) + 1;
    return days > 0 ? days : null;
  }
}

class CycleInterval {
  const CycleInterval({
    required this.previousPeriodId,
    required this.currentPeriodId,
    required this.previousStart,
    required this.currentStart,
    required this.lengthDays,
    required this.isValid,
    this.flagReason,
  });

  final String previousPeriodId;
  final String currentPeriodId;
  final DateTime previousStart;
  final DateTime currentStart;
  final int lengthDays;
  final bool isValid;
  final String? flagReason;
}

class CycleVariabilityStats {
  const CycleVariabilityStats({
    required this.arithmeticMean,
    required this.median,
    required this.minCycleLength,
    required this.maxCycleLength,
    required this.sampleStandardDeviation,
    required this.variability,
  });

  final double? arithmeticMean;
  final double? median;
  final int? minCycleLength;
  final int? maxCycleLength;
  final double? sampleStandardDeviation;
  final CycleVariability variability;
}

class HistoricalProcessingResult {
  const HistoricalProcessingResult({
    required this.confirmedPeriods,
    required this.allIntervals,
    required this.validIntervals,
    required this.completedDurations,
    required this.warnings,
    required this.hasMajorDataQualityConcerns,
  });

  final List<MenstrualRecordInput> confirmedPeriods;
  final List<CycleInterval> allIntervals;
  final List<CycleInterval> validIntervals;
  final List<int> completedDurations;
  final List<String> warnings;
  final bool hasMajorDataQualityConcerns;
}

class PredictionResult {
  const PredictionResult({
    required this.predictedNextPeriodDate,
    required this.predictedCycleLength,
    required this.predictedBleedingDuration,
    required this.earliestEstimatedDate,
    required this.latestEstimatedDate,
    required this.cycleVariability,
    required this.confidenceLevel,
    required this.validCycleCount,
    required this.predictionMethod,
    required this.insufficientData,
    required this.stats,
    required this.warnings,
    required this.lastConfirmedPeriodStart,
    required this.isPreliminary,
  });

  final DateTime? predictedNextPeriodDate;
  final int? predictedCycleLength;
  final int? predictedBleedingDuration;
  final DateTime? earliestEstimatedDate;
  final DateTime? latestEstimatedDate;
  final CycleVariability cycleVariability;
  final PredictionConfidence confidenceLevel;
  final int validCycleCount;
  final String predictionMethod;
  final bool insufficientData;
  final CycleVariabilityStats stats;
  final List<String> warnings;
  final DateTime? lastConfirmedPeriodStart;
  final bool isPreliminary;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'predictedNextPeriodDate': predictedNextPeriodDate != null
          ? FloraDateUtils.toIsoDate(predictedNextPeriodDate!)
          : null,
      'predictedCycleLength': predictedCycleLength,
      'predictedBleedingDuration': predictedBleedingDuration,
      'earliestEstimatedDate': earliestEstimatedDate != null
          ? FloraDateUtils.toIsoDate(earliestEstimatedDate!)
          : null,
      'latestEstimatedDate': latestEstimatedDate != null
          ? FloraDateUtils.toIsoDate(latestEstimatedDate!)
          : null,
      'cycleVariability': cycleVariability.shortLabel,
      'confidenceLevel': confidenceLevel.label,
      'validCycleCount': validCycleCount,
      'predictionMethod': predictionMethod,
      'insufficientData': insufficientData,
    };
  }
}
