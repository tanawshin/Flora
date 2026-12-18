import 'dart:math' as math;

import '../core/utils/date_utils.dart';
import '../data/models/period_with_days.dart';
import '../prediction/cycle_calculator.dart';
import '../prediction/prediction_models.dart';
import 'pregnancy_models.dart';

/// Component B (Menstrual Cycle Integration) + Component D (Evidence-Based
/// Pregnancy Testing Scheduler). Uses `PredictionResult` and confirmed cycles
/// cleanly without altering `lib/prediction/`.
abstract final class PregnancyTestScheduler {
  /// Builds cycle-timing context, estimated ovulation (~14 days before next period),
  /// and the 6-day estimated fertile window (ovulation - 5 days to ovulation).
  static CycleIntegrationSummary integrateMenstrualCycle({
    required List<PeriodWithDays> periods,
    required PredictionResult prediction,
  }) {
    final inputs = periods
        .map(
          (p) => MenstrualRecordInput(
            id: p.period.id,
            startDate: p.startDate,
            endDate: p.endDate,
            isOngoing: p.isOngoing,
          ),
        )
        .toList();
    final processed = CycleCalculator.processHistory(inputs);
    final cycleLengths = processed.allIntervals.map((e) => e.lengthDays).toList();
    final lastStart = prediction.lastConfirmedPeriodStart ??
        (processed.confirmedPeriods.isNotEmpty
            ? processed.confirmedPeriods.last.startDate
            : null);

    if (prediction.insufficientData ||
        prediction.predictedNextPeriodDate == null ||
        prediction.predictedCycleLength == null ||
        lastStart == null) {
      return CycleIntegrationSummary(
        lastPeriodStartDate: lastStart,
        historicalCycleLengths: cycleLengths,
        averageCycleLength: prediction.stats.arithmeticMean?.round(),
        variabilityLabel: prediction.cycleVariability.shortLabel,
        predictedOvulationDate: null,
        fertileWindowStart: null,
        fertileWindowEnd: null,
        expectedNextPeriodDate: null,
        earliestExpectedPeriodDate: null,
        latestExpectedPeriodDate: null,
        predictionConfidenceLabel: prediction.confidenceLevel.label,
        timingConfidence: CycleTimingConfidence.insufficient,
        notes: [
          'Incomplete menstrual history — cycle predictions cannot estimate ovulation or expected period reliably.',
          'Assessment relies on your intercourse dates, contraception details, and the 21-day testing rule.',
        ],
      );
    }

    final expectedPeriod = prediction.predictedNextPeriodDate!;
    // Estimate ovulation ~14 days prior to predicted next period, clamped after bleeding.
    final approxOvulationDayOffset = math.max(
      (prediction.predictedBleedingDuration ?? 5) + 2,
      prediction.predictedCycleLength! - 14,
    );
    final estimatedOvulation =
        FloraDateUtils.addDays(lastStart, approxOvulationDayOffset);
    // Fertile window: 6-day interval ending on estimated ovulation day.
    final fertileStart = FloraDateUtils.addDays(estimatedOvulation, -5);
    final fertileEnd = estimatedOvulation;

    final isIrregular =
        prediction.cycleVariability == CycleVariability.high ||
            prediction.confidenceLevel == PredictionConfidence.low ||
            prediction.confidenceLevel == PredictionConfidence.insufficient;

    final timingConfidence = isIrregular
        ? CycleTimingConfidence.lowIrregular
        : CycleTimingConfidence.estimatedRegular;

    final notes = <String>[
      'Calendar-estimated ovulation (${FloraDateUtils.formatMedium(estimatedOvulation)}) and fertile window (${FloraDateUtils.formatShort(fertileStart)} – ${FloraDateUtils.formatShort(fertileEnd)}) are estimates, never confirmed ovulation.',
      if (isIrregular)
        'Irregular or limited cycle history lowers cycle-timing confidence; ovulation timing can shift substantially.',
      'Intercourse outside the estimated fertile window is never completely free of pregnancy possibility.',
    ];

    return CycleIntegrationSummary(
      lastPeriodStartDate: lastStart,
      historicalCycleLengths: cycleLengths,
      averageCycleLength: prediction.predictedCycleLength,
      variabilityLabel: prediction.cycleVariability.shortLabel,
      predictedOvulationDate: estimatedOvulation,
      fertileWindowStart: fertileStart,
      fertileWindowEnd: fertileEnd,
      expectedNextPeriodDate: expectedPeriod,
      earliestExpectedPeriodDate: prediction.earliestEstimatedDate,
      latestExpectedPeriodDate: prediction.latestEstimatedDate,
      predictionConfidenceLabel: prediction.confidenceLevel.label,
      timingConfidence: timingConfidence,
      notes: notes,
    );
  }

  /// Calculates testing dates and interprets recorded home/lab pregnancy tests
  /// dynamically whenever intercourse events, tests, or cycles change.
  static ({
    DateTime? latestRelevantExposureDate,
    DateTime? earliestRecommendedTestingDate,
    DateTime? finalRecommendedTestingDate,
    PregnancyTestingStatus status,
    String guidance,
    List<EvaluatedTestEntry> evaluatedTests,
  }) evaluateTestingSchedule({
    required DateTime referenceToday,
    required List<EventAssessmentDetail> eventAssessments,
    required CycleIntegrationSummary cycleSummary,
    required List<PregnancyTestModel> tests,
  }) {
    final today = FloraDateUtils.dateOnly(referenceToday);
    final exposures = eventAssessments.where((e) => e.countsAsExposure).toList()
      ..sort((a, b) => b.occurredDate.compareTo(a.occurredDate));

    final DateTime? latestExposure =
        exposures.isNotEmpty ? exposures.first.occurredDate : null;

    // 21-day rule from latest relevant exposure.
    final DateTime? finalExposureTestDate = latestExposure != null
        ? FloraDateUtils.addDays(latestExposure, 21)
        : null;

    // Earliest testing date:
    // If cycle timing is predictable & expectedPeriod is before 21 days (and at least
    // 14 days post-exposure), earliest test is on/after expectedPeriod; otherwise 21 days.
    final expectedPeriod = cycleSummary.expectedNextPeriodDate;
    final bool cyclePredictable =
        cycleSummary.timingConfidence == CycleTimingConfidence.estimatedRegular &&
            expectedPeriod != null;

    DateTime? earliestTestDate;
    if (latestExposure != null) {
      final min14FromExposure = FloraDateUtils.addDays(latestExposure, 14);
      if (cyclePredictable) {
        final candidate =
            FloraDateUtils.daysBetween(min14FromExposure, expectedPeriod) >= 0
                ? expectedPeriod
                : min14FromExposure;
        earliestTestDate =
            FloraDateUtils.daysBetween(candidate, finalExposureTestDate!) >= 0
                ? candidate
                : finalExposureTestDate;
      } else {
        earliestTestDate = finalExposureTestDate;
      }
    } else if (expectedPeriod != null) {
      earliestTestDate = expectedPeriod;
    }

    final sortedTests = List<PregnancyTestModel>.from(tests)
      ..sort((a, b) => b.testDate.compareTo(a.testDate));

    final evaluatedTests = sortedTests.map((t) {
      final testDay = FloraDateUtils.dateOnly(t.testDate);
      final targetDate = finalExposureTestDate ?? earliestTestDate;
      final bool onOrAfterRecommended = targetDate == null
          ? true
          : FloraDateUtils.daysBetween(targetDate, testDay) >= 0;
      final bool before21Days = latestExposure != null &&
          FloraDateUtils.daysBetween(latestExposure, testDay) < 21;

      final String interpretation;
      switch (t.result) {
        case PregnancyTestResult.positive:
          interpretation =
              'Positive result logged (${FloraDateUtils.formatMedium(testDay)}). A positive pregnancy test strongly indicates pregnancy. Schedule follow-up with a healthcare professional. This app does not verify user-entered results or calculate gestational age.';
          break;
        case PregnancyTestResult.invalid:
        case PregnancyTestResult.unsure:
          interpretation =
              '${t.result.label} test logged (${FloraDateUtils.formatMedium(testDay)}). Repeat the test using a fresh test following the manufacturer\'s instructions (especially checking control line and timing window).';
          break;
        case PregnancyTestResult.negative:
          if (before21Days) {
            final retryDateText = finalExposureTestDate != null
                ? FloraDateUtils.formatMedium(finalExposureTestDate)
                : 'at least 21 days post-exposure';
            interpretation =
                'Performed before 21 days after the latest relevant exposure ($retryDateText). A negative result this early may be a false negative and does not rule out pregnancy; repeat testing on or after $retryDateText.';
          } else if (t.performedAccordingToInstructions == false) {
            interpretation =
                'Negative result logged on/after 21 days, though test instructions were marked not fully followed. Consider repeating a test strictly per manufacturer instructions if unsure.';
          } else {
            interpretation =
                'Negative result logged on or after the recommended 21-day testing date. If your period still does not arrive, repeat a test in a few days or consult a healthcare professional.';
          }
          break;
      }

      return EvaluatedTestEntry(
        test: t,
        performedOnOrAfterRecommendedDate: onOrAfterRecommended,
        performedBefore21DaysFromLatestExposure: before21Days,
        interpretation: interpretation,
      );
    }).toList();

    // Check Rule 6 (Positive test takes clinical follow-up precedence)
    final recentRelevantPositive = evaluatedTests.where((e) {
      if (e.test.result != PregnancyTestResult.positive) return false;
      if (latestExposure == null) return true;
      return FloraDateUtils.daysBetween(latestExposure, e.test.testDate) >= 0;
    }).firstOrNull;

    if (recentRelevantPositive != null) {
      return (
        latestRelevantExposureDate: latestExposure,
        earliestRecommendedTestingDate: earliestTestDate,
        finalRecommendedTestingDate: finalExposureTestDate,
        status: PregnancyTestingStatus.positiveRecorded,
        guidance: recentRelevantPositive.interpretation,
        evaluatedTests: evaluatedTests,
      );
    }

    // Check invalid / unsure latest test
    final latestTest = evaluatedTests.isNotEmpty ? evaluatedTests.first : null;
    final bool hasRecentInvalidAfterExposure = latestTest != null &&
        (latestTest.test.result == PregnancyTestResult.invalid ||
            latestTest.test.result == PregnancyTestResult.unsure) &&
        (latestExposure == null ||
            FloraDateUtils.daysBetween(
                    latestExposure, latestTest.test.testDate) >=
                0);

    if (hasRecentInvalidAfterExposure) {
      return (
        latestRelevantExposureDate: latestExposure,
        earliestRecommendedTestingDate: earliestTestDate,
        finalRecommendedTestingDate: finalExposureTestDate,
        status: PregnancyTestingStatus.repeatRecommended,
        guidance: latestTest.interpretation,
        evaluatedTests: evaluatedTests,
      );
    }

    // Check if expected period is missed (strictly after predicted window/date)
    final missedThresholdDate =
        cycleSummary.latestExpectedPeriodDate ?? cycleSummary.expectedNextPeriodDate;
    final bool periodMissed = missedThresholdDate != null &&
        FloraDateUtils.daysBetween(missedThresholdDate, today) > 0 &&
        (cycleSummary.lastPeriodStartDate == null ||
            FloraDateUtils.daysBetween(
                    cycleSummary.lastPeriodStartDate!, missedThresholdDate) >
                0);

    // Did user take a negative test AFTER latest exposure?
    final latestNegativeAfterExposure = evaluatedTests.where((e) {
      if (e.test.result != PregnancyTestResult.negative) return false;
      if (latestExposure == null) return true;
      return FloraDateUtils.daysBetween(latestExposure, e.test.testDate) >= 0;
    }).firstOrNull;

    if (latestExposure == null) {
      if (periodMissed) {
        return (
          latestRelevantExposureDate: null,
          earliestRecommendedTestingDate: earliestTestDate,
          finalRecommendedTestingDate: null,
          status: PregnancyTestingStatus.testingRecommendedNow,
          guidance:
              'Your expected period date has passed based on cycle history. Taking a home pregnancy test can help clarify whether pregnancy is present if any sexual activity occurred.',
          evaluatedTests: evaluatedTests,
        );
      }
      return (
        latestRelevantExposureDate: null,
        earliestRecommendedTestingDate: null,
        finalRecommendedTestingDate: null,
        status: PregnancyTestingStatus.notNeededYet,
        guidance:
            'No concerning exposure is identified from your recorded entries. Remember that no contraceptive is 100% effective—if a period is missed, consider taking a home pregnancy test.',
        evaluatedTests: evaluatedTests,
      );
    }

    final daysSinceLatest = FloraDateUtils.daysBetween(latestExposure, today);

    // Rule 5: Negative test recorded -> evaluate if early (< 21 days) or missed period persists
    if (latestNegativeAfterExposure != null) {
      if (latestNegativeAfterExposure.performedBefore21DaysFromLatestExposure) {
        return (
          latestRelevantExposureDate: latestExposure,
          earliestRecommendedTestingDate: earliestTestDate,
          finalRecommendedTestingDate: finalExposureTestDate,
          status: PregnancyTestingStatus.tooEarlyNegativeCaution,
          guidance:
              'A negative test before ${FloraDateUtils.formatMedium(finalExposureTestDate!)} (21 days after your latest relevant exposure) may be too early to rule out pregnancy. Repeat testing on or after ${FloraDateUtils.formatMedium(finalExposureTestDate)} is recommended.',
          evaluatedTests: evaluatedTests,
        );
      }
      if (periodMissed) {
        return (
          latestRelevantExposureDate: latestExposure,
          earliestRecommendedTestingDate: earliestTestDate,
          finalRecommendedTestingDate: finalExposureTestDate,
          status: PregnancyTestingStatus.repeatRecommended,
          guidance:
              'Although your test on ${FloraDateUtils.formatMedium(latestNegativeAfterExposure.test.testDate)} was negative, your expected period remains absent. Consider repeating a test in a few days or consulting a healthcare professional.',
          evaluatedTests: evaluatedTests,
        );
      }
      return (
        latestRelevantExposureDate: latestExposure,
        earliestRecommendedTestingDate: earliestTestDate,
        finalRecommendedTestingDate: finalExposureTestDate,
        status: PregnancyTestingStatus.negativeOnTime,
        guidance:
            'Your negative test was performed at least 21 days after the most recent relevant exposure. If your expected period later does not arrive, repeat a test after a few days or seek medical advice.',
        evaluatedTests: evaluatedTests,
      );
    }

    // No test logged since latest exposure yet:
    // Rule 1: Missed expected period
    if (periodMissed) {
      return (
        latestRelevantExposureDate: latestExposure,
        earliestRecommendedTestingDate: earliestTestDate,
        finalRecommendedTestingDate: finalExposureTestDate,
        status: PregnancyTestingStatus.testingRecommendedNow,
        guidance: daysSinceLatest < 21 && finalExposureTestDate != null
            ? 'Your expected period has been missed, so taking a pregnancy test now is recommended. Because fewer than 21 days have passed since ${FloraDateUtils.formatMedium(latestExposure)}, repeat testing on or after ${FloraDateUtils.formatMedium(finalExposureTestDate)} if the initial result is negative.'
            : 'Your expected period has passed and testing is recommended now.',
        evaluatedTests: evaluatedTests,
      );
    }

    // Rule 2 & Rule 4: >= 21 days since latest exposure
    if (daysSinceLatest >= 21) {
      return (
        latestRelevantExposureDate: latestExposure,
        earliestRecommendedTestingDate: earliestTestDate,
        finalRecommendedTestingDate: finalExposureTestDate,
        status: PregnancyTestingStatus.testingRecommendedNow,
        guidance:
            'At least 21 days have passed since your most recent relevant exposure (${FloraDateUtils.formatMedium(latestExposure)}). Taking a pregnancy test now provides high reliability.',
        evaluatedTests: evaluatedTests,
      );
    }

    // Rule 3: < 21 days and period not missed yet
    final daysRemaining = 21 - daysSinceLatest;
    return (
      latestRelevantExposureDate: latestExposure,
      earliestRecommendedTestingDate: earliestTestDate,
      finalRecommendedTestingDate: finalExposureTestDate,
      status: PregnancyTestingStatus.tooEarly,
      guidance:
          'Only $daysSinceLatest day(s) have passed since ${FloraDateUtils.formatMedium(latestExposure)} and your expected period has not been missed yet. A negative test right now may be too early to exclude pregnancy. Final recommended test date (21-day rule): ${FloraDateUtils.formatMedium(finalExposureTestDate!)} ($daysRemaining day(s) from today).',
      evaluatedTests: evaluatedTests,
    );
  }
}
