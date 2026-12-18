import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'package:flora/core/constants/app_constants.dart';
import 'package:flora/core/errors/flora_exceptions.dart';
import 'package:flora/core/utils/date_utils.dart';
import 'package:flora/data/database/app_database.dart';
import 'package:flora/data/models/period_with_days.dart';
import 'package:flora/data/repositories/period_repository.dart';
import 'package:flora/data/repositories/pmos_repository.dart';
import 'package:flora/data/repositories/pregnancy_repository.dart';
import 'package:flora/data/repositories/prediction_repository.dart';
import 'package:flora/data/repositories/profile_repository.dart';
import 'package:flora/data/repositories/sync_repository.dart';
import 'package:flora/pmos/pmos_models.dart';
import 'package:flora/pregnancy/pregnancy_assessment_service.dart';
import 'package:flora/pregnancy/pregnancy_models.dart';
import 'package:flora/prediction/prediction_engine.dart';
import 'package:flora/prediction/prediction_models.dart';

List<PeriodWithDays> _makeRegularPeriods(DateTime lastStart) {
  final starts = [
    FloraDateUtils.addDays(lastStart, -84),
    FloraDateUtils.addDays(lastStart, -56),
    FloraDateUtils.addDays(lastStart, -28),
    lastStart,
  ];
  return [
    for (var i = 0; i < starts.length; i++)
      PeriodWithDays(
        period: MenstrualPeriod(
          id: 'p$i',
          startDate: FloraDateUtils.toIsoDate(starts[i]),
          endDate: FloraDateUtils.toIsoDate(FloraDateUtils.addDays(starts[i], 4)),
          entryMethod: 'dateRange',
          isOngoing: false,
          createdAt: DateTime.utc(2026, 1, 1),
          updatedAt: DateTime.utc(2026, 1, 1),
        ),
        days: const [],
      ),
  ];
}

IntercourseEventModel _makeEvent({
  String id = 'e1',
  required DateTime date,
  SexualActivityType activity = SexualActivityType.vaginal,
  EjaculationStatus ejaculation = EjaculationStatus.insideVagina,
  bool contraceptionUsed = false,
  ContraceptionMethod method = ContraceptionMethod.noContraception,
  ContraceptiveUsageDetails details = const ContraceptiveUsageDetails(),
  bool? usedCorrectly,
  bool failure = false,
}) {
  return IntercourseEventModel(
    id: id,
    occurredDate: date,
    activityType: activity,
    ejaculationStatus: ejaculation,
    contraceptionUsed: contraceptionUsed,
    contraceptiveMethod: method,
    details: details,
    usedCorrectly: usedCorrectly,
    contraceptiveFailureReported: failure,
    createdAt: DateTime.utc(2026, 10, 1),
    updatedAt: DateTime.utc(2026, 10, 1),
  );
}

void main() {
  group('PregnancyAssessmentService — 20 Clinical Validation Scenarios', () {
    final lmp = DateTime(2026, 10, 1);
    final regularPeriods = _makeRegularPeriods(lmp);
    final regularPrediction = PredictionEngine.predictNextPeriod(
      regularPeriods
          .map(
            (p) => MenstrualRecordInput(
              id: p.period.id,
              startDate: p.startDate,
              endDate: p.endDate,
            ),
          )
          .toList(),
    );

    test('1. Unprotected vaginal intercourse with regular cycle', () {
      final eventDate = DateTime(2026, 10, 16);
      final report = PregnancyAssessmentService.assess(
        intercourseEvents: [_makeEvent(date: eventDate)],
        emergencyContraceptionRecords: const [],
        pregnancyTests: const [],
        periods: regularPeriods,
        prediction: regularPrediction,
        referenceNow: DateTime(2026, 10, 18),
      );
      expect(report.overallExposure, ExposureClassification.possibleExposure);
      expect(report.relevantExposureCount, 1);
      expect(report.ecTimeSensitive, isTrue);
      expect(report.finalRecommendedTestingDate, DateTime(2026, 11, 6));
      expect(report.recommendedNextStepLabels,
          contains('Possible pregnancy exposure.'));
    });

    test('2 & 3. Predicted fertile window vs outside fertile window (never labelled completely safe)',
        () {
      // Ovulation ~ Oct 15; fertile window Oct 10..Oct 15
      final insideFertile = PregnancyAssessmentService.assess(
        intercourseEvents: [_makeEvent(date: DateTime(2026, 10, 14))],
        emergencyContraceptionRecords: const [],
        pregnancyTests: const [],
        periods: regularPeriods,
        prediction: regularPrediction,
        referenceNow: DateTime(2026, 10, 18),
      );
      expect(insideFertile.eventAssessments.first.withinEstimatedFertileWindow,
          isTrue);
      expect(insideFertile.overallExposure,
          ExposureClassification.possibleExposure);

      final outsideFertile = PregnancyAssessmentService.assess(
        intercourseEvents: [_makeEvent(date: DateTime(2026, 10, 22))],
        emergencyContraceptionRecords: const [],
        pregnancyTests: const [],
        periods: regularPeriods,
        prediction: regularPrediction,
        referenceNow: DateTime(2026, 10, 23),
      );
      expect(outsideFertile.eventAssessments.first.withinEstimatedFertileWindow,
          isFalse);
      // Outside fertile window still counts as possible exposure & never safe!
      expect(outsideFertile.overallExposure,
          ExposureClassification.possibleExposure);
      expect(
        outsideFertile.cycleSummary.notes.join(' ').toLowerCase(),
        contains('never completely free'),
      );
    });

    test('4. Correct condom use lowers concern without claiming 100% effective', () {
      final report = PregnancyAssessmentService.assess(
        intercourseEvents: [
          _makeEvent(
            date: DateTime(2026, 10, 15),
            contraceptionUsed: true,
            method: ContraceptionMethod.externalCondom,
            details: const ContraceptiveUsageDetails(condomUsedStartToEnd: true),
            usedCorrectly: true,
          ),
        ],
        emergencyContraceptionRecords: const [],
        pregnancyTests: const [],
        periods: regularPeriods,
        prediction: regularPrediction,
        referenceNow: DateTime(2026, 10, 18),
      );
      expect(report.overallExposure, ExposureClassification.loweredExposure);
      expect(report.relevantExposureCount, 0);
      expect(
        report.eventAssessments.first.ruleExplanation,
        contains('no contraceptive is 100% effective'),
      );
    });

    test('5 & 6. Condom breakage and slippage trigger failure & EC/testing assessment',
        () {
      final breakage = PregnancyAssessmentService.assess(
        intercourseEvents: [
          _makeEvent(
            date: DateTime(2026, 10, 17),
            contraceptionUsed: true,
            method: ContraceptionMethod.externalCondom,
            details: const ContraceptiveUsageDetails(condomBroke: true),
          ),
        ],
        emergencyContraceptionRecords: const [],
        pregnancyTests: const [],
        periods: regularPeriods,
        prediction: regularPrediction,
        referenceNow: DateTime(2026, 10, 18),
      );
      expect(breakage.contraceptiveFailureCount, 1);
      expect(breakage.overallExposure,
          ExposureClassification.elevatedFailureExposure);
      expect(breakage.ecTimeSensitive, isTrue);

      final slippage = PregnancyAssessmentService.assess(
        intercourseEvents: [
          _makeEvent(
            date: DateTime(2026, 10, 17),
            contraceptionUsed: true,
            method: ContraceptionMethod.internalCondom,
            details: const ContraceptiveUsageDetails(condomSlipped: true),
          ),
        ],
        emergencyContraceptionRecords: const [],
        pregnancyTests: const [],
        periods: regularPeriods,
        prediction: regularPrediction,
        referenceNow: DateTime(2026, 10, 18),
      );
      expect(slippage.contraceptiveFailureCount, 1);
      expect(slippage.overallReliability,
          ContraceptiveReliability.compromisedOrFailure);
    });

    test('7. Withdrawal treated as imperfect method', () {
      final report = PregnancyAssessmentService.assess(
        intercourseEvents: [
          _makeEvent(
            date: DateTime(2026, 10, 15),
            ejaculation: EjaculationStatus.outsideVagina,
            contraceptionUsed: true,
            method: ContraceptionMethod.withdrawal,
          ),
        ],
        emergencyContraceptionRecords: const [],
        pregnancyTests: const [],
        periods: regularPeriods,
        prediction: regularPrediction,
        referenceNow: DateTime(2026, 10, 18),
      );
      expect(report.overallReliability, ContraceptiveReliability.imperfectMethod);
      expect(report.relevantExposureCount, 1);
    });

    test('8 & 9. Missed combined pill vs missed progestin-only pill (method-specific rules)',
        () {
      final missedCombined = PregnancyAssessmentService.assess(
        intercourseEvents: [
          _makeEvent(
            date: DateTime(2026, 10, 16),
            contraceptionUsed: true,
            method: ContraceptionMethod.combinedPill,
            details: const ContraceptiveUsageDetails(
              hormonalMethodActive: true,
              missedOrDelayedDoses: true,
              missedPillsCount: 2,
            ),
          ),
        ],
        emergencyContraceptionRecords: const [],
        pregnancyTests: const [],
        periods: regularPeriods,
        prediction: regularPrediction,
        referenceNow: DateTime(2026, 10, 18),
      );
      expect(missedCombined.contraceptiveFailureCount, 1);
      expect(missedCombined.eventAssessments.first.methodGuidance,
          contains('Combined pill guidance: Missing 2 or more active pills'));

      final missedPop = PregnancyAssessmentService.assess(
        intercourseEvents: [
          _makeEvent(
            date: DateTime(2026, 10, 16),
            contraceptionUsed: true,
            method: ContraceptionMethod.progestinOnlyPill,
            details: const ContraceptiveUsageDetails(
              hormonalMethodActive: true,
              missedOrDelayedDoses: true,
              missedPillsCount: 1,
            ),
          ),
        ],
        emergencyContraceptionRecords: const [],
        pregnancyTests: const [],
        periods: regularPeriods,
        prediction: regularPrediction,
        referenceNow: DateTime(2026, 10, 18),
      );
      expect(missedPop.contraceptiveFailureCount, 1);
      expect(missedPop.eventAssessments.first.methodGuidance,
          contains('3 hours'));
    });

    test('10 & 11. Correct implant/IUD use vs suspected IUD expulsion', () {
      final correctIud = PregnancyAssessmentService.assess(
        intercourseEvents: [
          _makeEvent(
            date: DateTime(2026, 10, 16),
            contraceptionUsed: true,
            method: ContraceptionMethod.hormonalIud,
            details: const ContraceptiveUsageDetails(iudConfirmedInPlace: true),
          ),
        ],
        emergencyContraceptionRecords: const [],
        pregnancyTests: const [],
        periods: regularPeriods,
        prediction: regularPrediction,
        referenceNow: DateTime(2026, 10, 18),
      );
      expect(correctIud.overallExposure, ExposureClassification.loweredExposure);
      expect(correctIud.requiresProfessionalConsultation, isFalse);

      final expelledIud = PregnancyAssessmentService.assess(
        intercourseEvents: [
          _makeEvent(
            date: DateTime(2026, 10, 16),
            contraceptionUsed: true,
            method: ContraceptionMethod.copperIud,
            details: const ContraceptiveUsageDetails(
              iudConfirmedInPlace: false,
              suspectedExpulsionOrDisplacement: true,
            ),
          ),
        ],
        emergencyContraceptionRecords: const [],
        pregnancyTests: const [],
        periods: regularPeriods,
        prediction: regularPrediction,
        referenceNow: DateTime(2026, 10, 18),
      );
      expect(expelledIud.contraceptiveFailureCount, 1);
      expect(expelledIud.requiresProfessionalConsultation, isTrue);
      expect(
        expelledIud.recommendedNextStepLabels,
        contains('Professional medical consultation recommended.'),
      );
    });

    test('12 & 13. Emergency contraception within 72h vs 72–120h preserves independent guidance',
        () {
      final within72h = PregnancyAssessmentService.assess(
        intercourseEvents: [_makeEvent(date: DateTime(2026, 10, 17))],
        emergencyContraceptionRecords: [
          EmergencyContraceptionModel(
            id: 'ec1',
            method: EmergencyContraceptionMethod.levonorgestrel,
            takenDate: DateTime(2026, 10, 18),
            hoursElapsedSinceIntercourse: 24,
            createdAt: DateTime.utc(2026, 10, 18),
            updatedAt: DateTime.utc(2026, 10, 18),
          ),
        ],
        pregnancyTests: const [],
        periods: regularPeriods,
        prediction: regularPrediction,
        referenceNow: DateTime(2026, 10, 19),
      );
      expect(within72h.ecTimeSensitive, isTrue);
      expect(within72h.ecGuidanceNotes.join(' '), contains('24h after'));

      final within120h = PregnancyAssessmentService.assess(
        intercourseEvents: [_makeEvent(date: DateTime(2026, 10, 14))],
        emergencyContraceptionRecords: [
          EmergencyContraceptionModel(
            id: 'ec2',
            method: EmergencyContraceptionMethod.ulipristalAcetate,
            takenDate: DateTime(2026, 10, 18),
            hoursElapsedSinceIntercourse: 96,
            createdAt: DateTime.utc(2026, 10, 18),
            updatedAt: DateTime.utc(2026, 10, 18),
          ),
        ],
        pregnancyTests: const [],
        periods: regularPeriods,
        prediction: regularPrediction,
        referenceNow: DateTime(2026, 10, 18),
      );
      expect(within120h.ecTimeSensitive, isTrue);
      expect(within120h.ecGuidanceNotes.join(' '), contains('Ulipristal acetate'));
      expect(within120h.ecGuidanceNotes.join(' '), contains('96h after'));
    });

    test('14. Multiple intercourse events anchor final testing date to latest relevant exposure',
        () {
      final report = PregnancyAssessmentService.assess(
        intercourseEvents: [
          _makeEvent(id: 'e1', date: DateTime(2026, 10, 5)),
          _makeEvent(id: 'e2', date: DateTime(2026, 10, 18)),
        ],
        emergencyContraceptionRecords: const [],
        pregnancyTests: const [],
        periods: regularPeriods,
        prediction: regularPrediction,
        referenceNow: DateTime(2026, 10, 25),
      );
      expect(report.relevantExposureCount, 2);
      expect(report.latestRelevantExposureDate, DateTime(2026, 10, 18));
      expect(report.finalRecommendedTestingDate, DateTime(2026, 11, 8));
    });

    test('15 & 16. Irregular cycles & incomplete menstrual history rely on 21-day rule cleanly',
        () {
      final emptyPrediction = PredictionEngine.predictNextPeriod(const []);
      final incompleteReport = PregnancyAssessmentService.assess(
        intercourseEvents: [_makeEvent(date: DateTime(2026, 10, 10))],
        emergencyContraceptionRecords: const [],
        pregnancyTests: const [],
        periods: const [],
        prediction: emptyPrediction,
        referenceNow: DateTime(2026, 10, 15),
      );
      expect(
        incompleteReport.cycleSummary.timingConfidence,
        CycleTimingConfidence.insufficient,
      );
      expect(incompleteReport.finalRecommendedTestingDate,
          DateTime(2026, 10, 31));
      expect(incompleteReport.testingStatus, PregnancyTestingStatus.tooEarly);

      // Irregular cycle (>= 7d SD)
      final irregularStarts = [
        DateTime(2026, 6, 1),
        DateTime(2026, 6, 22),
        DateTime(2026, 8, 5),
        DateTime(2026, 9, 1),
      ];
      final irregularPeriods = [
        for (var i = 0; i < irregularStarts.length; i++)
          PeriodWithDays(
            period: MenstrualPeriod(
              id: 'irr$i',
              startDate: FloraDateUtils.toIsoDate(irregularStarts[i]),
              endDate: FloraDateUtils.toIsoDate(
                FloraDateUtils.addDays(irregularStarts[i], 4),
              ),
              entryMethod: 'dateRange',
              isOngoing: false,
              createdAt: DateTime.utc(2026, 1, 1),
              updatedAt: DateTime.utc(2026, 1, 1),
            ),
            days: const [],
          ),
      ];
      final irregularPred = PredictionEngine.predictNextPeriod(
        irregularPeriods
            .map(
              (p) => MenstrualRecordInput(
                id: p.period.id,
                startDate: p.startDate,
                endDate: p.endDate,
              ),
            )
            .toList(),
      );
      final irregularReport = PregnancyAssessmentService.assess(
        intercourseEvents: [_makeEvent(date: DateTime(2026, 9, 10))],
        emergencyContraceptionRecords: const [],
        pregnancyTests: const [],
        periods: irregularPeriods,
        prediction: irregularPred,
        referenceNow: DateTime(2026, 10, 2),
      );
      expect(
        irregularReport.cycleSummary.timingConfidence,
        CycleTimingConfidence.lowIrregular,
      );
      expect(
        irregularReport.testingStatus,
        PregnancyTestingStatus.testingRecommendedNow,
      );
    });

    test('17 & 18. Early negative test vs timely negative (>=21 days)', () {
      final exposure = DateTime(2026, 10, 1);
      final earlyNeg = PregnancyAssessmentService.assess(
        intercourseEvents: [_makeEvent(date: exposure)],
        emergencyContraceptionRecords: const [],
        pregnancyTests: [
          PregnancyTestModel(
            id: 't1',
            testDate: DateTime(2026, 10, 12),
            testType: PregnancyTestType.homeUrine,
            result: PregnancyTestResult.negative,
            performedAccordingToInstructions: true,
            createdAt: DateTime.utc(2026, 10, 12),
            updatedAt: DateTime.utc(2026, 10, 12),
          ),
        ],
        periods: const [],
        prediction: PredictionEngine.predictNextPeriod(const []),
        referenceNow: DateTime(2026, 10, 13),
      );
      expect(
        earlyNeg.testingStatus,
        PregnancyTestingStatus.tooEarlyNegativeCaution,
      );
      expect(
        earlyNeg.evaluatedTests.first.performedOnOrAfterRecommendedDate,
        isFalse,
      );

      final timelyNeg = PregnancyAssessmentService.assess(
        intercourseEvents: [_makeEvent(date: exposure)],
        emergencyContraceptionRecords: const [],
        pregnancyTests: [
          PregnancyTestModel(
            id: 't2',
            testDate: DateTime(2026, 10, 23),
            testType: PregnancyTestType.homeUrine,
            result: PregnancyTestResult.negative,
            performedAccordingToInstructions: true,
            createdAt: DateTime.utc(2026, 10, 23),
            updatedAt: DateTime.utc(2026, 10, 23),
          ),
        ],
        periods: const [],
        prediction: PredictionEngine.predictNextPeriod(const []),
        referenceNow: DateTime(2026, 10, 24),
      );
      expect(timelyNeg.testingStatus, PregnancyTestingStatus.negativeOnTime);
      expect(
        timelyNeg.evaluatedTests.first.performedOnOrAfterRecommendedDate,
        isTrue,
      );
    });

    test('19 & 20. Positive test & Invalid test rules', () {
      final exposure = DateTime(2026, 10, 1);
      final positiveReport = PregnancyAssessmentService.assess(
        intercourseEvents: [_makeEvent(date: exposure)],
        emergencyContraceptionRecords: const [],
        pregnancyTests: [
          PregnancyTestModel(
            id: 'tpos',
            testDate: DateTime(2026, 10, 22),
            testType: PregnancyTestType.homeUrine,
            result: PregnancyTestResult.positive,
            performedAccordingToInstructions: true,
            createdAt: DateTime.utc(2026, 10, 22),
            updatedAt: DateTime.utc(2026, 10, 22),
          ),
        ],
        periods: regularPeriods,
        prediction: regularPrediction,
        referenceNow: DateTime(2026, 10, 22),
      );
      expect(
        positiveReport.testingStatus,
        PregnancyTestingStatus.positiveRecorded,
      );
      expect(positiveReport.requiresProfessionalConsultation, isTrue);

      final invalidReport = PregnancyAssessmentService.assess(
        intercourseEvents: [_makeEvent(date: exposure)],
        emergencyContraceptionRecords: const [],
        pregnancyTests: [
          PregnancyTestModel(
            id: 'tinv',
            testDate: DateTime(2026, 10, 22),
            testType: PregnancyTestType.homeUrine,
            result: PregnancyTestResult.invalid,
            performedAccordingToInstructions: false,
            createdAt: DateTime.utc(2026, 10, 22),
            updatedAt: DateTime.utc(2026, 10, 22),
          ),
        ],
        periods: regularPeriods,
        prediction: regularPrediction,
        referenceNow: DateTime(2026, 10, 22),
      );
      expect(
        invalidReport.testingStatus,
        PregnancyTestingStatus.repeatRecommended,
      );
    });

    test('Non-vaginal sexual activity without semen inside is not classified as pregnancy exposure',
        () {
      final report = PregnancyAssessmentService.assess(
        intercourseEvents: [
          _makeEvent(
            date: DateTime(2026, 10, 15),
            activity: SexualActivityType.nonVaginal,
            ejaculation: EjaculationStatus.outsideVagina,
          ),
        ],
        emergencyContraceptionRecords: const [],
        pregnancyTests: const [],
        periods: regularPeriods,
        prediction: regularPrediction,
        referenceNow: DateTime(2026, 10, 16),
      );
      expect(report.overallExposure, ExposureClassification.noConcerningExposure);
      expect(report.relevantExposureCount, 0);
      expect(report.ecTimeSensitive, isFalse);
    });
  });

  group('Pregnancy Storage, Strict Research Consent Isolation, Sync & v3->v4 Migration', () {
    test('PMOS research consent NEVER authorizes pregnancy data; pregnancy consent defaults OFF & preserves records on withdrawal',
        () async {
      final db = AppDatabase.inMemory();
      final pmosRepo = PmosRepository(db);
      final pregRepo = PregnancyRepository(db);

      try {
        await pregRepo.saveIntercourseEvent(
          occurredDate: DateTime(2026, 10, 15),
          activityType: SexualActivityType.vaginal,
          ejaculationStatus: EjaculationStatus.insideVagina,
          contraceptionUsed: false,
        );
        await pregRepo.savePregnancyTest(
          testDate: DateTime(2026, 10, 30),
          testType: PregnancyTestType.homeUrine,
          result: PregnancyTestResult.negative,
        );

        // Enable PMOS research consent with full historical scope
        await pmosRepo.grantResearchConsent(
          scope: ResearchConsentScope.includeHistorical,
        );
        expect((await pmosRepo.getResearchConsent()).isConsented, isTrue);

        // Pregnancy consent MUST remain OFF and block research access
        expect((await pregRepo.getPregnancyConsent()).isConsented, isFalse);
        await expectLater(
          pregRepo.buildDeIdentifiedPregnancyResearchDataset,
          throwsA(isA<PregnancyResearchConsentRequiredException>()),
        );

        // PMOS dataset NEVER contains intercourse or pregnancy test tables
        final pmosDataset = await pmosRepo.buildDeIdentifiedResearchDataset();
        expect(pmosDataset.containsKey('intercourseEvents'), isFalse);
        expect(pmosDataset.containsKey('pregnancyTestRecords'), isFalse);

        // Explicitly opt in to Pregnancy Research Consent
        await pregRepo.grantPregnancyResearchConsent(
          scope: ResearchConsentScope.includeHistorical,
        );
        final pregDataset =
            await pregRepo.buildDeIdentifiedPregnancyResearchDataset();
        expect((pregDataset['intercourseEvents'] as List).length, 1);
        expect((pregDataset['pregnancyTestRecords'] as List).length, 1);

        // Withdraw pregnancy consent -> blocks future extraction while keeping all records
        await pregRepo.withdrawPregnancyResearchConsent(
          timestampOverride: DateTime.now().toUtc().add(const Duration(seconds: 2)),
        );
        expect((await pregRepo.getPregnancyConsent()).isConsented, isFalse);
        await expectLater(
          pregRepo.buildDeIdentifiedPregnancyResearchDataset,
          throwsA(isA<PregnancyResearchConsentRequiredException>()),
        );
        expect((await pregRepo.getActiveIntercourseEvents()).length, 1);
      } finally {
        await db.close();
      }
    });

    test('Two-device sync propagates intercourse, EC, tests & pregnancy consent and v3->v4 migration preserves v3 data',
        () async {
      final dbA = AppDatabase.inMemory();
      final dbB = AppDatabase.inMemory();
      final syncA =
          SyncRepository(dbA, ProfileRepository(dbA), PredictionRepository(dbA));
      final syncB =
          SyncRepository(dbB, ProfileRepository(dbB), PredictionRepository(dbB));
      final pregA = PregnancyRepository(dbA);
      final pregB = PregnancyRepository(dbB);

      try {
        await pregA.saveIntercourseEvent(
          occurredDate: DateTime(2026, 11, 2),
          activityType: SexualActivityType.vaginal,
          ejaculationStatus: EjaculationStatus.insideVagina,
          contraceptionUsed: true,
          contraceptiveMethod: ContraceptionMethod.externalCondom,
          contraceptiveFailureReported: true,
        );
        await pregA.saveEmergencyContraception(
          method: EmergencyContraceptionMethod.levonorgestrel,
          takenDate: DateTime(2026, 11, 3),
          hoursElapsedSinceIntercourse: 14,
        );
        await pregA.grantPregnancyResearchConsent(
          scope: ResearchConsentScope.futureOnly,
        );

        final payload = await syncA.buildBackupPayload();
        expect(payload.schemaVersion, AppConstants.backupSchemaVersion);
        await syncB.mergeBackupPayload(payload);

        expect((await pregB.getActiveIntercourseEvents()).length, 1);
        expect((await pregB.watchEmergencyContraception().first).length, 1);
        expect((await pregB.getPregnancyConsent()).isConsented, isTrue);
      } finally {
        await dbA.close();
        await dbB.close();
      }

      // v3 -> v4 SQLite migration test
      final tempDir = Directory.systemTemp.createTempSync('flora_mig_v4_');
      final dbFile = File('${tempDir.path}/flora_v3.sqlite');
      final rawDb = sqlite.sqlite3.open(dbFile.path);
      rawDb.execute('''
        CREATE TABLE user_profiles (
          id TEXT NOT NULL PRIMARY KEY, display_name TEXT, email TEXT,
          created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL,
          preferred_cycle_length INTEGER, preferred_bleeding_duration INTEGER,
          onboarding_completed INTEGER NOT NULL DEFAULT 0, theme_preference TEXT NOT NULL DEFAULT 'light'
        );
        CREATE TABLE menstrual_periods (
          id TEXT NOT NULL PRIMARY KEY, start_date TEXT NOT NULL, end_date TEXT,
          flow_intensity TEXT, notes TEXT, entry_method TEXT NOT NULL,
          is_ongoing INTEGER NOT NULL DEFAULT 0, created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL, deleted_at INTEGER
        );
        CREATE TABLE daily_bleeding_records (
          id TEXT NOT NULL PRIMARY KEY, period_id TEXT, date TEXT NOT NULL,
          flow_intensity TEXT, bleeding_status TEXT NOT NULL, blood_color TEXT,
          notes TEXT, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER
        );
        CREATE TABLE daily_symptoms (
          id TEXT NOT NULL PRIMARY KEY, date TEXT NOT NULL, symptom_type TEXT NOT NULL,
          severity INTEGER NOT NULL DEFAULT 3, notes TEXT,
          created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER
        );
        CREATE TABLE mood_records (
          id TEXT NOT NULL PRIMARY KEY, date TEXT NOT NULL, mood TEXT NOT NULL,
          intensity INTEGER NOT NULL DEFAULT 3, notes TEXT,
          created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER
        );
        CREATE TABLE daily_notes (
          id TEXT NOT NULL PRIMARY KEY, date TEXT NOT NULL, content TEXT NOT NULL,
          created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER
        );
        CREATE TABLE prediction_histories (
          id TEXT NOT NULL PRIMARY KEY, generated_at INTEGER NOT NULL,
          predicted_next_period_date TEXT, predicted_cycle_length INTEGER,
          predicted_bleeding_duration INTEGER, earliest_estimated_date TEXT,
          latest_estimated_date TEXT, variability TEXT NOT NULL,
          confidence_level TEXT NOT NULL, algorithm_version TEXT NOT NULL,
          valid_cycle_count INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE sync_metadata (
          id TEXT NOT NULL PRIMARY KEY, device_id TEXT NOT NULL,
          last_successful_sync INTEGER, remote_file_id TEXT, remote_revision TEXT,
          local_revision INTEGER NOT NULL DEFAULT 0, sync_status TEXT NOT NULL, updated_at INTEGER NOT NULL
        );
        CREATE TABLE pmos_screenings (
          id TEXT NOT NULL PRIMARY KEY, status TEXT NOT NULL, answers_json TEXT NOT NULL,
          result_category TEXT, result_summary_json TEXT, started_at INTEGER NOT NULL,
          completed_at INTEGER, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER
        );
        CREATE TABLE clinical_records (
          id TEXT NOT NULL PRIMARY KEY, prior_pmos_diagnosis TEXT, diagnosis_terminology TEXT,
          diagnosis_date TEXT, doctor_assessment TEXT, ultrasound_findings TEXT,
          hormonal_test_results TEXT, metabolic_test_results TEXT, medication_history TEXT,
          other_medical_history TEXT, source_type TEXT NOT NULL DEFAULT 'userEntered',
          created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER
        );
        CREATE TABLE research_consent_records (
          id TEXT NOT NULL PRIMARY KEY, is_consented INTEGER NOT NULL DEFAULT 0,
          scope TEXT NOT NULL DEFAULT 'futureOnly', consent_version TEXT NOT NULL DEFAULT 'pmos-consent-v1.0',
          granted_at INTEGER, withdrawn_at INTEGER, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL
        );
        PRAGMA user_version = 3;
      ''');
      final nowEpoch = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
      rawDb.execute(
        "INSERT INTO menstrual_periods VALUES ('p3', '2026-11-01', '2026-11-05', 'medium', 'v3 preserved', 'dateRange', 0, $nowEpoch, $nowEpoch, NULL);",
      );
      rawDb.close();

      final upgraded = AppDatabase(NativeDatabase(dbFile));
      try {
        final periodRepo = PeriodRepository(
          upgraded,
          ProfileRepository(upgraded),
          PredictionRepository(upgraded),
        );
        final pregRepo = PregnancyRepository(upgraded);
        final periods = await periodRepo.getAllPeriodsWithDays();
        expect(periods.length, 1);
        expect(periods.first.startDate, DateTime(2026, 11, 1));
        expect((await pregRepo.getPregnancyConsent()).isConsented, isFalse);
      } finally {
        await upgraded.close();
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      }
    });
  });
}
