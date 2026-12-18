import '../core/utils/date_utils.dart';
import '../data/models/period_with_days.dart';
import '../prediction/prediction_models.dart';
import 'pregnancy_models.dart';
import 'pregnancy_risk_rules.dart';
import 'pregnancy_test_scheduler.dart';

/// Modular, deterministic clinical decision-support service orchestrating:
/// - Component A: Exposure Assessment (per event)
/// - Component B: Menstrual Cycle Integration
/// - Component C: Emergency Contraception Guidance (120h priority)
/// - Component D: Pregnancy Testing Scheduler (21-day & missed-period rules)
abstract final class PregnancyAssessmentService {
  static const String persistentDisclaimer =
      'Flora\'s Pregnancy Assessment provides informational guidance based on the information you enter. It cannot confirm or rule out pregnancy. A pregnancy test is required for pregnancy detection, and medical advice should be sought when appropriate.';

  static const String urgentSafetyMessage =
      'Urgent safety note: Seek prompt emergency medical care if you experience severe abdominal or pelvic pain (especially one-sided), fainting, severe dizziness, or unusually heavy vaginal bleeding when pregnancy is possible.';

  static const String emergencyContraceptionBanner =
      'Emergency contraception may still be an option. It works best when used as soon as possible. Please contact a qualified healthcare provider or pharmacist promptly.';

  static PregnancyAssessmentReport assess({
    required List<IntercourseEventModel> intercourseEvents,
    required List<EmergencyContraceptionModel> emergencyContraceptionRecords,
    required List<PregnancyTestModel> pregnancyTests,
    required List<PeriodWithDays> periods,
    required PredictionResult prediction,
    DateTime? referenceNow,
  }) {
    final now = referenceNow ?? DateTime.now();
    final today = FloraDateUtils.dateOnly(now);

    // Component B: Menstrual Cycle Integration (never blocks EC guidance).
    final cycleSummary = PregnancyTestScheduler.integrateMenstrualCycle(
      periods: periods,
      prediction: prediction,
    );

    // Sort events newest -> oldest for evaluation & summary.
    final sortedEvents = List<IntercourseEventModel>.from(intercourseEvents)
      ..sort((a, b) => b.occurredDate.compareTo(a.occurredDate));

    // Component A: Evaluate every intercourse event independently.
    final assessments = sortedEvents
        .map(
          (event) => PregnancyRiskRules.assessEvent(
            event: event,
            referenceNow: now,
            fertileWindowStart: cycleSummary.fertileWindowStart,
            fertileWindowEnd: cycleSummary.fertileWindowEnd,
          ),
        )
        .toList();

    final relevantExposures =
        assessments.where((a) => a.countsAsExposure).toList();
    final failureCount = assessments.where((a) => a.failureReported).length;
    final iudConsultationNeeded =
        assessments.any((a) => a.requiresProfessionalIudEvaluation);

    // Overall exposure & reliability aggregation.
    final ExposureClassification overallExposure;
    if (assessments.any(
      (a) =>
          a.classification == ExposureClassification.elevatedFailureExposure,
    )) {
      overallExposure = ExposureClassification.elevatedFailureExposure;
    } else if (assessments.any(
      (a) => a.classification == ExposureClassification.possibleExposure,
    )) {
      overallExposure = ExposureClassification.possibleExposure;
    } else if (assessments.any(
      (a) => a.classification == ExposureClassification.loweredExposure,
    )) {
      overallExposure = ExposureClassification.loweredExposure;
    } else {
      overallExposure = ExposureClassification.noConcerningExposure;
    }

    final ContraceptiveReliability overallReliability;
    if (assessments.isEmpty) {
      overallReliability = ContraceptiveReliability.notApplicable;
    } else if (assessments.any(
      (a) => a.reliability == ContraceptiveReliability.compromisedOrFailure,
    )) {
      overallReliability = ContraceptiveReliability.compromisedOrFailure;
    } else if (assessments.any(
      (a) => a.reliability == ContraceptiveReliability.noneUsed,
    )) {
      overallReliability = ContraceptiveReliability.noneUsed;
    } else if (assessments.any(
      (a) => a.reliability == ContraceptiveReliability.imperfectMethod,
    )) {
      overallReliability = ContraceptiveReliability.imperfectMethod;
    } else if (assessments.any(
      (a) => a.reliability == ContraceptiveReliability.reliableAndConsistent,
    )) {
      overallReliability = ContraceptiveReliability.reliableAndConsistent;
    } else {
      overallReliability = ContraceptiveReliability.notApplicable;
    }

    final recordedMethods = <ContraceptionMethod>{};
    for (final ev in sortedEvents) {
      recordedMethods.add(
        ev.contraceptionUsed
            ? ev.contraceptiveMethod
            : ContraceptionMethod.noContraception,
      );
    }

    // Component C: Emergency Contraception Guidance (120h window priority).
    final recentUnprotectedOrFailure =
        relevantExposures.where((a) => a.within120Hours).toList();
    final ecTimeSensitive = recentUnprotectedOrFailure.isNotEmpty;
    final ecNotes = <String>[];
    if (ecTimeSensitive) {
      ecNotes.add(
        'Levonorgestrel emergency contraceptive pills are most effective when taken as early as possible (generally within 72 hours / 3 days, with declining efficacy afterward).',
      );
      ecNotes.add(
        'Ulipristal acetate emergency contraceptive pills can be used within 120 hours (5 days) after unprotected intercourse or contraceptive failure.',
      );
      ecNotes.add(
        'A copper IUD may be inserted as emergency contraception within 5 days (120 hours) in appropriate clinical circumstances.',
      );
    }

    // Inspect recorded EC entries for vomiting or subsequent unprotected intercourse.
    final sortedEc =
        List<EmergencyContraceptionModel>.from(emergencyContraceptionRecords)
          ..sort((a, b) => b.takenDate.compareTo(a.takenDate));
    for (final ec in sortedEc) {
      final elapsed = ec.hoursElapsedSinceIntercourse;
      final elapsedLabel =
          elapsed != null ? ' (~${elapsed}h after intercourse)' : '';
      ecNotes.add(
        'Recorded EC (${ec.method.label}) on ${FloraDateUtils.formatMedium(ec.takenDate)}$elapsedLabel. Emergency contraception reduces risk but does not guarantee pregnancy prevention; follow the 21-day testing schedule.',
      );
      if (ec.vomitedAfterTaking == true) {
        ecNotes.add(
          'Vomiting shortly after taking an emergency contraceptive pill can prevent absorption—contact a pharmacist or clinician promptly regarding whether a repeat dose or alternative is needed.',
        );
      }
      if (ec.additionalUnprotectedIntercourseAfter) {
        ecNotes.add(
          'Additional unprotected intercourse after taking emergency contraception creates new exposure that requires fresh clinical guidance and updated testing timing.',
        );
      }
    }

    // Component D: Pregnancy Testing Scheduler.
    final testingEval = PregnancyTestScheduler.evaluateTestingSchedule(
      referenceToday: today,
      eventAssessments: assessments,
      cycleSummary: cycleSummary,
      tests: pregnancyTests,
    );

    // Recommended Next Step labels (exact required vocabulary).
    final nextSteps = <String>[];
    if (relevantExposures.isEmpty && !cycleSummary.notes.contains('missed')) {
      if (testingEval.status != PregnancyTestingStatus.positiveRecorded &&
          testingEval.status != PregnancyTestingStatus.testingRecommendedNow) {
        nextSteps.add('No concerning exposure identified from the recorded information.');
      }
    }
    if (relevantExposures.isNotEmpty) {
      nextSteps.add('Possible pregnancy exposure.');
    }
    if (failureCount > 0) {
      nextSteps.add('Contraceptive failure reported.');
    }
    if (ecTimeSensitive) {
      nextSteps.add('Emergency contraception information may be time-sensitive.');
    }
    switch (testingEval.status) {
      case PregnancyTestingStatus.testingRecommendedNow:
        nextSteps.add('Pregnancy testing recommended now.');
        break;
      case PregnancyTestingStatus.tooEarly:
        nextSteps.add('Testing may be too early.');
        break;
      case PregnancyTestingStatus.tooEarlyNegativeCaution:
        nextSteps.add('Testing may be too early.');
        nextSteps.add('Repeat testing recommended.');
        break;
      case PregnancyTestingStatus.repeatRecommended:
        nextSteps.add('Repeat testing recommended.');
        break;
      case PregnancyTestingStatus.positiveRecorded:
        nextSteps.add('Professional medical consultation recommended.');
        break;
      case PregnancyTestingStatus.negativeOnTime:
      case PregnancyTestingStatus.notNeededYet:
        break;
    }

    final bool consultRecommended = iudConsultationNeeded ||
        testingEval.status == PregnancyTestingStatus.positiveRecorded ||
        sortedEc.any((e) => e.vomitedAfterTaking == true);
    if (consultRecommended &&
        !nextSteps.contains('Professional medical consultation recommended.')) {
      nextSteps.add('Professional medical consultation recommended.');
    }

    // Traceable explanations.
    final explanations = <String>[
      for (final a in assessments)
        '${FloraDateUtils.formatMedium(a.occurredDate)}: ${a.ruleExplanation}',
      ...cycleSummary.notes,
    ];

    // Visual chronological timeline (events, failures, EC, expected period, test dates, recorded tests).
    final timeline = <TimelineEventItem>[];
    for (final a in assessments) {
      timeline.add(
        TimelineEventItem(
          date: a.occurredDate,
          kind: a.failureReported
              ? TimelineEventKind.contraceptiveFailure
              : TimelineEventKind.intercourse,
          title: a.failureReported
              ? 'Contraceptive failure reported (${a.contraceptiveMethod.label})'
              : 'Intercourse (${a.contraceptiveMethod.label})',
          subtitle: a.classification.label,
        ),
      );
    }
    for (final ec in sortedEc) {
      timeline.add(
        TimelineEventItem(
          date: FloraDateUtils.dateOnly(ec.takenDate),
          kind: TimelineEventKind.emergencyContraception,
          title: 'Emergency contraception: ${ec.method.label}',
          subtitle: ec.hoursElapsedSinceIntercourse != null
              ? '${ec.hoursElapsedSinceIntercourse}h elapsed'
              : 'Recorded date',
        ),
      );
    }
    if (cycleSummary.expectedNextPeriodDate != null) {
      timeline.add(
        TimelineEventItem(
          date: cycleSummary.expectedNextPeriodDate!,
          kind: TimelineEventKind.expectedPeriod,
          title: 'Expected next period',
          subtitle: 'Cycle prediction confidence: ${cycleSummary.predictionConfidenceLabel}',
        ),
      );
    }
    if (testingEval.earliestRecommendedTestingDate != null &&
        testingEval.finalRecommendedTestingDate != null &&
        !FloraDateUtils.isSameDay(
          testingEval.earliestRecommendedTestingDate!,
          testingEval.finalRecommendedTestingDate!,
        )) {
      timeline.add(
        TimelineEventItem(
          date: testingEval.earliestRecommendedTestingDate!,
          kind: TimelineEventKind.earliestRecommendedTest,
          title: 'Earliest recommended testing date',
          subtitle: 'Wait until 21 days post-exposure to confirm an early negative',
        ),
      );
    }
    if (testingEval.finalRecommendedTestingDate != null) {
      timeline.add(
        TimelineEventItem(
          date: testingEval.finalRecommendedTestingDate!,
          kind: TimelineEventKind.finalRecommendedTest,
          title: 'Final recommended testing date (21-day rule)',
          subtitle:
              '21 days after latest relevant exposure (${FloraDateUtils.formatMedium(testingEval.latestRelevantExposureDate!)})',
        ),
      );
    }
    for (final t in testingEval.evaluatedTests) {
      timeline.add(
        TimelineEventItem(
          date: FloraDateUtils.dateOnly(t.test.testDate),
          kind: TimelineEventKind.recordedTest,
          title: '${t.test.testType.label}: ${t.test.result.label}',
          subtitle: t.performedOnOrAfterRecommendedDate
              ? 'On or after recommended testing date'
              : 'Before recommended testing date',
        ),
      );
    }
    timeline.sort((a, b) => a.date.compareTo(b.date));

    return PregnancyAssessmentReport(
      assessedAt: now,
      eventAssessments: assessments,
      relevantExposureCount: relevantExposures.length,
      contraceptiveFailureCount: failureCount,
      recordedMethods: recordedMethods.toList(),
      overallExposure: overallExposure,
      overallReliability: overallReliability,
      cycleSummary: cycleSummary,
      ecTimeSensitive: ecTimeSensitive,
      ecGuidanceNotes: ecNotes,
      ecBannerText: ecTimeSensitive ? emergencyContraceptionBanner : null,
      latestRelevantExposureDate: testingEval.latestRelevantExposureDate,
      earliestRecommendedTestingDate:
          testingEval.earliestRecommendedTestingDate,
      finalRecommendedTestingDate: testingEval.finalRecommendedTestingDate,
      testingStatus: testingEval.status,
      testingGuidance: testingEval.guidance,
      recommendedNextStepLabels: nextSteps,
      evaluatedTests: testingEval.evaluatedTests,
      timeline: timeline,
      explanations: explanations,
      requiresProfessionalConsultation: consultRecommended,
      disclaimer: persistentDisclaimer,
      urgentSafetyMessage: urgentSafetyMessage,
    );
  }
}
