import 'dart:math' as math;

import '../core/utils/date_utils.dart';
import '../data/models/period_with_days.dart';
import '../prediction/cycle_calculator.dart';
import '../prediction/prediction_models.dart';
import 'fertility_models.dart';

/// Scientifically cautious Ovulation & Fertility estimation engine.
///
/// Design invariants:
/// 1. Consumes Flora's existing [PredictionResult] and [PeriodWithDays] read-only
///    without altering `lib/prediction/`.
/// 2. NEVER assumes ovulation automatically occurs on Cycle Day 14; instead
///    computes expected mid-cycle ovulation backwards from the personalized
///    predicted cycle length (`cycleLength - estimatedLutealLength`), and
///    adjusts window uncertainty for variable/irregular cycles.
/// 3. Strictly separates **estimated upcoming ovulation** (calendar-based) from
///    **retrospective possible ovulation** (3-over-6 BBT thermal rise, LH surge,
///    or peak fertile mucus).
/// 4. Never claims calendar confirmation, unsupported accuracy percentages, or
///    contraceptive reliability.
abstract final class FertilityEstimator {
  static const String scientificLimitationNotice =
      'Scientific limitations: Calendar-based ovulation and fertile-window dates are estimates—not confirmed biological events. Ovulation timing shifts frequently from cycle to cycle, even in regular cycles. Do not rely on calendar or fertility predictions alone as contraception or to confirm ovulation.';

  static FertilityEstimate estimate({
    required List<PeriodWithDays> periods,
    required PredictionResult prediction,
    required List<FertilityObservationModel> observations,
    int? preferredCycleLength,
    DateTime? todayOverride,
  }) {
    final today = FloraDateUtils.dateOnly(todayOverride ?? DateTime.now());
    final processed = CycleCalculator.processHistory(
      periods.map((p) => p.toPredictionInput()).toList(),
    );

    final sortedObs = List<FertilityObservationModel>.from(observations)
      ..sort((a, b) => a.date.compareTo(b.date));

    // Analyze recorded BBT shift & recent biological signs independently of
    // whether menstrual period logs are sufficient.
    final bbtSummary = analyzeBbtThermalShift(sortedObs);

    final latestCycleStart = processed.confirmedPeriods.isNotEmpty
        ? processed.confirmedPeriods.last.startDate
        : prediction.lastConfirmedPeriodStart;

    final recentObsCutoff = latestCycleStart ?? FloraDateUtils.addDays(today, -35);
    final cycleObs = sortedObs
        .where((o) => !o.date.isBefore(recentObsCutoff))
        .toList();

    DateTime? recentPositiveLhDate;
    DateTime? recentPeakMucusDate;
    for (final obs in cycleObs.reversed) {
      if (recentPositiveLhDate == null &&
          obs.ovulationTestResult == OvulationTestResult.positive) {
        recentPositiveLhDate = obs.date;
      }
      if (recentPeakMucusDate == null &&
          (obs.cervicalMucus?.isFertileQuality ?? false)) {
        recentPeakMucusDate = obs.date;
      }
    }

    // Separate retrospective biological indicator (never claimed from a single
    // isolated BBT spike; prefers 3-over-6 thermal shift, optionally anchored by
    // prior LH surge or peak mucus).
    DateTime? retrospectiveOvulationDate;
    String? retrospectiveBasis;
    if (bbtSummary.shiftDetected && bbtSummary.shiftDate != null) {
      // Thermal shift typically begins the day after ovulation.
      retrospectiveOvulationDate =
          FloraDateUtils.addDays(bbtSummary.shiftDate!, -1);
      final extras = <String>[
        '3-over-6 BBT thermal rise detected starting ${FloraDateUtils.formatMedium(bbtSummary.shiftDate!)}',
      ];
      if (recentPositiveLhDate != null) {
        extras.add(
          'supported by positive LH test on ${FloraDateUtils.formatMedium(recentPositiveLhDate)}',
        );
      }
      if (recentPeakMucusDate != null) {
        extras.add(
          'fertile cervical mucus noted around ${FloraDateUtils.formatMedium(recentPeakMucusDate)}',
        );
      }
      retrospectiveBasis =
          'Retrospective possible ovulation shift: ${extras.join('; ')}.';
    } else if (recentPositiveLhDate != null && recentPeakMucusDate != null) {
      retrospectiveOvulationDate =
          FloraDateUtils.addDays(recentPositiveLhDate, 1);
      retrospectiveBasis =
          'Positive LH test (${FloraDateUtils.formatMedium(recentPositiveLhDate)}) paired with fertile cervical mucus (${FloraDateUtils.formatMedium(recentPeakMucusDate)}). Without a sustained BBT shift, ovulation timing remains a retrospective estimate.';
    } else if (recentPositiveLhDate != null) {
      retrospectiveBasis =
          'Positive LH test recorded on ${FloraDateUtils.formatMedium(recentPositiveLhDate)} suggests an LH surge, which typically precedes ovulation by ~24–36 hours when followed by a sustained thermal shift.';
    }

    if (latestCycleStart == null) {
      return FertilityEstimate(
        insufficientData: true,
        currentPhase: ReproductivePhase.insufficient,
        uncertaintyLevel: FertilityUncertaintyLevel.insufficient,
        retrospectivePossibleOvulationDate: retrospectiveOvulationDate,
        retrospectiveBasis: retrospectiveBasis,
        bbtShiftSummary: bbtSummary,
        recentPositiveLhDate: recentPositiveLhDate,
        recentPeakMucusDate: recentPeakMucusDate,
        guidanceSummary:
            'No confirmed period history yet. Log your recent period to estimate upcoming cycle phases, or continue recording daily BBT, cervical mucus, and LH tests.',
        uncertaintyExplanation:
            'Cycle history is required before calendar-based ovulation or fertile-window estimates can be displayed.',
        scientificLimitationNotice: scientificLimitationNotice,
        emptyStateReason:
            'Log at least one confirmed period start date to compute cycle phase and fertile-window estimates.',
      );
    }

    // Determine personalized cycle length WITHOUT defaulting ovulation to Day 14.
    final int? effectiveCycleLen = prediction.predictedCycleLength ??
        (processed.validIntervals.isNotEmpty
            ? processed.validIntervals.last.lengthDays
            : preferredCycleLength);

    if (effectiveCycleLen == null) {
      return FertilityEstimate(
        insufficientData: true,
        currentPhase: ReproductivePhase.insufficient,
        uncertaintyLevel: FertilityUncertaintyLevel.insufficient,
        retrospectivePossibleOvulationDate: retrospectiveOvulationDate,
        retrospectiveBasis: retrospectiveBasis,
        bbtShiftSummary: bbtSummary,
        recentPositiveLhDate: recentPositiveLhDate,
        recentPeakMucusDate: recentPeakMucusDate,
        guidanceSummary:
            'Only partial cycle information is available so far. Once you have at least 2 period start dates or a preferred cycle length, Flora can estimate your follicular, ovulatory, and luteal windows.',
        uncertaintyExplanation:
            'Insufficient completed cycles to estimate individual follicular/luteal lengths safely.',
        scientificLimitationNotice: scientificLimitationNotice,
        emptyStateReason:
            'At least one completed cycle interval (2 period starts) or a set typical cycle length is needed.',
      );
    }

    // Estimate luteal phase (typically ~13–14 days, or ~12 for very short cycles)
    // and place estimated ovulation relative to the upcoming predicted period—
    // NEVER naively at `latestCycleStart + 14`.
    final int estimatedLutealDays = effectiveCycleLen <= 23
        ? 11
        : (effectiveCycleLen <= 25 ? 12 : 14);
    final int follicularOffsetFromStart =
        math.max(8, effectiveCycleLen - estimatedLutealDays);

    final nextExpectedStart = prediction.predictedNextPeriodDate ??
        FloraDateUtils.addDays(latestCycleStart, effectiveCycleLen);

    // Choose which cycle frame contains `today` (current active cycle vs. next
    // cycle if already past nextExpectedStart).
    final DateTime anchorStart;
    final DateTime anchorNextEnd;
    if (!today.isBefore(nextExpectedStart)) {
      anchorStart = nextExpectedStart;
      anchorNextEnd = FloraDateUtils.addDays(nextExpectedStart, effectiveCycleLen);
    } else {
      anchorStart = latestCycleStart;
      anchorNextEnd = nextExpectedStart;
    }

    final estimatedOvulation =
        FloraDateUtils.addDays(anchorStart, follicularOffsetFromStart);

    // Uncertainty level and window breadth based on personal cycle variability.
    final stats = prediction.stats;
    final sd = stats.sampleStandardDeviation;
    final FertilityUncertaintyLevel uncertaintyLevel;
    final int uncertaintyWindowDays;
    final int preOvuBuffer;
    final int postOvuBuffer;

    if (prediction.validCycleCount < 2 || prediction.isPreliminary) {
      uncertaintyLevel = FertilityUncertaintyLevel.high;
      uncertaintyWindowDays = 5;
      preOvuBuffer = 6;
      postOvuBuffer = 2;
    } else if (stats.variability == CycleVariability.high ||
        (sd != null && sd > 7.0)) {
      uncertaintyLevel = FertilityUncertaintyLevel.high;
      uncertaintyWindowDays = 6;
      preOvuBuffer = 6;
      postOvuBuffer = 3;
    } else if (stats.variability == CycleVariability.moderate ||
        (sd != null && sd >= 3.0)) {
      uncertaintyLevel = FertilityUncertaintyLevel.moderate;
      uncertaintyWindowDays = 3;
      preOvuBuffer = 5;
      postOvuBuffer = 2;
    } else {
      uncertaintyLevel = FertilityUncertaintyLevel.low;
      uncertaintyWindowDays = 2;
      preOvuBuffer = 5;
      postOvuBuffer = 1;
    }

    // If multi-cycle min/max span shows wider variability (classical
    // shortest - 19 .. longest - 11 heuristic), expand boundaries cautiously
    // within current cycle limits.
    DateTime fertileStart =
        FloraDateUtils.addDays(estimatedOvulation, -preOvuBuffer);
    DateTime fertileEnd =
        FloraDateUtils.addDays(estimatedOvulation, postOvuBuffer);

    if (stats.minCycleLength != null &&
        stats.maxCycleLength != null &&
        processed.validIntervals.length >= 2) {
      final minOffset = math.max(5, stats.minCycleLength! - 19);
      final maxOffset =
          math.min(effectiveCycleLen - 8, stats.maxCycleLength! - 11);
      final varStart = FloraDateUtils.addDays(anchorStart, minOffset);
      final varEnd = FloraDateUtils.addDays(anchorStart, maxOffset);
      if (varStart.isBefore(fertileStart)) fertileStart = varStart;
      if (varEnd.isAfter(fertileEnd)) fertileEnd = varEnd;
    }

    // Keep fertileStart after day 3 of bleeding start so boundaries remain clear.
    final earliestSensible = FloraDateUtils.addDays(anchorStart, 4);
    if (fertileStart.isBefore(earliestSensible)) {
      fertileStart = earliestSensible;
    }

    // Determine bleeding end of latest confirmed period for phase labeling.
    final latestConfirmed = processed.confirmedPeriods.isNotEmpty
        ? processed.confirmedPeriods.last
        : null;
    final int bleedLen = latestConfirmed?.completedBleedingDuration ??
        prediction.predictedBleedingDuration ??
        5;
    final bleedingEnd = FloraDateUtils.addDays(anchorStart, bleedLen - 1);

    // Phase date boundaries:
    // Follicular: anchorStart -> estimatedOvulation - 1
    // Luteal: estimatedOvulation + 1 -> anchorNextEnd - 1
    final follicularStart = anchorStart;
    final follicularEnd = FloraDateUtils.addDays(estimatedOvulation, -1);
    final lutealStart = FloraDateUtils.addDays(estimatedOvulation, 1);
    final lutealEnd = FloraDateUtils.addDays(anchorNextEnd, -1);

    // Current biological phase for `today`.
    final ReproductivePhase currentPhase;
    if (!today.isBefore(anchorStart) && !today.isAfter(bleedingEnd)) {
      currentPhase = ReproductivePhase.menstrual;
    } else if (!today.isBefore(fertileStart) && !today.isAfter(fertileEnd)) {
      currentPhase = ReproductivePhase.ovulatoryWindow;
    } else if (today.isBefore(fertileStart)) {
      currentPhase = ReproductivePhase.follicular;
    } else {
      currentPhase = ReproductivePhase.luteal;
    }

    final uncertaintyMsg = switch (uncertaintyLevel) {
      FertilityUncertaintyLevel.insufficient =>
        'Insufficient cycle history for individualized fertility estimates.',
      FertilityUncertaintyLevel.low =>
        'Your recorded cycles are relatively consistent (estimated window uncertainty ±$uncertaintyWindowDays days).',
      FertilityUncertaintyLevel.moderate =>
        'Moderate cycle variability was observed—ovulation timing may shift by ±$uncertaintyWindowDays or more days.',
      FertilityUncertaintyLevel.high =>
        'High variability or limited cycle history means ovulation could occur substantially earlier or later than estimated (±$uncertaintyWindowDays+ days).',
    };

    final guidance =
        'Based on an estimated ~$effectiveCycleLen-day cycle (not a fixed Day-14 assumption), estimated ovulation falls around ${FloraDateUtils.formatMedium(estimatedOvulation)} (cycle day ${follicularOffsetFromStart + 1}).';

    return FertilityEstimate(
      insufficientData: false,
      currentPhase: currentPhase,
      uncertaintyLevel: uncertaintyLevel,
      estimatedOvulationDate: estimatedOvulation,
      fertileWindowStart: fertileStart,
      fertileWindowEnd: fertileEnd,
      follicularPhaseStart: follicularStart,
      follicularPhaseEnd: follicularEnd,
      lutealPhaseStart: lutealStart,
      lutealPhaseEnd: lutealEnd,
      estimatedCycleLengthDays: effectiveCycleLen,
      estimatedLutealLengthDays: estimatedLutealDays,
      uncertaintyWindowDays: uncertaintyWindowDays,
      retrospectivePossibleOvulationDate: retrospectiveOvulationDate,
      retrospectiveBasis: retrospectiveBasis,
      bbtShiftSummary: bbtSummary,
      recentPositiveLhDate: recentPositiveLhDate,
      recentPeakMucusDate: recentPeakMucusDate,
      guidanceSummary: guidance,
      uncertaintyExplanation: uncertaintyMsg,
      scientificLimitationNotice: scientificLimitationNotice,
    );
  }

  /// Evaluates sorted [observations] for a classic 3-over-6 Basal Body
  /// Temperature thermal shift: at least 6 baseline readings followed by at
  /// least 3 consecutive elevated readings at least 0.2°C (~0.36°F) above the
  /// highest temperature in the preceding 6 readings.
  /// One isolated high reading NEVER triggers shift detection.
  static BbtThermalShiftSummary analyzeBbtThermalShift(
    List<FertilityObservationModel> sortedObservations,
  ) {
    final readings = <(DateTime date, double celsius)>[];
    for (final obs in sortedObservations) {
      final c = obs.bbtCelsius;
      if (c != null) {
        readings.add((obs.date, c));
      }
    }

    if (readings.length < 9) {
      return BbtThermalShiftSummary(
        shiftDetected: false,
        readingCount: readings.length,
        explanation: readings.isEmpty
            ? 'No Basal Body Temperature readings recorded yet.'
            : 'Recorded ${readings.length} BBT reading(s). Identifying a possible retrospective 3-over-6 thermal shift requires at least 6 baseline temperatures followed by 3 consecutive elevated readings (~0.2°C / 0.36°F higher). Single readings never confirm ovulation.',
      );
    }

    // Scan chronologically; keep the most recent clear 3-over-6 thermal shift.
    DateTime? detectedDate;
    double? detectedBaselineHigh;
    double? detectedElevatedAvg;

    for (var i = 6; i <= readings.length - 3; i++) {
      // Ensure readings are within a reasonable contiguous window (<= 16 days
      // span for the 9 readings) so stale months don't combine artificially.
      final spanDays =
          FloraDateUtils.daysBetween(readings[i - 6].$1, readings[i + 2].$1);
      if (spanDays > 18) continue;

      var baselineHigh = readings[i - 6].$2;
      for (var b = i - 5; b < i; b++) {
        if (readings[b].$2 > baselineHigh) baselineHigh = readings[b].$2;
      }

      const thresholdDeltaC = 0.20;
      final r0 = readings[i].$2;
      final r1 = readings[i + 1].$2;
      final r2 = readings[i + 2].$2;

      if (r0 >= baselineHigh + thresholdDeltaC &&
          r1 >= baselineHigh + thresholdDeltaC &&
          r2 >= baselineHigh + thresholdDeltaC) {
        detectedDate = readings[i].$1;
        detectedBaselineHigh = baselineHigh;
        detectedElevatedAvg = (r0 + r1 + r2) / 3.0;
      }
    }

    if (detectedDate == null) {
      return BbtThermalShiftSummary(
        shiftDetected: false,
        readingCount: readings.length,
        explanation:
            'No sustained 3-over-6 thermal shift identified across ${readings.length} BBT readings yet. Temperature dips or single spikes are not treated as ovulation confirmation.',
      );
    }

    return BbtThermalShiftSummary(
      shiftDetected: true,
      shiftDate: detectedDate,
      baselineCelsius: detectedBaselineHigh,
      elevatedAverageCelsius: detectedElevatedAvg,
      readingCount: readings.length,
      explanation:
          'Possible retrospective BBT shift identified starting ${FloraDateUtils.formatMedium(detectedDate)} (3 consecutive temperatures >= 0.2°C above the prior 6-reading high of ${detectedBaselineHigh!.toStringAsFixed(2)} °C).',
    );
  }
}
