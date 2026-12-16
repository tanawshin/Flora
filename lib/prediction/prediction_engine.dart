import 'dart:math' as math;

import '../core/constants/app_constants.dart';
import '../core/utils/date_utils.dart';
import 'cycle_calculator.dart';
import 'prediction_models.dart';
import 'variability_analyzer.dart';

/// Top-level standalone prediction function matching the Flora specification.
PredictionResult predictNextPeriod(List<MenstrualRecordInput> menstrualRecords) {
  return PredictionEngine.predictNextPeriod(menstrualRecords);
}

/// Independent, offline-first menstrual period prediction engine.
abstract final class PredictionEngine {
  static PredictionResult predictNextPeriod(
    List<MenstrualRecordInput> menstrualRecords,
  ) {
    final processed = CycleCalculator.processHistory(menstrualRecords);
    final validIntervals = processed.validIntervals;
    final validCount = validIntervals.length;

    // Most recent up to 6 valid cycle lengths (oldest -> newest).
    final recentIntervals = validCount > 6
        ? validIntervals.sublist(validCount - 6)
        : validIntervals;
    final recentLengths = recentIntervals.map((e) => e.lengthDays).toList();
    final stats = VariabilityAnalyzer.analyze(recentLengths);

    // Predicted bleeding duration from up to 6 most recent completed periods.
    final completedDurations = processed.completedDurations;
    final recentDurations = completedDurations.length > 6
        ? completedDurations.sublist(completedDurations.length - 6)
        : completedDurations;
    final int? predictedBleedingDuration = recentDurations.isEmpty
        ? null
        : (recentDurations.reduce((a, b) => a + b) / recentDurations.length)
            .round();

    final lastConfirmedStart = processed.confirmedPeriods.isNotEmpty
        ? processed.confirmedPeriods.last.startDate
        : null;

    // Zero valid cycle intervals: never fabricate a prediction.
    if (validCount == 0 || lastConfirmedStart == null) {
      return PredictionResult(
        predictedNextPeriodDate: null,
        predictedCycleLength: null,
        predictedBleedingDuration: predictedBleedingDuration,
        earliestEstimatedDate: null,
        latestEstimatedDate: null,
        cycleVariability: CycleVariability.insufficient,
        confidenceLevel: PredictionConfidence.insufficient,
        validCycleCount: 0,
        predictionMethod: 'Weighted Moving Average',
        insufficientData: true,
        stats: stats,
        warnings: processed.warnings,
        lastConfirmedPeriodStart: lastConfirmedStart,
        isPreliminary: false,
      );
    }

    // Weighted Moving Average using the most recent weights from [0.05, 0.10, 0.15, 0.20, 0.22, 0.28].
    final n = recentLengths.length;
    final weights = AppConstants.wmaWeights.sublist(
      AppConstants.wmaWeights.length - n,
    );
    var weightedSum = 0.0;
    var weightSum = 0.0;
    for (var i = 0; i < n; i++) {
      weightedSum += recentLengths[i] * weights[i];
      weightSum += weights[i];
    }
    final predictedCycleLength = (weightedSum / weightSum).round();

    // Anchor strictly on the most recent confirmed period start date.
    final predictedNextPeriodDate = FloraDateUtils.addDays(
      lastConfirmedStart,
      predictedCycleLength,
    );

    // Estimated prediction window.
    final int uncertaintyDays;
    if (stats.sampleStandardDeviation == null) {
      // Only 1 valid interval: broader preliminary window.
      uncertaintyDays = 4;
    } else if (validCount < 3) {
      uncertaintyDays = math.max(3, stats.sampleStandardDeviation!.round());
    } else if (stats.variability == CycleVariability.high) {
      uncertaintyDays = math.max(4, stats.sampleStandardDeviation!.round());
    } else {
      uncertaintyDays = math.max(2, stats.sampleStandardDeviation!.round());
    }

    final earliestDate = FloraDateUtils.addDays(
      predictedNextPeriodDate,
      -uncertaintyDays,
    );
    final latestDate = FloraDateUtils.addDays(
      predictedNextPeriodDate,
      uncertaintyDays,
    );

    // Confidence classification.
    final PredictionConfidence confidence;
    if (validCount < 3 ||
        stats.variability == CycleVariability.high ||
        processed.hasMajorDataQualityConcerns) {
      confidence = PredictionConfidence.low;
    } else if (validCount >= 6 &&
        stats.variability == CycleVariability.consistent &&
        !processed.hasMajorDataQualityConcerns) {
      confidence = PredictionConfidence.high;
    } else {
      confidence = PredictionConfidence.medium;
    }

    return PredictionResult(
      predictedNextPeriodDate: predictedNextPeriodDate,
      predictedCycleLength: predictedCycleLength,
      predictedBleedingDuration: predictedBleedingDuration,
      earliestEstimatedDate: earliestDate,
      latestEstimatedDate: latestDate,
      cycleVariability: stats.variability,
      confidenceLevel: confidence,
      validCycleCount: validCount,
      predictionMethod: 'Weighted Moving Average',
      insufficientData: false,
      stats: stats,
      warnings: processed.warnings,
      lastConfirmedPeriodStart: lastConfirmedStart,
      isPreliminary: validCount < 3,
    );
  }

  /// Estimates the user's current cycle day (1-indexed) and rough cycle phase
  /// when at least one confirmed period exists and the day falls within a plausible cycle span.
  static ({int? cycleDay, CyclePhase? phase}) estimateCurrentCycleState({
    required DateTime today,
    required DateTime? lastConfirmedPeriodStart,
    required DateTime? lastConfirmedPeriodEnd,
    required int? predictedCycleLength,
    required int? predictedBleedingDuration,
    required bool isCurrentlyOngoing,
  }) {
    if (lastConfirmedPeriodStart == null) {
      return (cycleDay: null, phase: null);
    }

    final todayNormalized = FloraDateUtils.dateOnly(today);
    final startNormalized = FloraDateUtils.dateOnly(lastConfirmedPeriodStart);
    final delta = FloraDateUtils.daysBetween(startNormalized, todayNormalized);
    if (delta < 0) {
      return (cycleDay: null, phase: null);
    }

    final cycleDay = delta + 1;
    // Do not show a misleading "Day 140" if history is stale (> maxPlausibleCycleDays).
    if (cycleDay > AppConstants.maxPlausibleCycleDays && !isCurrentlyOngoing) {
      return (cycleDay: null, phase: null);
    }

    // Determine menstrual phase first if ongoing or within confirmed/predicted bleeding span.
    if (isCurrentlyOngoing) {
      return (cycleDay: cycleDay, phase: CyclePhase.menstrual);
    }
    if (lastConfirmedPeriodEnd != null &&
        FloraDateUtils.daysBetween(todayNormalized, lastConfirmedPeriodEnd) >=
            0) {
      return (cycleDay: cycleDay, phase: CyclePhase.menstrual);
    }

    final effectiveCycleLen = predictedCycleLength;
    if (effectiveCycleLen == null || effectiveCycleLen <= 0) {
      final bleedLen = predictedBleedingDuration ?? 5;
      if (cycleDay <= bleedLen) {
        return (cycleDay: cycleDay, phase: CyclePhase.menstrual);
      }
      return (cycleDay: cycleDay, phase: null);
    }

    final bleedLen = predictedBleedingDuration ?? 5;
    if (cycleDay <= bleedLen) {
      return (cycleDay: cycleDay, phase: CyclePhase.menstrual);
    }

    // Approximate luteal length ~14 days prior to predicted next start.
    final approxOvulationDay = math.max(bleedLen + 2, effectiveCycleLen - 14);
    if (cycleDay < approxOvulationDay - 1) {
      return (cycleDay: cycleDay, phase: CyclePhase.follicular);
    } else if (cycleDay <= approxOvulationDay + 1) {
      return (cycleDay: cycleDay, phase: CyclePhase.ovulatory);
    } else {
      return (cycleDay: cycleDay, phase: CyclePhase.luteal);
    }
  }
}
