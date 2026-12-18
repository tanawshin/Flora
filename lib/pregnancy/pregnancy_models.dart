import 'dart:convert';

import '../core/utils/date_utils.dart';
import '../pmos/pmos_models.dart';

enum SexualActivityType {
  vaginal('vaginal', 'Vaginal intercourse'),
  nonVaginal('nonVaginal', 'Other sexual activity (no vaginal penetration)'),
  preferNotToSpecify('preferNotToSpecify', 'Prefer not to specify');

  const SexualActivityType(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static SexualActivityType fromKey(String? key) {
    for (final v in SexualActivityType.values) {
      if (v.storageKey == key) return v;
    }
    return SexualActivityType.vaginal;
  }
}

enum EjaculationStatus {
  insideVagina('insideVagina', 'Ejaculation inside the vagina'),
  outsideVagina('outsideVagina', 'Ejaculation outside the vagina'),
  none('none', 'No ejaculation'),
  unsure('unsure', 'Unsure');

  const EjaculationStatus(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static EjaculationStatus fromKey(String? key) {
    for (final v in EjaculationStatus.values) {
      if (v.storageKey == key) return v;
    }
    return EjaculationStatus.unsure;
  }
}

enum ContraceptionCategory {
  barrier('barrier', 'Barrier Method'),
  hormonal('hormonal', 'Hormonal Contraception'),
  larc('larc', 'Long-Acting Contraception (IUD)'),
  other('other', 'Other / Behavioral');

  const ContraceptionCategory(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static ContraceptionCategory? fromKey(String? key) {
    if (key == null) return null;
    for (final v in ContraceptionCategory.values) {
      if (v.storageKey == key) return v;
    }
    return null;
  }
}

enum ContraceptionMethod {
  // Barrier
  externalCondom(
    'externalCondom',
    'External condom',
    ContraceptionCategory.barrier,
  ),
  internalCondom(
    'internalCondom',
    'Internal condom',
    ContraceptionCategory.barrier,
  ),
  otherBarrier(
    'otherBarrier',
    'Other barrier method',
    ContraceptionCategory.barrier,
  ),
  // Hormonal
  combinedPill(
    'combinedPill',
    'Combined oral contraceptive pill',
    ContraceptionCategory.hormonal,
  ),
  progestinOnlyPill(
    'progestinOnlyPill',
    'Progestin-only pill',
    ContraceptionCategory.hormonal,
  ),
  contraceptivePatch(
    'contraceptivePatch',
    'Contraceptive patch',
    ContraceptionCategory.hormonal,
  ),
  vaginalRing(
    'vaginalRing',
    'Vaginal ring',
    ContraceptionCategory.hormonal,
  ),
  contraceptiveInjection(
    'contraceptiveInjection',
    'Contraceptive injection',
    ContraceptionCategory.hormonal,
  ),
  contraceptiveImplant(
    'contraceptiveImplant',
    'Contraceptive implant',
    ContraceptionCategory.hormonal,
  ),
  // Long-acting (IUD)
  copperIud(
    'copperIud',
    'Copper IUD',
    ContraceptionCategory.larc,
  ),
  hormonalIud(
    'hormonalIud',
    'Hormonal IUD',
    ContraceptionCategory.larc,
  ),
  // Other
  noContraception(
    'noContraception',
    'No contraception',
    ContraceptionCategory.other,
  ),
  withdrawal(
    'withdrawal',
    'Withdrawal method',
    ContraceptionCategory.other,
  ),
  fertilityAwareness(
    'fertilityAwareness',
    'Fertility awareness method',
    ContraceptionCategory.other,
  ),
  unsure(
    'unsure',
    'Unsure',
    ContraceptionCategory.other,
  );

  const ContraceptionMethod(this.storageKey, this.label, this.category);
  final String storageKey;
  final String label;
  final ContraceptionCategory category;

  static ContraceptionMethod fromKey(String? key) {
    for (final v in ContraceptionMethod.values) {
      if (v.storageKey == key) return v;
    }
    return ContraceptionMethod.noContraception;
  }
}

enum EmergencyContraceptionMethod {
  levonorgestrel('levonorgestrel', 'Levonorgestrel pill'),
  ulipristalAcetate('ulipristalAcetate', 'Ulipristal acetate pill'),
  copperIud('copperIud', 'Copper IUD (emergency contraception)'),
  otherOrUnsure('otherOrUnsure', 'Other or unsure');

  const EmergencyContraceptionMethod(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static EmergencyContraceptionMethod fromKey(String? key) {
    for (final v in EmergencyContraceptionMethod.values) {
      if (v.storageKey == key) return v;
    }
    return EmergencyContraceptionMethod.otherOrUnsure;
  }
}

enum PregnancyTestType {
  homeUrine('homeUrine', 'Home urine pregnancy test'),
  laboratory('laboratory', 'Laboratory pregnancy test');

  const PregnancyTestType(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static PregnancyTestType fromKey(String? key) {
    for (final v in PregnancyTestType.values) {
      if (v.storageKey == key) return v;
    }
    return PregnancyTestType.homeUrine;
  }
}

enum PregnancyTestResult {
  positive('positive', 'Positive'),
  negative('negative', 'Negative'),
  invalid('invalid', 'Invalid'),
  unsure('unsure', 'Unsure');

  const PregnancyTestResult(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static PregnancyTestResult fromKey(String? key) {
    for (final v in PregnancyTestResult.values) {
      if (v.storageKey == key) return v;
    }
    return PregnancyTestResult.unsure;
  }
}

enum ExposureClassification {
  noConcerningExposure('noConcerningExposure', 'No concerning exposure identified'),
  loweredExposure('loweredExposure', 'Lower exposure concern (contraception used correctly)'),
  possibleExposure('possibleExposure', 'Possible pregnancy exposure'),
  elevatedFailureExposure(
    'elevatedFailureExposure',
    'Possible exposure (contraceptive failure or missed protection)',
  );

  const ExposureClassification(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static ExposureClassification fromKey(String? key) {
    for (final v in ExposureClassification.values) {
      if (v.storageKey == key) return v;
    }
    return ExposureClassification.noConcerningExposure;
  }
}

enum ContraceptiveReliability {
  notApplicable('notApplicable', 'Not applicable / Non-vaginal'),
  noneUsed('noneUsed', 'No contraception or uncertain'),
  imperfectMethod('imperfectMethod', 'Imperfect method (e.g., withdrawal or awareness-only)'),
  compromisedOrFailure('compromisedOrFailure', 'Contraceptive failure or compromised protection'),
  reliableAndConsistent('reliableAndConsistent', 'Used consistently according to method guidance');

  const ContraceptiveReliability(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static ContraceptiveReliability fromKey(String? key) {
    for (final v in ContraceptiveReliability.values) {
      if (v.storageKey == key) return v;
    }
    return ContraceptiveReliability.noneUsed;
  }
}

enum CycleTimingConfidence {
  insufficient('insufficient', 'Insufficient menstrual history'),
  lowIrregular('lowIrregular', 'Lower confidence (irregular or variable cycle)'),
  estimatedRegular('estimatedRegular', 'Estimated from regular cycle history (ovulation not confirmed)');

  const CycleTimingConfidence(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static CycleTimingConfidence fromKey(String? key) {
    for (final v in CycleTimingConfidence.values) {
      if (v.storageKey == key) return v;
    }
    return CycleTimingConfidence.insufficient;
  }
}

enum PregnancyTestingStatus {
  notNeededYet('notNeededYet', 'No relevant exposure identified'),
  tooEarly('tooEarly', 'Testing may be too early'),
  tooEarlyNegativeCaution('tooEarlyNegativeCaution', 'Early negative — repeat testing recommended'),
  testingRecommendedNow('testingRecommendedNow', 'Pregnancy testing recommended now'),
  repeatRecommended('repeatRecommended', 'Repeat testing recommended'),
  negativeOnTime('negativeOnTime', 'Negative test performed on or after recommended date'),
  positiveRecorded('positiveRecorded', 'Positive test recorded — healthcare follow-up recommended');

  const PregnancyTestingStatus(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static PregnancyTestingStatus fromKey(String? key) {
    for (final v in PregnancyTestingStatus.values) {
      if (v.storageKey == key) return v;
    }
    return PregnancyTestingStatus.notNeededYet;
  }
}

/// Structured method-specific usage details stored in `contraceptiveDetailsJson`.
class ContraceptiveUsageDetails {
  const ContraceptiveUsageDetails({
    // Barrier / Condom details
    this.condomUsedStartToEnd,
    this.condomBroke,
    this.condomSlipped,
    this.condomRemovedOrIncorrect,
    this.semenLeakage,
    // Hormonal details
    this.hormonalMethodActive,
    this.hormonalUsedAsInstructed,
    this.missedOrDelayedDoses,
    this.missedPillsCount,
    this.recentlyInitiated,
    this.interruptionInUse,
    // LARC / IUD details
    this.iudConfirmedInPlace,
    this.suspectedExpulsionOrDisplacement,
    this.clinicianReportedDeviceIssue,
  });

  final bool? condomUsedStartToEnd;
  final bool? condomBroke;
  final bool? condomSlipped;
  final bool? condomRemovedOrIncorrect;
  final bool? semenLeakage;

  final bool? hormonalMethodActive;
  final bool? hormonalUsedAsInstructed;
  final bool? missedOrDelayedDoses;
  final int? missedPillsCount;
  final bool? recentlyInitiated;
  final bool? interruptionInUse;

  final bool? iudConfirmedInPlace;
  final bool? suspectedExpulsionOrDisplacement;
  final bool? clinicianReportedDeviceIssue;

  Map<String, dynamic> toJson() => {
        'condomUsedStartToEnd': condomUsedStartToEnd,
        'condomBroke': condomBroke,
        'condomSlipped': condomSlipped,
        'condomRemovedOrIncorrect': condomRemovedOrIncorrect,
        'semenLeakage': semenLeakage,
        'hormonalMethodActive': hormonalMethodActive,
        'hormonalUsedAsInstructed': hormonalUsedAsInstructed,
        'missedOrDelayedDoses': missedOrDelayedDoses,
        'missedPillsCount': missedPillsCount,
        'recentlyInitiated': recentlyInitiated,
        'interruptionInUse': interruptionInUse,
        'iudConfirmedInPlace': iudConfirmedInPlace,
        'suspectedExpulsionOrDisplacement': suspectedExpulsionOrDisplacement,
        'clinicianReportedDeviceIssue': clinicianReportedDeviceIssue,
      };

  String toJsonString() => jsonEncode(toJson());

  factory ContraceptiveUsageDetails.fromJsonString(String raw) {
    if (raw.trim().isEmpty) return const ContraceptiveUsageDetails();
    return ContraceptiveUsageDetails.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }

  factory ContraceptiveUsageDetails.fromJson(Map<String, dynamic> json) {
    return ContraceptiveUsageDetails(
      condomUsedStartToEnd: json['condomUsedStartToEnd'] as bool?,
      condomBroke: json['condomBroke'] as bool?,
      condomSlipped: json['condomSlipped'] as bool?,
      condomRemovedOrIncorrect: json['condomRemovedOrIncorrect'] as bool?,
      semenLeakage: json['semenLeakage'] as bool?,
      hormonalMethodActive: json['hormonalMethodActive'] as bool?,
      hormonalUsedAsInstructed: json['hormonalUsedAsInstructed'] as bool?,
      missedOrDelayedDoses: json['missedOrDelayedDoses'] as bool?,
      missedPillsCount: (json['missedPillsCount'] as num?)?.toInt(),
      recentlyInitiated: json['recentlyInitiated'] as bool?,
      interruptionInUse: json['interruptionInUse'] as bool?,
      iudConfirmedInPlace: json['iudConfirmedInPlace'] as bool?,
      suspectedExpulsionOrDisplacement:
          json['suspectedExpulsionOrDisplacement'] as bool?,
      clinicianReportedDeviceIssue:
          json['clinicianReportedDeviceIssue'] as bool?,
    );
  }
}

class IntercourseEventModel {
  const IntercourseEventModel({
    required this.id,
    required this.occurredDate,
    this.approximateTime,
    required this.activityType,
    required this.ejaculationStatus,
    required this.contraceptionUsed,
    required this.contraceptiveMethod,
    this.details = const ContraceptiveUsageDetails(),
    this.usedCorrectly,
    this.contraceptiveFailureReported = false,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final DateTime occurredDate;
  final String? approximateTime;
  final SexualActivityType activityType;
  final EjaculationStatus ejaculationStatus;
  final bool contraceptionUsed;
  final ContraceptionMethod contraceptiveMethod;
  final ContraceptiveUsageDetails details;
  final bool? usedCorrectly;
  final bool contraceptiveFailureReported;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class EmergencyContraceptionModel {
  const EmergencyContraceptionModel({
    required this.id,
    this.intercourseEventId,
    required this.method,
    required this.takenDate,
    this.approximateTime,
    this.hoursElapsedSinceIntercourse,
    this.vomitedAfterTaking,
    this.additionalUnprotectedIntercourseAfter = false,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String? intercourseEventId;
  final EmergencyContraceptionMethod method;
  final DateTime takenDate;
  final String? approximateTime;
  final int? hoursElapsedSinceIntercourse;
  final bool? vomitedAfterTaking;
  final bool additionalUnprotectedIntercourseAfter;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class PregnancyTestModel {
  const PregnancyTestModel({
    required this.id,
    required this.testDate,
    required this.testType,
    required this.result,
    this.performedAccordingToInstructions,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final DateTime testDate;
  final PregnancyTestType testType;
  final PregnancyTestResult result;
  final bool? performedAccordingToInstructions;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class EventAssessmentDetail {
  const EventAssessmentDetail({
    required this.eventId,
    required this.occurredDate,
    required this.activityType,
    required this.contraceptiveMethod,
    required this.classification,
    required this.reliability,
    required this.failureReported,
    required this.countsAsExposure,
    required this.requiresProfessionalIudEvaluation,
    required this.hoursSinceEvent,
    required this.within120Hours,
    required this.withinEstimatedFertileWindow,
    required this.ruleExplanation,
    this.methodGuidance,
  });

  final String eventId;
  final DateTime occurredDate;
  final SexualActivityType activityType;
  final ContraceptionMethod contraceptiveMethod;
  final ExposureClassification classification;
  final ContraceptiveReliability reliability;
  final bool failureReported;
  final bool countsAsExposure;
  final bool requiresProfessionalIudEvaluation;
  final int hoursSinceEvent;
  final bool within120Hours;
  final bool withinEstimatedFertileWindow;
  final String ruleExplanation;
  final String? methodGuidance;
}

class CycleIntegrationSummary {
  const CycleIntegrationSummary({
    required this.lastPeriodStartDate,
    required this.historicalCycleLengths,
    required this.averageCycleLength,
    required this.variabilityLabel,
    required this.predictedOvulationDate,
    required this.fertileWindowStart,
    required this.fertileWindowEnd,
    required this.expectedNextPeriodDate,
    required this.earliestExpectedPeriodDate,
    required this.latestExpectedPeriodDate,
    required this.predictionConfidenceLabel,
    required this.timingConfidence,
    required this.notes,
  });

  final DateTime? lastPeriodStartDate;
  final List<int> historicalCycleLengths;
  final int? averageCycleLength;
  final String variabilityLabel;
  final DateTime? predictedOvulationDate;
  final DateTime? fertileWindowStart;
  final DateTime? fertileWindowEnd;
  final DateTime? expectedNextPeriodDate;
  final DateTime? earliestExpectedPeriodDate;
  final DateTime? latestExpectedPeriodDate;
  final String predictionConfidenceLabel;
  final CycleTimingConfidence timingConfidence;
  final List<String> notes;
}

enum TimelineEventKind {
  intercourse,
  contraceptiveFailure,
  emergencyContraception,
  expectedPeriod,
  earliestRecommendedTest,
  finalRecommendedTest,
  recordedTest,
}

class TimelineEventItem {
  const TimelineEventItem({
    required this.date,
    required this.kind,
    required this.title,
    required this.subtitle,
  });

  final DateTime date;
  final TimelineEventKind kind;
  final String title;
  final String subtitle;
}

class EvaluatedTestEntry {
  const EvaluatedTestEntry({
    required this.test,
    required this.performedOnOrAfterRecommendedDate,
    required this.performedBefore21DaysFromLatestExposure,
    required this.interpretation,
  });

  final PregnancyTestModel test;
  final bool performedOnOrAfterRecommendedDate;
  final bool performedBefore21DaysFromLatestExposure;
  final String interpretation;
}

class PregnancyAssessmentReport {
  const PregnancyAssessmentReport({
    required this.assessedAt,
    required this.eventAssessments,
    required this.relevantExposureCount,
    required this.contraceptiveFailureCount,
    required this.recordedMethods,
    required this.overallExposure,
    required this.overallReliability,
    required this.cycleSummary,
    required this.ecTimeSensitive,
    required this.ecGuidanceNotes,
    required this.ecBannerText,
    required this.latestRelevantExposureDate,
    required this.earliestRecommendedTestingDate,
    required this.finalRecommendedTestingDate,
    required this.testingStatus,
    required this.testingGuidance,
    required this.recommendedNextStepLabels,
    required this.evaluatedTests,
    required this.timeline,
    required this.explanations,
    required this.requiresProfessionalConsultation,
    required this.disclaimer,
    required this.urgentSafetyMessage,
  });

  final DateTime assessedAt;
  final List<EventAssessmentDetail> eventAssessments;
  final int relevantExposureCount;
  final int contraceptiveFailureCount;
  final List<ContraceptionMethod> recordedMethods;
  final ExposureClassification overallExposure;
  final ContraceptiveReliability overallReliability;
  final CycleIntegrationSummary cycleSummary;
  final bool ecTimeSensitive;
  final List<String> ecGuidanceNotes;
  final String? ecBannerText;
  final DateTime? latestRelevantExposureDate;
  final DateTime? earliestRecommendedTestingDate;
  final DateTime? finalRecommendedTestingDate;
  final PregnancyTestingStatus testingStatus;
  final String testingGuidance;
  final List<String> recommendedNextStepLabels;
  final List<EvaluatedTestEntry> evaluatedTests;
  final List<TimelineEventItem> timeline;
  final List<String> explanations;
  final bool requiresProfessionalConsultation;
  final String disclaimer;
  final String urgentSafetyMessage;

  Map<String, dynamic> toSummaryJson() => {
        'assessedAt': assessedAt.toUtc().toIso8601String(),
        'relevantExposureCount': relevantExposureCount,
        'contraceptiveFailureCount': contraceptiveFailureCount,
        'overallExposure': overallExposure.storageKey,
        'overallReliability': overallReliability.storageKey,
        'cycleTimingConfidence': cycleSummary.timingConfidence.storageKey,
        'ecTimeSensitive': ecTimeSensitive,
        'latestRelevantExposureDate': latestRelevantExposureDate != null
            ? FloraDateUtils.toIsoDate(latestRelevantExposureDate!)
            : null,
        'earliestRecommendedTestingDate': earliestRecommendedTestingDate != null
            ? FloraDateUtils.toIsoDate(earliestRecommendedTestingDate!)
            : null,
        'finalRecommendedTestingDate': finalRecommendedTestingDate != null
            ? FloraDateUtils.toIsoDate(finalRecommendedTestingDate!)
            : null,
        'testingStatus': testingStatus.storageKey,
        'recommendedNextStepLabels': recommendedNextStepLabels,
      };
}

class PregnancyConsentState {
  const PregnancyConsentState({
    required this.isConsented,
    required this.scope,
    required this.consentVersion,
    this.grantedAt,
    this.withdrawnAt,
  });

  final bool isConsented;
  final ResearchConsentScope scope;
  final String consentVersion;
  final DateTime? grantedAt;
  final DateTime? withdrawnAt;

  bool isRecordEligible(DateTime recordCreatedAt) {
    if (!isConsented || grantedAt == null) return false;
    if (withdrawnAt != null && !withdrawnAt!.isBefore(grantedAt!)) {
      return false;
    }
    if (scope == ResearchConsentScope.includeHistorical) {
      return true;
    }
    return !recordCreatedAt.toUtc().isBefore(grantedAt!.toUtc());
  }
}
