import '../core/utils/date_utils.dart';
import 'pregnancy_models.dart';

/// Deterministic, evidence-based clinical rules evaluating individual intercourse
/// events and contraceptive usage using method-specific guidance.
abstract final class PregnancyRiskRules {
  static EventAssessmentDetail assessEvent({
    required IntercourseEventModel event,
    required DateTime referenceNow,
    required DateTime? fertileWindowStart,
    required DateTime? fertileWindowEnd,
  }) {
    final eventDate = FloraDateUtils.dateOnly(event.occurredDate);
    final nowDate = FloraDateUtils.dateOnly(referenceNow);
    final dayDelta = FloraDateUtils.daysBetween(eventDate, nowDate);
    final hoursSince = dayDelta >= 0 ? dayDelta * 24 : 0;
    final within120Hours = dayDelta >= 0 && dayDelta <= 5;

    final inFertileWindow = fertileWindowStart != null &&
        fertileWindowEnd != null &&
        FloraDateUtils.daysBetween(fertileWindowStart, eventDate) >= 0 &&
        FloraDateUtils.daysBetween(eventDate, fertileWindowEnd) >= 0;

    // Non-vaginal sexual activity without semen exposure at the vaginal opening
    // should not be classified as a pregnancy exposure.
    final bool hasSemenInside =
        event.ejaculationStatus == EjaculationStatus.insideVagina;
    final bool nonVaginalOnly =
        event.activityType == SexualActivityType.nonVaginal;

    if (nonVaginalOnly && !hasSemenInside && !event.contraceptiveFailureReported) {
      return EventAssessmentDetail(
        eventId: event.id,
        occurredDate: eventDate,
        activityType: event.activityType,
        contraceptiveMethod: event.contraceptiveMethod,
        classification: ExposureClassification.noConcerningExposure,
        reliability: ContraceptiveReliability.notApplicable,
        failureReported: false,
        countsAsExposure: false,
        requiresProfessionalIudEvaluation: false,
        hoursSinceEvent: hoursSince,
        within120Hours: within120Hours,
        withinEstimatedFertileWindow: inFertileWindow,
        ruleExplanation:
            'Non-vaginal sexual activity without ejaculation inside the vagina is not classified as a pregnancy exposure.',
      );
    }

    // Evaluate contraception + failure rules for vaginal or unspecified encounters.
    final method = event.contraceptionUsed
        ? event.contraceptiveMethod
        : ContraceptionMethod.noContraception;
    final details = event.details;

    // 1. Barrier methods
    if (method.category == ContraceptionCategory.barrier) {
      final broke = details.condomBroke ?? false;
      final slipped = details.condomSlipped ?? false;
      final incorrect = details.condomRemovedOrIncorrect ?? false;
      final leakage = details.semenLeakage ?? false;
      final notFullDuration = details.condomUsedStartToEnd == false;
      final explicitlyNotCorrect = event.usedCorrectly == false;

      final failure = event.contraceptiveFailureReported ||
          broke ||
          slipped ||
          incorrect ||
          leakage ||
          notFullDuration ||
          explicitlyNotCorrect;

      if (failure) {
        final reasons = <String>[
          if (broke) 'condom breakage',
          if (slipped) 'condom slippage',
          if (leakage) 'semen leakage',
          if (notFullDuration) 'not used from start to finish',
          if (incorrect || explicitlyNotCorrect) 'incorrect barrier use',
          if (reasonsEmpty(broke, slipped, leakage, notFullDuration, incorrect,
              explicitlyNotCorrect))
            'reported contraceptive failure',
        ].join(', ');
        return EventAssessmentDetail(
          eventId: event.id,
          occurredDate: eventDate,
          activityType: event.activityType,
          contraceptiveMethod: method,
          classification: ExposureClassification.elevatedFailureExposure,
          reliability: ContraceptiveReliability.compromisedOrFailure,
          failureReported: true,
          countsAsExposure: true,
          requiresProfessionalIudEvaluation: false,
          hoursSinceEvent: hoursSince,
          within120Hours: within120Hours,
          withinEstimatedFertileWindow: inFertileWindow,
          ruleExplanation:
              '${method.label} was recorded with $reasons, treating this event as a possible pregnancy exposure.',
          methodGuidance:
              'Barrier failure allows potential semen exposure. Consider timely emergency contraception if within 120 hours and follow pregnancy testing timing guidance.',
        );
      }

      return EventAssessmentDetail(
        eventId: event.id,
        occurredDate: eventDate,
        activityType: event.activityType,
        contraceptiveMethod: method,
        classification: ExposureClassification.loweredExposure,
        reliability: ContraceptiveReliability.reliableAndConsistent,
        failureReported: false,
        countsAsExposure: false,
        requiresProfessionalIudEvaluation: false,
        hoursSinceEvent: hoursSince,
        within120Hours: within120Hours,
        withinEstimatedFertileWindow: inFertileWindow,
        ruleExplanation:
            '${method.label} was used consistently without breakage, slippage, or leakage. This lowers exposure concern, though no contraceptive is 100% effective.',
      );
    }

    // 2. Hormonal contraception — method-specific clinical guidance
    if (method.category == ContraceptionCategory.hormonal) {
      return _assessHormonalEvent(
        event: event,
        eventDate: eventDate,
        method: method,
        details: details,
        hoursSince: hoursSince,
        within120Hours: within120Hours,
        inFertileWindow: inFertileWindow,
      );
    }

    // 3. Long-Acting Reversible Contraception (Copper / Hormonal IUD)
    if (method.category == ContraceptionCategory.larc) {
      final suspectedDisplacement =
          details.suspectedExpulsionOrDisplacement ?? false;
      final providerIssue = details.clinicianReportedDeviceIssue ?? false;
      final notConfirmedInPlace = details.iudConfirmedInPlace == false;
      final failure = event.contraceptiveFailureReported ||
          suspectedDisplacement ||
          providerIssue ||
          notConfirmedInPlace ||
          event.usedCorrectly == false;

      if (failure) {
        return EventAssessmentDetail(
          eventId: event.id,
          occurredDate: eventDate,
          activityType: event.activityType,
          contraceptiveMethod: method,
          classification: ExposureClassification.elevatedFailureExposure,
          reliability: ContraceptiveReliability.compromisedOrFailure,
          failureReported: true,
          countsAsExposure: true,
          requiresProfessionalIudEvaluation: true,
          hoursSinceEvent: hoursSince,
          within120Hours: within120Hours,
          withinEstimatedFertileWindow: inFertileWindow,
          ruleExplanation:
              '${method.label} has suspected expulsion, displacement, or device concern. Prompt professional evaluation is recommended, and pregnancy exposure cannot be excluded.',
          methodGuidance:
              'If an IUD string change, expulsion, or displacement is suspected, avoid relying on it until a qualified clinician checks placement and discuss backup/testing options.',
        );
      }

      return EventAssessmentDetail(
        eventId: event.id,
        occurredDate: eventDate,
        activityType: event.activityType,
        contraceptiveMethod: method,
        classification: ExposureClassification.loweredExposure,
        reliability: ContraceptiveReliability.reliableAndConsistent,
        failureReported: false,
        countsAsExposure: false,
        requiresProfessionalIudEvaluation: false,
        hoursSinceEvent: hoursSince,
        within120Hours: within120Hours,
        withinEstimatedFertileWindow: inFertileWindow,
        ruleExplanation:
            '${method.label} is confirmed in place without reported issues. Exposure concern is low, though no contraceptive is 100% effective.',
      );
    }

    // 4. Withdrawal method — explicitly treated as imperfect contraceptive protection
    if (method == ContraceptionMethod.withdrawal) {
      final failure = event.contraceptiveFailureReported ||
          event.ejaculationStatus == EjaculationStatus.insideVagina ||
          event.ejaculationStatus == EjaculationStatus.unsure ||
          event.usedCorrectly == false;

      return EventAssessmentDetail(
        eventId: event.id,
        occurredDate: eventDate,
        activityType: event.activityType,
        contraceptiveMethod: method,
        classification: failure
            ? ExposureClassification.elevatedFailureExposure
            : ExposureClassification.possibleExposure,
        reliability: failure
            ? ContraceptiveReliability.compromisedOrFailure
            : ContraceptiveReliability.imperfectMethod,
        failureReported: failure,
        countsAsExposure: true,
        requiresProfessionalIudEvaluation: false,
        hoursSinceEvent: hoursSince,
        within120Hours: within120Hours,
        withinEstimatedFertileWindow: inFertileWindow,
        ruleExplanation: failure
            ? 'Withdrawal failed or semen exposure inside the vagina could not be excluded.'
            : 'Withdrawal is an imperfect contraceptive method and is not equivalent to reliable barrier or hormonal protection; pre-ejaculate or timing errors can still result in exposure.',
        methodGuidance:
            'Because withdrawal has lower typical-use reliability, exposure-based pregnancy testing is recommended if no period arrives on schedule.',
      );
    }

    // 5. Fertility awareness method
    if (method == ContraceptionMethod.fertilityAwareness) {
      final failure =
          event.contraceptiveFailureReported || event.usedCorrectly == false;
      final countsAsPossible = failure || inFertileWindow || fertileWindowStart == null;
      return EventAssessmentDetail(
        eventId: event.id,
        occurredDate: eventDate,
        activityType: event.activityType,
        contraceptiveMethod: method,
        classification: failure
            ? ExposureClassification.elevatedFailureExposure
            : (countsAsPossible
                ? ExposureClassification.possibleExposure
                : ExposureClassification.possibleExposure),
        reliability: failure
            ? ContraceptiveReliability.compromisedOrFailure
            : ContraceptiveReliability.imperfectMethod,
        failureReported: failure,
        countsAsExposure: true,
        requiresProfessionalIudEvaluation: false,
        hoursSinceEvent: hoursSince,
        within120Hours: within120Hours,
        withinEstimatedFertileWindow: inFertileWindow,
        ruleExplanation:
            'Fertility awareness relies on cycle timing and ovulatory tracking; calendar predictions cannot confirm ovulation or guarantee a safe day.',
      );
    }

    // 6. No contraception or unsure during vaginal / unspecified intercourse
    return EventAssessmentDetail(
      eventId: event.id,
      occurredDate: eventDate,
      activityType: event.activityType,
      contraceptiveMethod: method,
      classification: ExposureClassification.possibleExposure,
      reliability: ContraceptiveReliability.noneUsed,
      failureReported: event.contraceptiveFailureReported,
      countsAsExposure: true,
      requiresProfessionalIudEvaluation: false,
      hoursSinceEvent: hoursSince,
      within120Hours: within120Hours,
      withinEstimatedFertileWindow: inFertileWindow,
      ruleExplanation:
          '${event.activityType.label} occurred with ${method.label.toLowerCase()}, so pregnancy exposure is possible.',
    );
  }

  static bool reasonsEmpty(
    bool broke,
    bool slipped,
    bool leakage,
    bool notFullDuration,
    bool incorrect,
    bool explicitlyNotCorrect,
  ) {
    return !broke &&
        !slipped &&
        !leakage &&
        !notFullDuration &&
        !incorrect &&
        !explicitlyNotCorrect;
  }

  static EventAssessmentDetail _assessHormonalEvent({
    required IntercourseEventModel event,
    required DateTime eventDate,
    required ContraceptionMethod method,
    required ContraceptiveUsageDetails details,
    required int hoursSince,
    required bool within120Hours,
    required bool inFertileWindow,
  }) {
    final notActive = details.hormonalMethodActive == false;
    final notAsInstructed = details.hormonalUsedAsInstructed == false;
    final missedOrDelayed = details.missedOrDelayedDoses == true;
    final recentlyStarted = details.recentlyInitiated == true;
    final interrupted = details.interruptionInUse == true;
    final missedCount = details.missedPillsCount ?? (missedOrDelayed ? 1 : 0);

    bool compromised = event.contraceptiveFailureReported ||
        event.usedCorrectly == false ||
        notActive ||
        notAsInstructed ||
        recentlyStarted ||
        interrupted;

    String guidance;
    switch (method) {
      case ContraceptionMethod.combinedPill:
        // Combined pill: missing 2+ active pills significantly lowers suppression;
        // missing 1 pill carries lower risk if caught promptly, though backup/EC
        // guidance still depends on pill week.
        if (missedOrDelayed && missedCount >= 2) {
          compromised = true;
          guidance =
              'Combined pill guidance: Missing 2 or more active pills increases ovulation risk. Backup contraception (e.g., condoms for 7 days) and reviewing missed-pill pack instructions or emergency contraception are commonly recommended.';
        } else if (missedOrDelayed && missedCount == 1) {
          compromised = true;
          guidance =
              'Combined pill guidance: Missing 1 pill carries lower risk than multiple missed pills, depending on cycle week; review pack instructions and watch for delayed withdrawal bleeding.';
        } else {
          guidance =
              'Combined oral contraceptive pills suppress ovulation when taken consistently daily (not 100% effective).';
        }
        break;
      case ContraceptionMethod.progestinOnlyPill:
        // Progestin-only pill (traditional norethisterone/levonorgestrel POP):
        // strict 3-hour window — even 1 missed or delayed pill compromises protection!
        if (missedOrDelayed) {
          compromised = true;
          guidance =
              'Progestin-only pill guidance: Traditional progestin-only pills require strict daily timing (missing a pill by more than 3 hours compromises protection quickly; desogestrel/drospirenone pills vary). Backup protection for 48 hours or emergency contraception may apply.';
        } else {
          guidance =
              'Progestin-only pill protection depends heavily on consistent same-time daily dosing.';
        }
        break;
      case ContraceptionMethod.contraceptivePatch:
        if (missedOrDelayed) {
          compromised = true;
          guidance =
              'Patch guidance: Delayed patch change or detachment over 24–48 hours reduces hormone absorption; follow patch-specific replacement instructions and consider backup contraception.';
        } else {
          guidance =
              'Contraceptive patch provides steady hormone release when changed on schedule.';
        }
        break;
      case ContraceptionMethod.vaginalRing:
        if (missedOrDelayed) {
          compromised = true;
          guidance =
              'Vaginal ring guidance: Delayed reinsertion or being out of the vagina beyond 3 hours (or a delayed new ring cycle) can reduce contraceptive protection.';
        } else {
          guidance =
              'Vaginal ring maintains contraceptive levels when kept in place and replaced on time.';
        }
        break;
      case ContraceptionMethod.contraceptiveInjection:
        if (missedOrDelayed) {
          compromised = true;
          guidance =
              'Injection guidance: Receiving a contraceptive injection past its scheduled repeat window reduces protection and warrants backup contraception or emergency contraception consideration.';
        } else {
          guidance =
              'Contraceptive injection maintains ovulation suppression while within its active dosing window.';
        }
        break;
      case ContraceptionMethod.contraceptiveImplant:
        if (recentlyStarted || interrupted || notActive) {
          compromised = true;
          guidance =
              'Implant guidance: Within the first 7 days of non-menstrual-start insertion or beyond its expiration window, backup contraception is needed.';
        } else {
          guidance =
              'Active contraceptive implants provide continuous high-effectiveness suppression (>99%, though no method is 100% effective).';
        }
        break;
      default:
        if (missedOrDelayed) compromised = true;
        guidance =
            'Consistent hormonal method adherence lowers exposure concern while never guaranteeing 100% prevention.';
    }

    if (compromised) {
      return EventAssessmentDetail(
        eventId: event.id,
        occurredDate: eventDate,
        activityType: event.activityType,
        contraceptiveMethod: method,
        classification: ExposureClassification.elevatedFailureExposure,
        reliability: ContraceptiveReliability.compromisedOrFailure,
        failureReported: true,
        countsAsExposure: true,
        requiresProfessionalIudEvaluation: false,
        hoursSinceEvent: hoursSince,
        within120Hours: within120Hours,
        withinEstimatedFertileWindow: inFertileWindow,
        ruleExplanation:
            '${method.label} had missed/delayed doses, recent initiation without backup, interruption, or non-standard use, so pregnancy exposure cannot be excluded.',
        methodGuidance: guidance,
      );
    }

    return EventAssessmentDetail(
      eventId: event.id,
      occurredDate: eventDate,
      activityType: event.activityType,
      contraceptiveMethod: method,
      classification: ExposureClassification.loweredExposure,
      reliability: ContraceptiveReliability.reliableAndConsistent,
      failureReported: false,
      countsAsExposure: false,
      requiresProfessionalIudEvaluation: false,
      hoursSinceEvent: hoursSince,
      within120Hours: within120Hours,
      withinEstimatedFertileWindow: inFertileWindow,
      ruleExplanation:
          '${method.label} was active and used according to instructions, substantially lowering exposure concern (never 100% risk-free).',
      methodGuidance: guidance,
    );
  }
}
