import 'dart:convert';

enum TriStateAnswer {
  yes('yes', 'Yes'),
  no('no', 'No'),
  unsure('unsure', 'Unsure / Skip');

  const TriStateAnswer(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static TriStateAnswer? fromKey(String? key) {
    if (key == null) return null;
    for (final v in TriStateAnswer.values) {
      if (v.storageKey == key) return v;
    }
    return null;
  }
}

enum PeriodRegularityAnswer {
  regular('regular', 'Mostly regular'),
  irregular('irregular', 'Irregular or unpredictable'),
  unsure('unsure', 'Not sure');

  const PeriodRegularityAnswer(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static PeriodRegularityAnswer? fromKey(String? key) {
    if (key == null) return null;
    for (final v in PeriodRegularityAnswer.values) {
      if (v.storageKey == key) return v;
    }
    return null;
  }
}

enum PregnancyContext {
  none('none', 'Not pregnant or breastfeeding'),
  currentlyPregnant('currentlyPregnant', 'Currently pregnant'),
  recentlyPregnant('recentlyPregnant', 'Recently pregnant (past 6 months)'),
  breastfeeding('breastfeeding', 'Currently breastfeeding'),
  preferNotToSay('preferNotToSay', 'Prefer not to say');

  const PregnancyContext(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static PregnancyContext? fromKey(String? key) {
    if (key == null) return null;
    for (final v in PregnancyContext.values) {
      if (v.storageKey == key) return v;
    }
    return null;
  }
}

enum AcneSeverity {
  mild('mild', 'Mild'),
  moderate('moderate', 'Moderate'),
  severe('severe', 'Severe');

  const AcneSeverity(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static AcneSeverity? fromKey(String? key) {
    if (key == null) return null;
    for (final v in AcneSeverity.values) {
      if (v.storageKey == key) return v;
    }
    return null;
  }
}

enum HairRemovalFrequency {
  neverOrRarely('neverOrRarely', 'Never or rarely'),
  monthly('monthly', 'About monthly'),
  weekly('weekly', 'Weekly'),
  daily('daily', 'Daily or almost daily');

  const HairRemovalFrequency(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static HairRemovalFrequency? fromKey(String? key) {
    if (key == null) return null;
    for (final v in HairRemovalFrequency.values) {
      if (v.storageKey == key) return v;
    }
    return null;
  }
}

enum SleepQualityAnswer {
  good('good', 'Good'),
  fair('fair', 'Fair'),
  poor('poor', 'Poor');

  const SleepQualityAnswer(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static SleepQualityAnswer? fromKey(String? key) {
    if (key == null) return null;
    for (final v in SleepQualityAnswer.values) {
      if (v.storageKey == key) return v;
    }
    return null;
  }
}

enum ExerciseFrequencyAnswer {
  noneOrRarely('noneOrRarely', 'Rarely / none'),
  oneToTwo('oneToTwo', '1–2 times / week'),
  threeToFour('threeToFour', '3–4 times / week'),
  fivePlus('fivePlus', '5+ times / week');

  const ExerciseFrequencyAnswer(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static ExerciseFrequencyAnswer? fromKey(String? key) {
    if (key == null) return null;
    for (final v in ExerciseFrequencyAnswer.values) {
      if (v.storageKey == key) return v;
    }
    return null;
  }
}

enum ActivityLevelAnswer {
  sedentary('sedentary', 'Mostly sedentary'),
  lightlyActive('lightlyActive', 'Lightly active'),
  moderatelyActive('moderatelyActive', 'Moderately active'),
  veryActive('veryActive', 'Very active');

  const ActivityLevelAnswer(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static ActivityLevelAnswer? fromKey(String? key) {
    if (key == null) return null;
    for (final v in ActivityLevelAnswer.values) {
      if (v.storageKey == key) return v;
    }
    return null;
  }
}

enum DailyImpactLevel {
  none('none', 'No impact'),
  mild('mild', 'Mild impact'),
  moderate('moderate', 'Moderate impact'),
  significant('significant', 'Significant impact');

  const DailyImpactLevel(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static DailyImpactLevel? fromKey(String? key) {
    if (key == null) return null;
    for (final v in DailyImpactLevel.values) {
      if (v.storageKey == key) return v;
    }
    return null;
  }
}

enum ClinicalSourceType {
  userEntered(
    'userEntered',
    'User-entered',
    'Entered by you (not clinically verified)',
  ),
  medicalReport(
    'medicalReport',
    'From medical report',
    'Transcribed from a lab or imaging report',
  ),
  clinicianConfirmed(
    'clinicianConfirmed',
    'Clinician-confirmed',
    'Confirmed by a qualified healthcare professional',
  );

  const ClinicalSourceType(this.storageKey, this.label, this.description);
  final String storageKey;
  final String label;
  final String description;

  static ClinicalSourceType fromKey(String? key) {
    for (final v in ClinicalSourceType.values) {
      if (v.storageKey == key) return v;
    }
    return ClinicalSourceType.userEntered;
  }
}

enum ResearchConsentScope {
  futureOnly(
    'futureOnly',
    'Data collected from consent date onward',
  ),
  includeHistorical(
    'includeHistorical',
    'Future data and previously collected eligible records',
  );

  const ResearchConsentScope(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static ResearchConsentScope fromKey(String? key) {
    for (final v in ResearchConsentScope.values) {
      if (v.storageKey == key) return v;
    }
    return ResearchConsentScope.futureOnly;
  }
}

enum PmosScreeningOutcome {
  fewProminentIndicators(
    'fewProminentIndicators',
    'Limited Indicators Reported',
  ),
  someIndicatorsPresent(
    'someIndicatorsPresent',
    'Some Indicators Reported',
  ),
  multipleIndicatorsPresent(
    'multipleIndicatorsPresent',
    'Relevant Symptoms Reported',
  ),
  insufficientInformation(
    'insufficientInformation',
    'Insufficient Information',
  );

  const PmosScreeningOutcome(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static PmosScreeningOutcome fromKey(String? key) {
    if (key == 'limitedIndicatorsReported') {
      return PmosScreeningOutcome.fewProminentIndicators;
    }
    if (key == 'someIndicatorsReported') {
      return PmosScreeningOutcome.someIndicatorsPresent;
    }
    if (key == 'relevantSymptomsReported') {
      return PmosScreeningOutcome.multipleIndicatorsPresent;
    }
    for (final v in PmosScreeningOutcome.values) {
      if (v.storageKey == key) return v;
    }
    return PmosScreeningOutcome.insufficientInformation;
  }
}

enum ScreeningPathway {
  adult('adult', 'Adult Pathway'),
  adolescent('adolescent', 'Adolescent Pathway');

  const ScreeningPathway(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static ScreeningPathway fromKey(String? key) {
    for (final v in ScreeningPathway.values) {
      if (v.storageKey == key) return v;
    }
    return ScreeningPathway.adult;
  }
}

/// Optional 9-area self-assessment body regions used in the Modified Ferriman–Gallwey guide.
abstract final class MfgBodyAreas {
  static const Map<String, String> labels = {
    'upperLip': 'Upper lip',
    'chin': 'Chin & jawline',
    'chest': 'Chest',
    'upperBack': 'Upper back',
    'lowerBack': 'Lower back',
    'upperAbdomen': 'Upper abdomen',
    'lowerAbdomen': 'Lower abdomen',
    'upperArms': 'Upper arms',
    'thighs': 'Inner thighs',
  };
}

class PmosScreeningAnswers {
  const PmosScreeningAnswers({
    this.currentStep = 0,
    // Category 1: Menstrual & Reproductive History
    this.currentAge,
    this.menarcheAge,
    this.averageCycleLengthDays,
    this.periodRegularity,
    this.longestIntervalDays,
    this.missedPeriods,
    this.typicalPeriodDurationDays,
    this.irregularityPersistent,
    this.irregularityOnsetDescription,
    this.patternsChangedOverTime,
    this.hormonalContraception,
    this.pregnancyContext,
    // Category 2: Hormonal & Dermatological Symptoms
    this.unwantedHair,
    this.unwantedHairAreas = const [],
    this.unwantedHairOnset,
    this.unwantedHairProgressive,
    this.hairRemovalFrequency,
    this.unwantedHairPersistent,
    this.mfgSelfRatings = const {},
    this.hasAcne,
    this.acneSeverity,
    this.acneLocations = const [],
    this.acnePersistent,
    this.acneOnset,
    this.scalpHairChanges,
    this.scalpHairPatterns = const [],
    this.scalpHairProgressive,
    this.skinDarkeningOrThickening,
    this.skinTags,
    this.skinChangesOnset,
    // Category 3: Metabolic Health
    this.weightKg,
    this.heightCm,
    this.waistCm,
    this.weightChanges,
    this.unexplainedWeightChanges,
    this.weightChangeTimeframe,
    this.difficultyManagingWeight,
    this.historyPrediabetesOrDiabetes,
    this.knownInsulinResistance,
    this.historyHypertension,
    this.abnormalCholesterol,
    // Category 4: Hereditary & Family History
    this.familyHistoryPmosOrPcos,
    this.familyPmosRelatives = const [],
    this.familyHistoryIrregularCycles,
    this.familyIrregularRelatives = const [],
    this.familyHistoryDiabetes,
    this.familyDiabetesRelatives = const [],
    this.familyHistoryHypertension,
    this.familyHypertensionRelatives = const [],
    this.familyHistoryDyslipidemia,
    this.familyDyslipidemiaRelatives = const [],
    // Category 5: Lifestyle & General Well-being (kept separate from core logic)
    this.averageSleepHours,
    this.sleepQuality,
    this.frequentNightWaking,
    this.snoring,
    this.wakingUnrefreshed,
    this.daytimeSleepiness,
    this.exerciseFrequency,
    this.activityLevel,
    this.sedentaryLifestyle,
    this.persistentFatigue,
    this.stressLevel,
    this.anxietyOrLowMood,
    this.bodyImageConcerns,
    this.dailyActivitiesImpact,
    // Section 7C: Relevant Medical History & Alternative Explanations
    this.thyroidDisorder,
    this.elevatedProlactin,
    this.otherHormonalDisorder,
    this.nonPregnancyGalactorrhea,
    this.affectingMedications,
    this.affectingMedicationsNote,
    this.suddenRapidHairGrowth,
    this.voiceDeepeningOrVirilization,
  });

  final int currentStep;

  // Category 1
  final int? currentAge;
  final int? menarcheAge;
  final int? averageCycleLengthDays;
  final PeriodRegularityAnswer? periodRegularity;
  final int? longestIntervalDays;
  final TriStateAnswer? missedPeriods;
  final int? typicalPeriodDurationDays;
  final TriStateAnswer? irregularityPersistent;
  final String? irregularityOnsetDescription;
  final TriStateAnswer? patternsChangedOverTime;
  final TriStateAnswer? hormonalContraception;
  final PregnancyContext? pregnancyContext;

  // Category 2
  final TriStateAnswer? unwantedHair;
  final List<String> unwantedHairAreas;
  final String? unwantedHairOnset;
  final TriStateAnswer? unwantedHairProgressive;
  final HairRemovalFrequency? hairRemovalFrequency;
  final TriStateAnswer? unwantedHairPersistent;
  final Map<String, int> mfgSelfRatings;
  final TriStateAnswer? hasAcne;
  final AcneSeverity? acneSeverity;
  final List<String> acneLocations;
  final TriStateAnswer? acnePersistent;
  final String? acneOnset;
  final TriStateAnswer? scalpHairChanges;
  final List<String> scalpHairPatterns;
  final TriStateAnswer? scalpHairProgressive;
  final TriStateAnswer? skinDarkeningOrThickening;
  final TriStateAnswer? skinTags;
  final String? skinChangesOnset;

  // Category 3
  final double? weightKg;
  final double? heightCm;
  final double? waistCm;
  final TriStateAnswer? weightChanges;
  final TriStateAnswer? unexplainedWeightChanges;
  final String? weightChangeTimeframe;
  final TriStateAnswer? difficultyManagingWeight;
  final TriStateAnswer? historyPrediabetesOrDiabetes;
  final TriStateAnswer? knownInsulinResistance;
  final TriStateAnswer? historyHypertension;
  final TriStateAnswer? abnormalCholesterol;

  // Category 4
  final TriStateAnswer? familyHistoryPmosOrPcos;
  final List<String> familyPmosRelatives;
  final TriStateAnswer? familyHistoryIrregularCycles;
  final List<String> familyIrregularRelatives;
  final TriStateAnswer? familyHistoryDiabetes;
  final List<String> familyDiabetesRelatives;
  final TriStateAnswer? familyHistoryHypertension;
  final List<String> familyHypertensionRelatives;
  final TriStateAnswer? familyHistoryDyslipidemia;
  final List<String> familyDyslipidemiaRelatives;

  // Category 5
  final double? averageSleepHours;
  final SleepQualityAnswer? sleepQuality;
  final TriStateAnswer? frequentNightWaking;
  final TriStateAnswer? snoring;
  final TriStateAnswer? wakingUnrefreshed;
  final TriStateAnswer? daytimeSleepiness;
  final ExerciseFrequencyAnswer? exerciseFrequency;
  final ActivityLevelAnswer? activityLevel;
  final TriStateAnswer? sedentaryLifestyle;
  final TriStateAnswer? persistentFatigue;
  final DailyImpactLevel? stressLevel;
  final TriStateAnswer? anxietyOrLowMood;
  final TriStateAnswer? bodyImageConcerns;
  final DailyImpactLevel? dailyActivitiesImpact;

  // Section 7C
  final TriStateAnswer? thyroidDisorder;
  final TriStateAnswer? elevatedProlactin;
  final TriStateAnswer? otherHormonalDisorder;
  final TriStateAnswer? nonPregnancyGalactorrhea;
  final TriStateAnswer? affectingMedications;
  final String? affectingMedicationsNote;
  final TriStateAnswer? suddenRapidHairGrowth;
  final TriStateAnswer? voiceDeepeningOrVirilization;

  /// BMI calculated only when both valid weight and height are provided.
  double? get computedBmi {
    if (weightKg == null || heightCm == null) return null;
    if (weightKg! <= 0 || heightCm! <= 0) return null;
    final meters = heightCm! / 100.0;
    return weightKg! / (meters * meters);
  }

  /// Years since first menstruation when both ages are known and plausible.
  int? get yearsSinceMenarche {
    if (currentAge == null || menarcheAge == null) return null;
    if (currentAge! < menarcheAge!) return null;
    return currentAge! - menarcheAge!;
  }

  PmosScreeningAnswers copyWith({
    int? currentStep,
    int? currentAge,
    bool clearCurrentAge = false,
    int? menarcheAge,
    bool clearMenarcheAge = false,
    int? averageCycleLengthDays,
    bool clearAverageCycleLengthDays = false,
    PeriodRegularityAnswer? periodRegularity,
    bool clearPeriodRegularity = false,
    int? longestIntervalDays,
    bool clearLongestIntervalDays = false,
    TriStateAnswer? missedPeriods,
    bool clearMissedPeriods = false,
    int? typicalPeriodDurationDays,
    bool clearTypicalPeriodDurationDays = false,
    TriStateAnswer? irregularityPersistent,
    bool clearIrregularityPersistent = false,
    String? irregularityOnsetDescription,
    TriStateAnswer? patternsChangedOverTime,
    bool clearPatternsChangedOverTime = false,
    TriStateAnswer? hormonalContraception,
    bool clearHormonalContraception = false,
    PregnancyContext? pregnancyContext,
    bool clearPregnancyContext = false,
    TriStateAnswer? unwantedHair,
    bool clearUnwantedHair = false,
    List<String>? unwantedHairAreas,
    String? unwantedHairOnset,
    TriStateAnswer? unwantedHairProgressive,
    bool clearUnwantedHairProgressive = false,
    HairRemovalFrequency? hairRemovalFrequency,
    bool clearHairRemovalFrequency = false,
    TriStateAnswer? unwantedHairPersistent,
    bool clearUnwantedHairPersistent = false,
    Map<String, int>? mfgSelfRatings,
    TriStateAnswer? hasAcne,
    bool clearHasAcne = false,
    AcneSeverity? acneSeverity,
    bool clearAcneSeverity = false,
    List<String>? acneLocations,
    TriStateAnswer? acnePersistent,
    bool clearAcnePersistent = false,
    String? acneOnset,
    TriStateAnswer? scalpHairChanges,
    bool clearScalpHairChanges = false,
    List<String>? scalpHairPatterns,
    TriStateAnswer? scalpHairProgressive,
    bool clearScalpHairProgressive = false,
    TriStateAnswer? skinDarkeningOrThickening,
    bool clearSkinDarkeningOrThickening = false,
    TriStateAnswer? skinTags,
    bool clearSkinTags = false,
    String? skinChangesOnset,
    double? weightKg,
    bool clearWeightKg = false,
    double? heightCm,
    bool clearHeightCm = false,
    double? waistCm,
    bool clearWaistCm = false,
    TriStateAnswer? weightChanges,
    bool clearWeightChanges = false,
    TriStateAnswer? unexplainedWeightChanges,
    bool clearUnexplainedWeightChanges = false,
    String? weightChangeTimeframe,
    TriStateAnswer? difficultyManagingWeight,
    bool clearDifficultyManagingWeight = false,
    TriStateAnswer? historyPrediabetesOrDiabetes,
    bool clearHistoryPrediabetesOrDiabetes = false,
    TriStateAnswer? knownInsulinResistance,
    bool clearKnownInsulinResistance = false,
    TriStateAnswer? historyHypertension,
    bool clearHistoryHypertension = false,
    TriStateAnswer? abnormalCholesterol,
    bool clearAbnormalCholesterol = false,
    TriStateAnswer? familyHistoryPmosOrPcos,
    bool clearFamilyHistoryPmosOrPcos = false,
    List<String>? familyPmosRelatives,
    TriStateAnswer? familyHistoryIrregularCycles,
    bool clearFamilyHistoryIrregularCycles = false,
    List<String>? familyIrregularRelatives,
    TriStateAnswer? familyHistoryDiabetes,
    bool clearFamilyHistoryDiabetes = false,
    List<String>? familyDiabetesRelatives,
    TriStateAnswer? familyHistoryHypertension,
    bool clearFamilyHistoryHypertension = false,
    List<String>? familyHypertensionRelatives,
    TriStateAnswer? familyHistoryDyslipidemia,
    bool clearFamilyHistoryDyslipidemia = false,
    List<String>? familyDyslipidemiaRelatives,
    double? averageSleepHours,
    bool clearAverageSleepHours = false,
    SleepQualityAnswer? sleepQuality,
    bool clearSleepQuality = false,
    TriStateAnswer? frequentNightWaking,
    bool clearFrequentNightWaking = false,
    TriStateAnswer? snoring,
    bool clearSnoring = false,
    TriStateAnswer? wakingUnrefreshed,
    bool clearWakingUnrefreshed = false,
    TriStateAnswer? daytimeSleepiness,
    bool clearDaytimeSleepiness = false,
    ExerciseFrequencyAnswer? exerciseFrequency,
    bool clearExerciseFrequency = false,
    ActivityLevelAnswer? activityLevel,
    bool clearActivityLevel = false,
    TriStateAnswer? sedentaryLifestyle,
    bool clearSedentaryLifestyle = false,
    TriStateAnswer? persistentFatigue,
    bool clearPersistentFatigue = false,
    DailyImpactLevel? stressLevel,
    bool clearStressLevel = false,
    TriStateAnswer? anxietyOrLowMood,
    bool clearAnxietyOrLowMood = false,
    TriStateAnswer? bodyImageConcerns,
    bool clearBodyImageConcerns = false,
    DailyImpactLevel? dailyActivitiesImpact,
    bool clearDailyActivitiesImpact = false,
    TriStateAnswer? thyroidDisorder,
    bool clearThyroidDisorder = false,
    TriStateAnswer? elevatedProlactin,
    bool clearElevatedProlactin = false,
    TriStateAnswer? otherHormonalDisorder,
    bool clearOtherHormonalDisorder = false,
    TriStateAnswer? nonPregnancyGalactorrhea,
    bool clearNonPregnancyGalactorrhea = false,
    TriStateAnswer? affectingMedications,
    bool clearAffectingMedications = false,
    String? affectingMedicationsNote,
    TriStateAnswer? suddenRapidHairGrowth,
    bool clearSuddenRapidHairGrowth = false,
    TriStateAnswer? voiceDeepeningOrVirilization,
    bool clearVoiceDeepeningOrVirilization = false,
  }) {
    return PmosScreeningAnswers(
      currentStep: currentStep ?? this.currentStep,
      currentAge: clearCurrentAge ? null : (currentAge ?? this.currentAge),
      menarcheAge: clearMenarcheAge ? null : (menarcheAge ?? this.menarcheAge),
      averageCycleLengthDays: clearAverageCycleLengthDays
          ? null
          : (averageCycleLengthDays ?? this.averageCycleLengthDays),
      periodRegularity: clearPeriodRegularity
          ? null
          : (periodRegularity ?? this.periodRegularity),
      longestIntervalDays: clearLongestIntervalDays
          ? null
          : (longestIntervalDays ?? this.longestIntervalDays),
      missedPeriods:
          clearMissedPeriods ? null : (missedPeriods ?? this.missedPeriods),
      typicalPeriodDurationDays: clearTypicalPeriodDurationDays
          ? null
          : (typicalPeriodDurationDays ?? this.typicalPeriodDurationDays),
      irregularityPersistent: clearIrregularityPersistent
          ? null
          : (irregularityPersistent ?? this.irregularityPersistent),
      irregularityOnsetDescription:
          irregularityOnsetDescription ?? this.irregularityOnsetDescription,
      patternsChangedOverTime: clearPatternsChangedOverTime
          ? null
          : (patternsChangedOverTime ?? this.patternsChangedOverTime),
      hormonalContraception: clearHormonalContraception
          ? null
          : (hormonalContraception ?? this.hormonalContraception),
      pregnancyContext: clearPregnancyContext
          ? null
          : (pregnancyContext ?? this.pregnancyContext),
      unwantedHair:
          clearUnwantedHair ? null : (unwantedHair ?? this.unwantedHair),
      unwantedHairAreas: unwantedHairAreas ?? this.unwantedHairAreas,
      unwantedHairOnset: unwantedHairOnset ?? this.unwantedHairOnset,
      unwantedHairProgressive: clearUnwantedHairProgressive
          ? null
          : (unwantedHairProgressive ?? this.unwantedHairProgressive),
      hairRemovalFrequency: clearHairRemovalFrequency
          ? null
          : (hairRemovalFrequency ?? this.hairRemovalFrequency),
      unwantedHairPersistent: clearUnwantedHairPersistent
          ? null
          : (unwantedHairPersistent ?? this.unwantedHairPersistent),
      mfgSelfRatings: mfgSelfRatings ?? this.mfgSelfRatings,
      hasAcne: clearHasAcne ? null : (hasAcne ?? this.hasAcne),
      acneSeverity:
          clearAcneSeverity ? null : (acneSeverity ?? this.acneSeverity),
      acneLocations: acneLocations ?? this.acneLocations,
      acnePersistent:
          clearAcnePersistent ? null : (acnePersistent ?? this.acnePersistent),
      acneOnset: acneOnset ?? this.acneOnset,
      scalpHairChanges: clearScalpHairChanges
          ? null
          : (scalpHairChanges ?? this.scalpHairChanges),
      scalpHairPatterns: scalpHairPatterns ?? this.scalpHairPatterns,
      scalpHairProgressive: clearScalpHairProgressive
          ? null
          : (scalpHairProgressive ?? this.scalpHairProgressive),
      skinDarkeningOrThickening: clearSkinDarkeningOrThickening
          ? null
          : (skinDarkeningOrThickening ?? this.skinDarkeningOrThickening),
      skinTags: clearSkinTags ? null : (skinTags ?? this.skinTags),
      skinChangesOnset: skinChangesOnset ?? this.skinChangesOnset,
      weightKg: clearWeightKg ? null : (weightKg ?? this.weightKg),
      heightCm: clearHeightCm ? null : (heightCm ?? this.heightCm),
      waistCm: clearWaistCm ? null : (waistCm ?? this.waistCm),
      weightChanges:
          clearWeightChanges ? null : (weightChanges ?? this.weightChanges),
      unexplainedWeightChanges: clearUnexplainedWeightChanges
          ? null
          : (unexplainedWeightChanges ?? this.unexplainedWeightChanges),
      weightChangeTimeframe:
          weightChangeTimeframe ?? this.weightChangeTimeframe,
      difficultyManagingWeight: clearDifficultyManagingWeight
          ? null
          : (difficultyManagingWeight ?? this.difficultyManagingWeight),
      historyPrediabetesOrDiabetes: clearHistoryPrediabetesOrDiabetes
          ? null
          : (historyPrediabetesOrDiabetes ?? this.historyPrediabetesOrDiabetes),
      knownInsulinResistance: clearKnownInsulinResistance
          ? null
          : (knownInsulinResistance ?? this.knownInsulinResistance),
      historyHypertension: clearHistoryHypertension
          ? null
          : (historyHypertension ?? this.historyHypertension),
      abnormalCholesterol: clearAbnormalCholesterol
          ? null
          : (abnormalCholesterol ?? this.abnormalCholesterol),
      familyHistoryPmosOrPcos: clearFamilyHistoryPmosOrPcos
          ? null
          : (familyHistoryPmosOrPcos ?? this.familyHistoryPmosOrPcos),
      familyPmosRelatives: familyPmosRelatives ?? this.familyPmosRelatives,
      familyHistoryIrregularCycles: clearFamilyHistoryIrregularCycles
          ? null
          : (familyHistoryIrregularCycles ?? this.familyHistoryIrregularCycles),
      familyIrregularRelatives:
          familyIrregularRelatives ?? this.familyIrregularRelatives,
      familyHistoryDiabetes: clearFamilyHistoryDiabetes
          ? null
          : (familyHistoryDiabetes ?? this.familyHistoryDiabetes),
      familyDiabetesRelatives:
          familyDiabetesRelatives ?? this.familyDiabetesRelatives,
      familyHistoryHypertension: clearFamilyHistoryHypertension
          ? null
          : (familyHistoryHypertension ?? this.familyHistoryHypertension),
      familyHypertensionRelatives:
          familyHypertensionRelatives ?? this.familyHypertensionRelatives,
      familyHistoryDyslipidemia: clearFamilyHistoryDyslipidemia
          ? null
          : (familyHistoryDyslipidemia ?? this.familyHistoryDyslipidemia),
      familyDyslipidemiaRelatives:
          familyDyslipidemiaRelatives ?? this.familyDyslipidemiaRelatives,
      averageSleepHours: clearAverageSleepHours
          ? null
          : (averageSleepHours ?? this.averageSleepHours),
      sleepQuality:
          clearSleepQuality ? null : (sleepQuality ?? this.sleepQuality),
      frequentNightWaking: clearFrequentNightWaking
          ? null
          : (frequentNightWaking ?? this.frequentNightWaking),
      snoring: clearSnoring ? null : (snoring ?? this.snoring),
      wakingUnrefreshed: clearWakingUnrefreshed
          ? null
          : (wakingUnrefreshed ?? this.wakingUnrefreshed),
      daytimeSleepiness: clearDaytimeSleepiness
          ? null
          : (daytimeSleepiness ?? this.daytimeSleepiness),
      exerciseFrequency: clearExerciseFrequency
          ? null
          : (exerciseFrequency ?? this.exerciseFrequency),
      activityLevel:
          clearActivityLevel ? null : (activityLevel ?? this.activityLevel),
      sedentaryLifestyle: clearSedentaryLifestyle
          ? null
          : (sedentaryLifestyle ?? this.sedentaryLifestyle),
      persistentFatigue: clearPersistentFatigue
          ? null
          : (persistentFatigue ?? this.persistentFatigue),
      stressLevel: clearStressLevel ? null : (stressLevel ?? this.stressLevel),
      anxietyOrLowMood: clearAnxietyOrLowMood
          ? null
          : (anxietyOrLowMood ?? this.anxietyOrLowMood),
      bodyImageConcerns: clearBodyImageConcerns
          ? null
          : (bodyImageConcerns ?? this.bodyImageConcerns),
      dailyActivitiesImpact: clearDailyActivitiesImpact
          ? null
          : (dailyActivitiesImpact ?? this.dailyActivitiesImpact),
      thyroidDisorder: clearThyroidDisorder
          ? null
          : (thyroidDisorder ?? this.thyroidDisorder),
      elevatedProlactin: clearElevatedProlactin
          ? null
          : (elevatedProlactin ?? this.elevatedProlactin),
      otherHormonalDisorder: clearOtherHormonalDisorder
          ? null
          : (otherHormonalDisorder ?? this.otherHormonalDisorder),
      nonPregnancyGalactorrhea: clearNonPregnancyGalactorrhea
          ? null
          : (nonPregnancyGalactorrhea ?? this.nonPregnancyGalactorrhea),
      affectingMedications: clearAffectingMedications
          ? null
          : (affectingMedications ?? this.affectingMedications),
      affectingMedicationsNote:
          affectingMedicationsNote ?? this.affectingMedicationsNote,
      suddenRapidHairGrowth: clearSuddenRapidHairGrowth
          ? null
          : (suddenRapidHairGrowth ?? this.suddenRapidHairGrowth),
      voiceDeepeningOrVirilization: clearVoiceDeepeningOrVirilization
          ? null
          : (voiceDeepeningOrVirilization ?? this.voiceDeepeningOrVirilization),
    );
  }

  Map<String, dynamic> toJson() => {
        'currentStep': currentStep,
        'currentAge': currentAge,
        'menarcheAge': menarcheAge,
        'averageCycleLengthDays': averageCycleLengthDays,
        'periodRegularity': periodRegularity?.storageKey,
        'longestIntervalDays': longestIntervalDays,
        'missedPeriods': missedPeriods?.storageKey,
        'typicalPeriodDurationDays': typicalPeriodDurationDays,
        'irregularityPersistent': irregularityPersistent?.storageKey,
        'irregularityOnsetDescription': irregularityOnsetDescription,
        'patternsChangedOverTime': patternsChangedOverTime?.storageKey,
        'hormonalContraception': hormonalContraception?.storageKey,
        'pregnancyContext': pregnancyContext?.storageKey,
        'unwantedHair': unwantedHair?.storageKey,
        'unwantedHairAreas': unwantedHairAreas,
        'unwantedHairOnset': unwantedHairOnset,
        'unwantedHairProgressive': unwantedHairProgressive?.storageKey,
        'hairRemovalFrequency': hairRemovalFrequency?.storageKey,
        'unwantedHairPersistent': unwantedHairPersistent?.storageKey,
        'mfgSelfRatings': mfgSelfRatings,
        'hasAcne': hasAcne?.storageKey,
        'acneSeverity': acneSeverity?.storageKey,
        'acneLocations': acneLocations,
        'acnePersistent': acnePersistent?.storageKey,
        'acneOnset': acneOnset,
        'scalpHairChanges': scalpHairChanges?.storageKey,
        'scalpHairPatterns': scalpHairPatterns,
        'scalpHairProgressive': scalpHairProgressive?.storageKey,
        'skinDarkeningOrThickening': skinDarkeningOrThickening?.storageKey,
        'skinTags': skinTags?.storageKey,
        'skinChangesOnset': skinChangesOnset,
        'weightKg': weightKg,
        'heightCm': heightCm,
        'waistCm': waistCm,
        'weightChanges': weightChanges?.storageKey,
        'unexplainedWeightChanges': unexplainedWeightChanges?.storageKey,
        'weightChangeTimeframe': weightChangeTimeframe,
        'difficultyManagingWeight': difficultyManagingWeight?.storageKey,
        'historyPrediabetesOrDiabetes':
            historyPrediabetesOrDiabetes?.storageKey,
        'knownInsulinResistance': knownInsulinResistance?.storageKey,
        'historyHypertension': historyHypertension?.storageKey,
        'abnormalCholesterol': abnormalCholesterol?.storageKey,
        'familyHistoryPmosOrPcos': familyHistoryPmosOrPcos?.storageKey,
        'familyPmosRelatives': familyPmosRelatives,
        'familyHistoryIrregularCycles':
            familyHistoryIrregularCycles?.storageKey,
        'familyIrregularRelatives': familyIrregularRelatives,
        'familyHistoryDiabetes': familyHistoryDiabetes?.storageKey,
        'familyDiabetesRelatives': familyDiabetesRelatives,
        'familyHistoryHypertension': familyHistoryHypertension?.storageKey,
        'familyHypertensionRelatives': familyHypertensionRelatives,
        'familyHistoryDyslipidemia': familyHistoryDyslipidemia?.storageKey,
        'familyDyslipidemiaRelatives': familyDyslipidemiaRelatives,
        'averageSleepHours': averageSleepHours,
        'sleepQuality': sleepQuality?.storageKey,
        'frequentNightWaking': frequentNightWaking?.storageKey,
        'snoring': snoring?.storageKey,
        'wakingUnrefreshed': wakingUnrefreshed?.storageKey,
        'daytimeSleepiness': daytimeSleepiness?.storageKey,
        'exerciseFrequency': exerciseFrequency?.storageKey,
        'activityLevel': activityLevel?.storageKey,
        'sedentaryLifestyle': sedentaryLifestyle?.storageKey,
        'persistentFatigue': persistentFatigue?.storageKey,
        'stressLevel': stressLevel?.storageKey,
        'anxietyOrLowMood': anxietyOrLowMood?.storageKey,
        'bodyImageConcerns': bodyImageConcerns?.storageKey,
        'dailyActivitiesImpact': dailyActivitiesImpact?.storageKey,
        'thyroidDisorder': thyroidDisorder?.storageKey,
        'elevatedProlactin': elevatedProlactin?.storageKey,
        'otherHormonalDisorder': otherHormonalDisorder?.storageKey,
        'nonPregnancyGalactorrhea': nonPregnancyGalactorrhea?.storageKey,
        'affectingMedications': affectingMedications?.storageKey,
        'affectingMedicationsNote': affectingMedicationsNote,
        'suddenRapidHairGrowth': suddenRapidHairGrowth?.storageKey,
        'voiceDeepeningOrVirilization':
            voiceDeepeningOrVirilization?.storageKey,
      };

  String toJsonString() => jsonEncode(toJson());

  factory PmosScreeningAnswers.fromJsonString(String raw) {
    if (raw.trim().isEmpty) return const PmosScreeningAnswers();
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return PmosScreeningAnswers.fromJson(decoded);
  }

  factory PmosScreeningAnswers.fromJson(Map<String, dynamic> json) {
    List<String> strList(String key) {
      final raw = json[key] as List<dynamic>?;
      if (raw == null) return const [];
      return raw.map((e) => e.toString()).toList();
    }

    Map<String, int> intMap(String key) {
      final raw = json[key] as Map<String, dynamic>?;
      if (raw == null) return const {};
      return raw.map((k, v) => MapEntry(k, (v as num).toInt()));
    }

    return PmosScreeningAnswers(
      currentStep: (json['currentStep'] as num?)?.toInt() ?? 0,
      currentAge: (json['currentAge'] as num?)?.toInt(),
      menarcheAge: (json['menarcheAge'] as num?)?.toInt(),
      averageCycleLengthDays:
          (json['averageCycleLengthDays'] as num?)?.toInt(),
      periodRegularity: PeriodRegularityAnswer.fromKey(
        json['periodRegularity'] as String?,
      ),
      longestIntervalDays: (json['longestIntervalDays'] as num?)?.toInt(),
      missedPeriods:
          TriStateAnswer.fromKey(json['missedPeriods'] as String?),
      typicalPeriodDurationDays:
          (json['typicalPeriodDurationDays'] as num?)?.toInt(),
      irregularityPersistent: TriStateAnswer.fromKey(
        json['irregularityPersistent'] as String?,
      ),
      irregularityOnsetDescription:
          json['irregularityOnsetDescription'] as String?,
      patternsChangedOverTime: TriStateAnswer.fromKey(
        json['patternsChangedOverTime'] as String?,
      ),
      hormonalContraception: TriStateAnswer.fromKey(
        json['hormonalContraception'] as String?,
      ),
      pregnancyContext: PregnancyContext.fromKey(
        json['pregnancyContext'] as String?,
      ),
      unwantedHair:
          TriStateAnswer.fromKey(json['unwantedHair'] as String?),
      unwantedHairAreas: strList('unwantedHairAreas'),
      unwantedHairOnset: json['unwantedHairOnset'] as String?,
      unwantedHairProgressive: TriStateAnswer.fromKey(
        json['unwantedHairProgressive'] as String?,
      ),
      hairRemovalFrequency: HairRemovalFrequency.fromKey(
        json['hairRemovalFrequency'] as String?,
      ),
      unwantedHairPersistent: TriStateAnswer.fromKey(
        json['unwantedHairPersistent'] as String?,
      ),
      mfgSelfRatings: intMap('mfgSelfRatings'),
      hasAcne: TriStateAnswer.fromKey(json['hasAcne'] as String?),
      acneSeverity: AcneSeverity.fromKey(json['acneSeverity'] as String?),
      acneLocations: strList('acneLocations'),
      acnePersistent:
          TriStateAnswer.fromKey(json['acnePersistent'] as String?),
      acneOnset: json['acneOnset'] as String?,
      scalpHairChanges:
          TriStateAnswer.fromKey(json['scalpHairChanges'] as String?),
      scalpHairPatterns: strList('scalpHairPatterns'),
      scalpHairProgressive: TriStateAnswer.fromKey(
        json['scalpHairProgressive'] as String?,
      ),
      skinDarkeningOrThickening: TriStateAnswer.fromKey(
        json['skinDarkeningOrThickening'] as String?,
      ),
      skinTags: TriStateAnswer.fromKey(json['skinTags'] as String?),
      skinChangesOnset: json['skinChangesOnset'] as String?,
      weightKg: (json['weightKg'] as num?)?.toDouble(),
      heightCm: (json['heightCm'] as num?)?.toDouble(),
      waistCm: (json['waistCm'] as num?)?.toDouble(),
      weightChanges:
          TriStateAnswer.fromKey(json['weightChanges'] as String?),
      unexplainedWeightChanges: TriStateAnswer.fromKey(
        json['unexplainedWeightChanges'] as String?,
      ),
      weightChangeTimeframe: json['weightChangeTimeframe'] as String?,
      difficultyManagingWeight: TriStateAnswer.fromKey(
        json['difficultyManagingWeight'] as String?,
      ),
      historyPrediabetesOrDiabetes: TriStateAnswer.fromKey(
        json['historyPrediabetesOrDiabetes'] as String?,
      ),
      knownInsulinResistance: TriStateAnswer.fromKey(
        json['knownInsulinResistance'] as String?,
      ),
      historyHypertension: TriStateAnswer.fromKey(
        json['historyHypertension'] as String?,
      ),
      abnormalCholesterol: TriStateAnswer.fromKey(
        json['abnormalCholesterol'] as String?,
      ),
      familyHistoryPmosOrPcos: TriStateAnswer.fromKey(
        json['familyHistoryPmosOrPcos'] as String?,
      ),
      familyPmosRelatives: strList('familyPmosRelatives'),
      familyHistoryIrregularCycles: TriStateAnswer.fromKey(
        json['familyHistoryIrregularCycles'] as String?,
      ),
      familyIrregularRelatives: strList('familyIrregularRelatives'),
      familyHistoryDiabetes: TriStateAnswer.fromKey(
        json['familyHistoryDiabetes'] as String?,
      ),
      familyDiabetesRelatives: strList('familyDiabetesRelatives'),
      familyHistoryHypertension: TriStateAnswer.fromKey(
        json['familyHistoryHypertension'] as String?,
      ),
      familyHypertensionRelatives: strList('familyHypertensionRelatives'),
      familyHistoryDyslipidemia: TriStateAnswer.fromKey(
        json['familyHistoryDyslipidemia'] as String?,
      ),
      familyDyslipidemiaRelatives: strList('familyDyslipidemiaRelatives'),
      averageSleepHours: (json['averageSleepHours'] as num?)?.toDouble(),
      sleepQuality:
          SleepQualityAnswer.fromKey(json['sleepQuality'] as String?),
      frequentNightWaking: TriStateAnswer.fromKey(
        json['frequentNightWaking'] as String?,
      ),
      snoring: TriStateAnswer.fromKey(json['snoring'] as String?),
      wakingUnrefreshed: TriStateAnswer.fromKey(
        json['wakingUnrefreshed'] as String?,
      ),
      daytimeSleepiness: TriStateAnswer.fromKey(
        json['daytimeSleepiness'] as String?,
      ),
      exerciseFrequency: ExerciseFrequencyAnswer.fromKey(
        json['exerciseFrequency'] as String?,
      ),
      activityLevel: ActivityLevelAnswer.fromKey(
        json['activityLevel'] as String?,
      ),
      sedentaryLifestyle: TriStateAnswer.fromKey(
        json['sedentaryLifestyle'] as String?,
      ),
      persistentFatigue: TriStateAnswer.fromKey(
        json['persistentFatigue'] as String?,
      ),
      stressLevel:
          DailyImpactLevel.fromKey(json['stressLevel'] as String?),
      anxietyOrLowMood:
          TriStateAnswer.fromKey(json['anxietyOrLowMood'] as String?),
      bodyImageConcerns:
          TriStateAnswer.fromKey(json['bodyImageConcerns'] as String?),
      dailyActivitiesImpact: DailyImpactLevel.fromKey(
        json['dailyActivitiesImpact'] as String?,
      ),
      thyroidDisorder:
          TriStateAnswer.fromKey(json['thyroidDisorder'] as String?),
      elevatedProlactin:
          TriStateAnswer.fromKey(json['elevatedProlactin'] as String?),
      otherHormonalDisorder: TriStateAnswer.fromKey(
        json['otherHormonalDisorder'] as String?,
      ),
      nonPregnancyGalactorrhea: TriStateAnswer.fromKey(
        json['nonPregnancyGalactorrhea'] as String?,
      ),
      affectingMedications: TriStateAnswer.fromKey(
        json['affectingMedications'] as String?,
      ),
      affectingMedicationsNote: json['affectingMedicationsNote'] as String?,
      suddenRapidHairGrowth: TriStateAnswer.fromKey(
        json['suddenRapidHairGrowth'] as String?,
      ),
      voiceDeepeningOrVirilization: TriStateAnswer.fromKey(
        json['voiceDeepeningOrVirilization'] as String?,
      ),
    );
  }
}

class PmosScreeningResult {
  const PmosScreeningResult({
    required this.outcome,
    required this.pathway,
    required this.contributingPatterns,
    required this.missingInformation,
    required this.supportingContext,
    required this.alternativeContextNotes,
    required this.hasVirilizationNotice,
    this.virilizationMessage,
    required this.guidanceMessage,
    required this.disclaimer,
  });

  final PmosScreeningOutcome outcome;
  final ScreeningPathway pathway;
  final List<String> contributingPatterns;
  final List<String> missingInformation;
  final List<String> supportingContext;
  final List<String> alternativeContextNotes;
  final bool hasVirilizationNotice;
  final String? virilizationMessage;
  final String guidanceMessage;
  final String disclaimer;

  Map<String, dynamic> toJson() => {
        'outcome': outcome.storageKey,
        'pathway': pathway.storageKey,
        'contributingPatterns': contributingPatterns,
        'missingInformation': missingInformation,
        'supportingContext': supportingContext,
        'alternativeContextNotes': alternativeContextNotes,
        'hasVirilizationNotice': hasVirilizationNotice,
        'virilizationMessage': virilizationMessage,
        'guidanceMessage': guidanceMessage,
        'disclaimer': disclaimer,
      };

  String toJsonString() => jsonEncode(toJson());

  factory PmosScreeningResult.fromJsonString(String raw) {
    return PmosScreeningResult.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }

  factory PmosScreeningResult.fromJson(Map<String, dynamic> json) {
    List<String> strList(String key) {
      final raw = json[key] as List<dynamic>? ?? const [];
      return raw.map((e) => e.toString()).toList();
    }

    return PmosScreeningResult(
      outcome: PmosScreeningOutcome.fromKey(json['outcome'] as String?),
      pathway: ScreeningPathway.fromKey(json['pathway'] as String?),
      contributingPatterns: strList('contributingPatterns'),
      missingInformation: strList('missingInformation'),
      supportingContext: strList('supportingContext'),
      alternativeContextNotes: strList('alternativeContextNotes'),
      hasVirilizationNotice: json['hasVirilizationNotice'] as bool? ?? false,
      virilizationMessage: json['virilizationMessage'] as String?,
      guidanceMessage: json['guidanceMessage'] as String? ?? '',
      disclaimer: json['disclaimer'] as String? ?? '',
    );
  }
}

class ResearchConsentState {
  const ResearchConsentState({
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

enum LabEntrySource {
  fromReport('fromReport', 'From medical report'),
  manual('manual', 'Entered manually');

  const LabEntrySource(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static LabEntrySource fromKey(String? key) {
    for (final v in LabEntrySource.values) {
      if (v.storageKey == key) return v;
    }
    return LabEntrySource.manual;
  }
}

class PmosPhysicalAssessmentData {
  const PmosPhysicalAssessmentData({
    this.assessedAndrogenExcess = false,
    this.assessedAcneAndHair = false,
    this.assessedOvulatoryDysfunction = false,
    this.assessedMetabolicPhysical = false,
    this.assessmentDate,
    this.clinicianNotes,
  });

  final bool assessedAndrogenExcess;
  final bool assessedAcneAndHair;
  final bool assessedOvulatoryDysfunction;
  final bool assessedMetabolicPhysical;
  final String? assessmentDate; // YYYY-MM-DD
  final String? clinicianNotes;

  bool get hasAnyAssessment =>
      assessedAndrogenExcess ||
      assessedAcneAndHair ||
      assessedOvulatoryDysfunction ||
      assessedMetabolicPhysical ||
      (clinicianNotes?.trim().isNotEmpty ?? false);

  PmosPhysicalAssessmentData copyWith({
    bool? assessedAndrogenExcess,
    bool? assessedAcneAndHair,
    bool? assessedOvulatoryDysfunction,
    bool? assessedMetabolicPhysical,
    String? assessmentDate,
    bool clearDate = false,
    String? clinicianNotes,
  }) {
    return PmosPhysicalAssessmentData(
      assessedAndrogenExcess:
          assessedAndrogenExcess ?? this.assessedAndrogenExcess,
      assessedAcneAndHair: assessedAcneAndHair ?? this.assessedAcneAndHair,
      assessedOvulatoryDysfunction:
          assessedOvulatoryDysfunction ?? this.assessedOvulatoryDysfunction,
      assessedMetabolicPhysical:
          assessedMetabolicPhysical ?? this.assessedMetabolicPhysical,
      assessmentDate:
          clearDate ? null : (assessmentDate ?? this.assessmentDate),
      clinicianNotes: clinicianNotes ?? this.clinicianNotes,
    );
  }

  Map<String, dynamic> toJson() => {
        'assessedAndrogenExcess': assessedAndrogenExcess,
        'assessedAcneAndHair': assessedAcneAndHair,
        'assessedOvulatoryDysfunction': assessedOvulatoryDysfunction,
        'assessedMetabolicPhysical': assessedMetabolicPhysical,
        'assessmentDate': assessmentDate,
        'clinicianNotes': clinicianNotes,
      };

  String toJsonString() => jsonEncode(toJson());

  factory PmosPhysicalAssessmentData.fromJsonString(String raw) {
    if (raw.trim().isEmpty) return const PmosPhysicalAssessmentData();
    return PmosPhysicalAssessmentData.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }

  factory PmosPhysicalAssessmentData.fromJson(Map<String, dynamic> json) {
    return PmosPhysicalAssessmentData(
      assessedAndrogenExcess: json['assessedAndrogenExcess'] as bool? ?? false,
      assessedAcneAndHair: json['assessedAcneAndHair'] as bool? ?? false,
      assessedOvulatoryDysfunction:
          json['assessedOvulatoryDysfunction'] as bool? ?? false,
      assessedMetabolicPhysical:
          json['assessedMetabolicPhysical'] as bool? ?? false,
      assessmentDate: json['assessmentDate'] as String?,
      clinicianNotes: json['clinicianNotes'] as String?,
    );
  }
}

class PmosLabTestRecord {
  const PmosLabTestRecord({
    required this.id,
    required this.testName,
    required this.resultValue,
    this.unit,
    this.referenceRange,
    this.testDate,
    this.laboratoryName,
    this.entrySource = LabEntrySource.manual,
  });

  final String id;
  final String testName;
  final String resultValue;
  final String? unit;
  final String? referenceRange;
  final String? testDate; // YYYY-MM-DD
  final String? laboratoryName;
  final LabEntrySource entrySource;

  static const List<String> commonTestNames = [
    'Total testosterone',
    'Free testosterone',
    'SHBG',
    'Free androgen index',
    'TSH',
    'Prolactin',
    '17-hydroxyprogesterone',
    'FSH',
    'Other test',
  ];

  Map<String, dynamic> toJson() => {
        'id': id,
        'testName': testName,
        'resultValue': resultValue,
        'unit': unit,
        'referenceRange': referenceRange,
        'testDate': testDate,
        'laboratoryName': laboratoryName,
        'entrySource': entrySource.storageKey,
      };

  factory PmosLabTestRecord.fromJson(Map<String, dynamic> json) {
    return PmosLabTestRecord(
      id: json['id'] as String? ?? '',
      testName: json['testName'] as String? ?? 'Other test',
      resultValue: json['resultValue'] as String? ?? '',
      unit: json['unit'] as String?,
      referenceRange: json['referenceRange'] as String?,
      testDate: json['testDate'] as String?,
      laboratoryName: json['laboratoryName'] as String?,
      entrySource: LabEntrySource.fromKey(json['entrySource'] as String?),
    );
  }

  static List<PmosLabTestRecord> decodeList(String raw) {
    if (raw.trim().isEmpty) return const [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => PmosLabTestRecord.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static String encodeList(List<PmosLabTestRecord> list) =>
      jsonEncode(list.map((e) => e.toJson()).toList());
}

class PmosClinicalAssessmentModel {
  const PmosClinicalAssessmentModel({
    required this.id,
    this.physical = const PmosPhysicalAssessmentData(),
    this.labTests = const [],
    this.ultrasoundExamDate,
    this.ultrasoundMorphologyAssessed,
    this.ultrasoundFindings,
    this.ultrasoundMeasurements,
    this.amhTestDate,
    this.amhResultValue,
    this.amhUnit,
    this.amhReferenceInfo,
  });

  final String id;
  final PmosPhysicalAssessmentData physical;
  final List<PmosLabTestRecord> labTests;
  final String? ultrasoundExamDate;
  final bool? ultrasoundMorphologyAssessed;
  final String? ultrasoundFindings;
  final String? ultrasoundMeasurements;
  final String? amhTestDate;
  final String? amhResultValue;
  final String? amhUnit;
  final String? amhReferenceInfo;

  bool get hasAnyTestsRecorded =>
      labTests.isNotEmpty ||
      ultrasoundMorphologyAssessed == true ||
      (ultrasoundFindings?.trim().isNotEmpty ?? false) ||
      (amhResultValue?.trim().isNotEmpty ?? false);
}

/// Section 14 explicit clinical status labels: distinguishes user symptoms,
/// recorded tests, clinical evaluation, and previous diagnosis, while NEVER
/// confirming PMOS in Flora.
class PmosClinicalStatusSummary {
  const PmosClinicalStatusSummary({
    required this.symptomsReported,
    required this.testsRecorded,
    required this.clinicalEvaluationRecorded,
    required this.previousDiagnosisRecorded,
  });

  final bool symptomsReported;
  final bool testsRecorded;
  final bool clinicalEvaluationRecorded;
  final bool previousDiagnosisRecorded;

  static const String alwaysNotEstablishedLabel =
      'Diagnosis Not Established in Flora';
}
