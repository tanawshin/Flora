import 'pmos_models.dart';

enum _DomainAssessment {
  present,
  absent,
  mildOrUncertain,
  confounded,
  missing,
}

/// Cautious, evidence-informed PMOS Virtual Screening interpreter.
/// Completely separate from Flora's menstrual cycle prediction engine (`lib/prediction/`).
/// Never diagnoses PMOS, never uses arbitrary additive scores, and never lets
/// acne alone, scalp hair loss alone, BMI, family history, or lifestyle decide an outcome.
abstract final class PmosScreeningEngine {
  static const String introDescription =
      'Flora\'s PMOS Assessment helps you understand whether certain menstrual, hormonal, and metabolic patterns may warrant further medical evaluation. By answering a few questions about your health and symptoms and organizing relevant clinical notes, you can receive a clear informational overview ahead of seeing a clinician.\n\nQuestionnaires cannot diagnose PMOS. A qualified healthcare professional must conduct an appropriate clinical assessment.';

  static const String screeningDisclaimer =
      'This assessment support tool is intended for informational purposes only. Questionnaires cannot diagnose PMOS or replace professional medical evaluation. Please consult a qualified healthcare professional for diagnosis and care.';

  static const String virilizationEvaluationMessage =
      'You reported rapid-onset unwanted hair growth or voice deepening. Because sudden or rapidly progressing changes warrant timely clinical assessment, consider speaking promptly with a qualified healthcare professional.';

  static PmosScreeningResult evaluate(PmosScreeningAnswers answers) {
    final contributingPatterns = <String>[];
    final missingInformation = <String>[];
    final supportingContext = <String>[];
    final alternativeContextNotes = <String>[];

    // 1. Select age-appropriate pathway (adult vs. adolescent)
    final yearsPostMenarche = answers.yearsSinceMenarche;
    final bool isAdolescent = (answers.currentAge != null &&
            answers.currentAge! < 18) ||
        (answers.currentAge != null &&
            answers.currentAge! < 20 &&
            yearsPostMenarche != null &&
            yearsPostMenarche <= 3) ||
        (answers.currentAge == null &&
            yearsPostMenarche != null &&
            yearsPostMenarche <= 3);

    final pathway =
        isAdolescent ? ScreeningPathway.adolescent : ScreeningPathway.adult;

    if (answers.currentAge == null) {
      missingInformation.add('Current age');
    }
    if (isAdolescent && answers.menarcheAge == null) {
      missingInformation.add('Age at first menstruation (menarche)');
    }

    // 2. Assess confounding pregnancy/contraception context & Section 7C medical factors
    final isPregnantOrBreastfeeding =
        answers.pregnancyContext == PregnancyContext.currentlyPregnant ||
            answers.pregnancyContext == PregnancyContext.recentlyPregnant ||
            answers.pregnancyContext == PregnancyContext.breastfeeding;

    if (isPregnantOrBreastfeeding) {
      alternativeContextNotes.add(
        'Current pregnancy, recent pregnancy, or breastfeeding can naturally alter menstrual cycles and hormone levels.',
      );
    }
    if (answers.hormonalContraception == TriStateAnswer.yes) {
      alternativeContextNotes.add(
        'Hormonal contraception can mask or modify natural bleeding intervals and certain dermatological patterns.',
      );
    }
    if (answers.thyroidDisorder == TriStateAnswer.yes) {
      alternativeContextNotes.add(
        'Reported thyroid condition: thyroid changes can influence menstrual regularity and should be considered by a clinician.',
      );
    }
    if (answers.elevatedProlactin == TriStateAnswer.yes) {
      alternativeContextNotes.add(
        'Reported elevated prolactin: prolactin levels can independently affect ovulation and cycle timing.',
      );
    }
    if (answers.otherHormonalDisorder == TriStateAnswer.yes) {
      alternativeContextNotes.add(
        'Other reported hormonal condition may offer an alternative explanation for cycle or symptom patterns.',
      );
    }
    if (answers.nonPregnancyGalactorrhea == TriStateAnswer.yes) {
      alternativeContextNotes.add(
        'Breast milk discharge outside pregnancy or breastfeeding warrants clinical review with a healthcare professional.',
      );
    }
    if (answers.affectingMedications == TriStateAnswer.yes) {
      final detail = answers.affectingMedicationsNote?.trim();
      alternativeContextNotes.add(
        detail != null && detail.isNotEmpty
            ? 'Medications noted ($detail) may influence menstrual cycles or hormone balance.'
            : 'Current medications may influence menstrual cycles or hormone levels.',
      );
    }

    // 3. Domain 1: Menstrual / Ovulatory Dysfunction
    final menstrualDomain = _evaluateMenstrualDomain(
      answers: answers,
      pathway: pathway,
      yearsPostMenarche: yearsPostMenarche,
      isPregnantOrBreastfeeding: isPregnantOrBreastfeeding,
      contributingPatterns: contributingPatterns,
      missingInformation: missingInformation,
      alternativeContextNotes: alternativeContextNotes,
    );

    // 4. Domain 2: Possible Clinical Hyperandrogenism (Hirsutism weighted stronger)
    final hyperandrogenismDomain = _evaluateHyperandrogenismDomain(
      answers: answers,
      contributingPatterns: contributingPatterns,
      missingInformation: missingInformation,
      supportingContext: supportingContext,
    );

    // 5. Supporting Context (NEVER independently determines screening outcome)
    _collectSupportingContext(
      answers: answers,
      supportingContext: supportingContext,
    );

    // 6. Map Core Domains to the 4 Non-Diagnostic Screening Categories
    final PmosScreeningOutcome outcome;
    if (menstrualDomain == _DomainAssessment.present &&
        hyperandrogenismDomain == _DomainAssessment.present) {
      outcome = PmosScreeningOutcome.multipleIndicatorsPresent;
    } else if (menstrualDomain == _DomainAssessment.present ||
        hyperandrogenismDomain == _DomainAssessment.present) {
      outcome = PmosScreeningOutcome.someIndicatorsPresent;
    } else if (menstrualDomain == _DomainAssessment.absent &&
        hyperandrogenismDomain == _DomainAssessment.absent) {
      outcome = PmosScreeningOutcome.fewProminentIndicators;
    } else {
      outcome = PmosScreeningOutcome.insufficientInformation;
    }

    // 7. Virilization safety check (independent of PMOS category)
    final hasVirilizationNotice =
        answers.suddenRapidHairGrowth == TriStateAnswer.yes ||
            answers.voiceDeepeningOrVirilization == TriStateAnswer.yes;

    // 8. Calm, non-diagnostic guidance message
    final guidanceMessage = _buildGuidanceMessage(
      outcome: outcome,
      pathway: pathway,
      hasConfoundingNotes: alternativeContextNotes.isNotEmpty,
      hasMissingInfo: missingInformation.isNotEmpty,
    );

    return PmosScreeningResult(
      outcome: outcome,
      pathway: pathway,
      contributingPatterns: contributingPatterns,
      missingInformation: missingInformation,
      supportingContext: supportingContext,
      alternativeContextNotes: alternativeContextNotes,
      hasVirilizationNotice: hasVirilizationNotice,
      virilizationMessage:
          hasVirilizationNotice ? virilizationEvaluationMessage : null,
      guidanceMessage: guidanceMessage,
      disclaimer: screeningDisclaimer,
    );
  }

  static _DomainAssessment _evaluateMenstrualDomain({
    required PmosScreeningAnswers answers,
    required ScreeningPathway pathway,
    required int? yearsPostMenarche,
    required bool isPregnantOrBreastfeeding,
    required List<String> contributingPatterns,
    required List<String> missingInformation,
    required List<String> alternativeContextNotes,
  }) {
    final bool hasCycleLength = answers.averageCycleLengthDays != null;
    final bool hasLongestInterval = answers.longestIntervalDays != null;
    final bool hasRegularity = answers.periodRegularity != null &&
        answers.periodRegularity != PeriodRegularityAnswer.unsure;
    final bool hasMissed = answers.missedPeriods != null &&
        answers.missedPeriods != TriStateAnswer.unsure;

    if (!hasCycleLength && !hasLongestInterval && !hasRegularity && !hasMissed) {
      missingInformation.add('Menstrual regularity and typical cycle length');
      return _DomainAssessment.missing;
    }

    if (pathway == ScreeningPathway.adolescent) {
      // Early post-menarche physiological variability: do NOT apply adult thresholds.
      if (yearsPostMenarche != null && yearsPostMenarche < 1) {
        alternativeContextNotes.add(
          'Cycles within the first year after menarche are commonly irregular while hormonal rhythms mature. Adult cycle-length thresholds are not applied.',
        );
        return _DomainAssessment.confounded;
      }

      if (isPregnantOrBreastfeeding) {
        return _DomainAssessment.confounded;
      }

      final bool earlyAdolescent =
          yearsPostMenarche != null && yearsPostMenarche < 3;
      final int maxThreshold = earlyAdolescent ? 45 : 35;
      final int longestGapThreshold = earlyAdolescent ? 90 : 45;

      final bool irregularReported =
          answers.periodRegularity == PeriodRegularityAnswer.irregular &&
              (answers.irregularityPersistent == TriStateAnswer.yes ||
                  !earlyAdolescent);
      final bool outOfRangeLength = answers.averageCycleLengthDays != null &&
          (answers.averageCycleLengthDays! < 21 ||
              answers.averageCycleLengthDays! > maxThreshold);
      final bool longGap = answers.longestIntervalDays != null &&
          answers.longestIntervalDays! > longestGapThreshold;
      final bool missedReported =
          answers.missedPeriods == TriStateAnswer.yes && !earlyAdolescent;

      if (irregularReported || outOfRangeLength || longGap || missedReported) {
        if (answers.hormonalContraception == TriStateAnswer.yes &&
            answers.irregularityPersistent != TriStateAnswer.yes) {
          return _DomainAssessment.confounded;
        }
        contributingPatterns.add(
          earlyAdolescent
              ? 'Adolescent cycle pattern outside expected 1–3 years post-menarche intervals (${answers.averageCycleLengthDays != null ? '${answers.averageCycleLengthDays}d average' : 'irregular/long intervals'}).'
              : 'Adolescent cycle irregularity or extended intervals beyond 3 years post-menarche.',
        );
        return _DomainAssessment.present;
      }

      if (answers.hormonalContraception == TriStateAnswer.yes &&
          answers.periodRegularity == PeriodRegularityAnswer.regular) {
        return _DomainAssessment.confounded;
      }

      if (answers.periodRegularity == PeriodRegularityAnswer.regular ||
          (answers.averageCycleLengthDays != null &&
              answers.averageCycleLengthDays! >= 21 &&
              answers.averageCycleLengthDays! <= maxThreshold &&
              answers.missedPeriods != TriStateAnswer.yes)) {
        return _DomainAssessment.absent;
      }

      missingInformation.add('Additional details on adolescent cycle persistence');
      return _DomainAssessment.missing;
    }

    // Adult pathway
    if (isPregnantOrBreastfeeding) {
      return _DomainAssessment.confounded;
    }

    final bool irregularFlag =
        answers.periodRegularity == PeriodRegularityAnswer.irregular;
    final bool abnormalCycleLen = answers.averageCycleLengthDays != null &&
        (answers.averageCycleLengthDays! < 21 ||
            answers.averageCycleLengthDays! > 35);
    final bool longInterval = answers.longestIntervalDays != null &&
        answers.longestIntervalDays! > 45;
    final bool missedPeriods = answers.missedPeriods == TriStateAnswer.yes;

    if (irregularFlag || abnormalCycleLen || longInterval || missedPeriods) {
      if (answers.hormonalContraception == TriStateAnswer.yes &&
          answers.irregularityPersistent != TriStateAnswer.yes) {
        return _DomainAssessment.confounded;
      }
      final details = <String>[
        if (irregularFlag) 'irregular periods',
        if (abnormalCycleLen)
          'average cycle length of ${answers.averageCycleLengthDays} days',
        if (longInterval)
          'longest interval of ${answers.longestIntervalDays} days',
        if (missedPeriods) 'missed periods',
      ].join(', ');
      contributingPatterns.add('Menstrual pattern indicator: $details.');
      return _DomainAssessment.present;
    }

    if (answers.hormonalContraception == TriStateAnswer.yes) {
      return _DomainAssessment.confounded;
    }

    if (answers.periodRegularity == PeriodRegularityAnswer.regular ||
        (answers.averageCycleLengthDays != null &&
            answers.averageCycleLengthDays! >= 21 &&
            answers.averageCycleLengthDays! <= 35 &&
            answers.missedPeriods != TriStateAnswer.yes)) {
      return _DomainAssessment.absent;
    }

    missingInformation.add('Menstrual cycle regularity confirmation');
    return _DomainAssessment.missing;
  }

  static _DomainAssessment _evaluateHyperandrogenismDomain({
    required PmosScreeningAnswers answers,
    required List<String> contributingPatterns,
    required List<String> missingInformation,
    required List<String> supportingContext,
  }) {
    // Acne alone and scalp hair changes alone NEVER establish clinical hyperandrogenism.
    if (answers.hasAcne == TriStateAnswer.yes) {
      final severity = answers.acneSeverity?.label ?? 'unspecified severity';
      supportingContext.add(
        'Acne reported ($severity; acne alone does not determine PMOS screening status).',
      );
    }
    if (answers.scalpHairChanges == TriStateAnswer.yes) {
      supportingContext.add(
        'Scalp hair thinning or shedding reported (scalp hair changes alone do not determine PMOS screening status).',
      );
    }
    if (answers.skinDarkeningOrThickening == TriStateAnswer.yes ||
        answers.skinTags == TriStateAnswer.yes) {
      supportingContext.add(
        'Skin changes reported (darkened/thickened skin patches or skin tags); useful metabolic/dermatological context for a clinician.',
      );
    }

    if (answers.unwantedHair == null ||
        answers.unwantedHair == TriStateAnswer.unsure) {
      missingInformation.add('Unwanted facial or body hair assessment');
      return _DomainAssessment.missing;
    }

    if (answers.unwantedHair == TriStateAnswer.no) {
      return _DomainAssessment.absent;
    }

    // Hirsutism is weighted prominently only with persistent/corroborated pattern.
    final bool hasCorroboration =
        answers.unwantedHairPersistent == TriStateAnswer.yes ||
            answers.unwantedHairProgressive == TriStateAnswer.yes ||
            answers.unwantedHairAreas.isNotEmpty ||
            answers.hairRemovalFrequency == HairRemovalFrequency.weekly ||
            answers.hairRemovalFrequency == HairRemovalFrequency.daily;

    if (hasCorroboration) {
      final areasText = answers.unwantedHairAreas.isNotEmpty
          ? ' across ${answers.unwantedHairAreas.join(', ')}'
          : '';
      contributingPatterns.add(
        'Reported unwanted facial or body hair growth$areasText.',
      );
      if (answers.mfgSelfRatings.isNotEmpty) {
        final totalSelfScore =
            answers.mfgSelfRatings.values.fold<int>(0, (a, b) => a + b);
        supportingContext.add(
          'Optional 9-area self-assessment completed (self-reported total $totalSelfScore; informational only).',
        );
      }
      return _DomainAssessment.present;
    }

    missingInformation.add(
      'Follow-up details for unwanted hair growth (affected areas or persistence)',
    );
    return _DomainAssessment.mildOrUncertain;
  }

  static void _collectSupportingContext({
    required PmosScreeningAnswers answers,
    required List<String> supportingContext,
  }) {
    final bmi = answers.computedBmi;
    if (bmi != null) {
      supportingContext.add(
        'Calculated BMI: ${bmi.toStringAsFixed(1)} kg/m² (supporting context only; does not determine screening results).',
      );
    }
    if (answers.unexplainedWeightChanges == TriStateAnswer.yes ||
        answers.difficultyManagingWeight == TriStateAnswer.yes ||
        answers.historyPrediabetesOrDiabetes == TriStateAnswer.yes ||
        answers.knownInsulinResistance == TriStateAnswer.yes ||
        answers.historyHypertension == TriStateAnswer.yes ||
        answers.abnormalCholesterol == TriStateAnswer.yes) {
      supportingContext.add(
        'Metabolic health context reported (weight changes, insulin/glucose, blood pressure, or lipid history); does not independently determine PMOS screening outcomes.',
      );
    }

    final familyFindings = <String>[];
    if (answers.familyHistoryPmosOrPcos == TriStateAnswer.yes) {
      final rel = answers.familyPmosRelatives.isNotEmpty
          ? ' (${answers.familyPmosRelatives.join(', ')})'
          : '';
      familyFindings.add('PMOS / recorded PCOS$rel');
    }
    if (answers.familyHistoryIrregularCycles == TriStateAnswer.yes) {
      familyFindings.add('irregular cycles');
    }
    if (answers.familyHistoryDiabetes == TriStateAnswer.yes) {
      familyFindings.add('type 2 diabetes');
    }
    if (answers.familyHistoryHypertension == TriStateAnswer.yes) {
      familyFindings.add('hypertension');
    }
    if (answers.familyHistoryDyslipidemia == TriStateAnswer.yes) {
      familyFindings.add('abnormal cholesterol');
    }
    if (familyFindings.isNotEmpty) {
      supportingContext.add(
        'Family health history noted: ${familyFindings.join(', ')} (supporting context only).',
      );
    }

    if (answers.sleepQuality == SleepQualityAnswer.poor ||
        answers.snoring == TriStateAnswer.yes ||
        answers.daytimeSleepiness == TriStateAnswer.yes ||
        answers.persistentFatigue == TriStateAnswer.yes ||
        answers.anxietyOrLowMood == TriStateAnswer.yes) {
      supportingContext.add(
        'Sleep and general well-being observations recorded separately for holistic discussion with a clinician.',
      );
    }
  }

  static String _buildGuidanceMessage({
    required PmosScreeningOutcome outcome,
    required ScreeningPathway pathway,
    required bool hasConfoundingNotes,
    required bool hasMissingInfo,
  }) {
    final pathwayNote = pathway == ScreeningPathway.adolescent
        ? ' Because adolescent menstrual cycles can naturally vary for up to several years after menarche, clinical assessment uses age-appropriate criteria.'
        : '';

    return switch (outcome) {
      PmosScreeningOutcome.multipleIndicatorsPresent =>
        'Your responses include patterns across both menstrual timing and androgen-related hair observations that are commonly reviewed during a clinical evaluation for PMOS.$pathwayNote Consider sharing these observations with a qualified healthcare professional—they are screening categories, not a diagnosis.',
      PmosScreeningOutcome.someIndicatorsPresent =>
        'Your responses show one prominent indicator area alongside your other notes.$pathwayNote If these symptoms are persistent or bothersome, discussing them with a qualified healthcare professional can help clarify potential causes.',
      PmosScreeningOutcome.fewProminentIndicators =>
        'Based on the questions answered, neither core indicator area (cycle irregularity nor persistent hirsutism) appeared prominent.$pathwayNote${hasMissingInfo ? ' Some optional questions were skipped and not assumed negative.' : ''} If you still have health questions or new symptoms, a clinician can provide individualized guidance.',
      PmosScreeningOutcome.insufficientInformation =>
        'There is not enough clear core information—either because key questions were skipped or because factors such as recent pregnancy, breastfeeding, hormonal contraception, or early post-menarche development make pattern interpretation uncertain.$pathwayNote${hasConfoundingNotes ? ' Review the medical context notes below and consider consulting a healthcare professional if you want personalized clarity.' : ' You may revisit skipped items or discuss your cycle history with a healthcare professional.'}',
    };
  }
}
