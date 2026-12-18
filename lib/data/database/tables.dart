import 'package:drift/drift.dart';

class UserProfiles extends Table {
  TextColumn get id => text()();
  TextColumn get displayName => text().nullable()();
  TextColumn get email => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  IntColumn get preferredCycleLength => integer().nullable()();
  IntColumn get preferredBleedingDuration => integer().nullable()();
  BoolColumn get onboardingCompleted =>
      boolean().withDefault(const Constant(false))();
  TextColumn get themePreference =>
      text().withDefault(const Constant('light'))();

  @override
  Set<Column> get primaryKey => {id};
}

class MenstrualPeriods extends Table {
  TextColumn get id => text()();
  TextColumn get startDate => text()(); // YYYY-MM-DD
  TextColumn get endDate => text().nullable()(); // YYYY-MM-DD
  TextColumn get flowIntensity => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get entryMethod => text()(); // individual | dateRange
  BoolColumn get isOngoing => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class DailyBleedingRecords extends Table {
  TextColumn get id => text()();
  TextColumn get periodId => text().nullable()();
  TextColumn get date => text()(); // YYYY-MM-DD
  TextColumn get flowIntensity => text().nullable()();
  TextColumn get bleedingStatus => text()(); // actualBleeding | spotting
  TextColumn get bloodColor => text().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class DailySymptoms extends Table {
  TextColumn get id => text()();
  TextColumn get date => text()(); // YYYY-MM-DD
  TextColumn get symptomType => text()();
  IntColumn get severity => integer().withDefault(const Constant(3))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class MoodRecords extends Table {
  TextColumn get id => text()();
  TextColumn get date => text()(); // YYYY-MM-DD
  TextColumn get mood => text()();
  IntColumn get intensity => integer().withDefault(const Constant(3))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class DailyNotes extends Table {
  TextColumn get id => text()();
  TextColumn get date => text()(); // YYYY-MM-DD
  TextColumn get content => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class PredictionHistories extends Table {
  TextColumn get id => text()();
  DateTimeColumn get generatedAt => dateTime()();
  TextColumn get predictedNextPeriodDate => text().nullable()(); // YYYY-MM-DD
  IntColumn get predictedCycleLength => integer().nullable()();
  IntColumn get predictedBleedingDuration => integer().nullable()();
  TextColumn get earliestEstimatedDate => text().nullable()(); // YYYY-MM-DD
  TextColumn get latestEstimatedDate => text().nullable()(); // YYYY-MM-DD
  TextColumn get variability => text()();
  TextColumn get confidenceLevel => text()();
  TextColumn get algorithmVersion => text()();
  IntColumn get validCycleCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

class SyncMetadataTable extends Table {
  @override
  String get tableName => 'sync_metadata';

  TextColumn get id => text()();
  TextColumn get deviceId => text()();
  DateTimeColumn get lastSuccessfulSync => dateTime().nullable()();
  TextColumn get remoteFileId => text().nullable()();
  TextColumn get remoteRevision => text().nullable()();
  IntColumn get localRevision => integer().withDefault(const Constant(0))();
  TextColumn get syncStatus => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class PmosScreenings extends Table {
  TextColumn get id => text()();
  TextColumn get status => text()(); // in_progress | completed
  TextColumn get answersJson => text()();
  TextColumn get resultCategory => text().nullable()();
  TextColumn get resultSummaryJson => text().nullable()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class ClinicalRecords extends Table {
  TextColumn get id => text()();
  TextColumn get priorPmosDiagnosis => text().nullable()(); // yes | no | unsure
  TextColumn get diagnosisTerminology => text().nullable()();
  TextColumn get diagnosisDate => text().nullable()(); // YYYY-MM-DD
  TextColumn get doctorAssessment => text().nullable()();
  TextColumn get ultrasoundFindings => text().nullable()();
  TextColumn get hormonalTestResults => text().nullable()();
  TextColumn get metabolicTestResults => text().nullable()();
  TextColumn get medicationHistory => text().nullable()();
  TextColumn get otherMedicalHistory => text().nullable()();
  TextColumn get sourceType =>
      text().withDefault(const Constant('userEntered'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class ResearchConsentRecords extends Table {
  TextColumn get id => text()();
  BoolColumn get isConsented =>
      boolean().withDefault(const Constant(false))();
  TextColumn get scope =>
      text().withDefault(const Constant('futureOnly'))();
  TextColumn get consentVersion =>
      text().withDefault(const Constant('pmos-consent-v1.0'))();
  DateTimeColumn get grantedAt => dateTime().nullable()();
  DateTimeColumn get withdrawnAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class PmosClinicalAssessments extends Table {
  TextColumn get id => text()();
  TextColumn get physicalAssessmentsJson =>
      text().withDefault(const Constant('{}'))();
  TextColumn get labTestsJson => text().withDefault(const Constant('[]'))();
  TextColumn get ultrasoundExamDate => text().nullable()();
  BoolColumn get ultrasoundMorphologyAssessed => boolean().nullable()();
  TextColumn get ultrasoundFindings => text().nullable()();
  TextColumn get ultrasoundMeasurements => text().nullable()();
  TextColumn get amhTestDate => text().nullable()();
  TextColumn get amhResultValue => text().nullable()();
  TextColumn get amhUnit => text().nullable()();
  TextColumn get amhReferenceInfo => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class IntercourseEvents extends Table {
  TextColumn get id => text()();
  TextColumn get occurredDate => text()(); // YYYY-MM-DD
  TextColumn get approximateTime => text().nullable()();
  TextColumn get activityType =>
      text()(); // vaginal | nonVaginal | preferNotToSpecify
  TextColumn get ejaculationStatus =>
      text()(); // insideVagina | outsideVagina | none | unsure
  BoolColumn get contraceptionUsed =>
      boolean().withDefault(const Constant(false))();
  TextColumn get contraceptiveCategory =>
      text().nullable()(); // barrier | hormonal | larc | other | none
  TextColumn get contraceptiveMethod =>
      text().withDefault(const Constant('none'))();
  TextColumn get contraceptiveDetailsJson =>
      text().withDefault(const Constant('{}'))();
  BoolColumn get usedCorrectly => boolean().nullable()();
  BoolColumn get contraceptiveFailureReported =>
      boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class EmergencyContraceptionRecords extends Table {
  TextColumn get id => text()();
  TextColumn get intercourseEventId => text().nullable()();
  TextColumn get method =>
      text()(); // levonorgestrel | ulipristal | copperIud | otherOrUnsure
  TextColumn get takenDate => text()(); // YYYY-MM-DD
  TextColumn get approximateTime => text().nullable()();
  IntColumn get hoursElapsedSinceIntercourse => integer().nullable()();
  BoolColumn get vomitedAfterTaking => boolean().nullable()();
  BoolColumn get additionalUnprotectedIntercourseAfter =>
      boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class PregnancyTestRecords extends Table {
  TextColumn get id => text()();
  TextColumn get testDate => text()(); // YYYY-MM-DD
  TextColumn get testType => text()(); // homeUrine | laboratory
  TextColumn get result => text()(); // positive | negative | invalid | unsure
  BoolColumn get performedAccordingToInstructions => boolean().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class PregnancyAssessmentSnapshots extends Table {
  TextColumn get id => text()();
  DateTimeColumn get assessedAt => dateTime()();
  TextColumn get latestRelevantExposureDate => text().nullable()(); // YYYY-MM-DD
  TextColumn get exposureClassification => text()();
  TextColumn get contraceptiveReliability => text()();
  TextColumn get cycleTimingConfidence => text()();
  BoolColumn get ecTimeSensitive =>
      boolean().withDefault(const Constant(false))();
  TextColumn get recommendedTestingDate => text().nullable()(); // YYYY-MM-DD
  TextColumn get earliestTestingDate => text().nullable()(); // YYYY-MM-DD
  TextColumn get testingStatus => text()();
  TextColumn get summaryJson => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class PregnancyConsentRecords extends Table {
  TextColumn get id => text()();
  BoolColumn get isConsented =>
      boolean().withDefault(const Constant(false))();
  TextColumn get scope =>
      text().withDefault(const Constant('futureOnly'))();
  TextColumn get consentVersion =>
      text().withDefault(const Constant('pregnancy-consent-v1.0'))();
  DateTimeColumn get grantedAt => dateTime().nullable()();
  DateTimeColumn get withdrawnAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class FertilityObservations extends Table {
  TextColumn get id => text()();
  TextColumn get date => text()(); // YYYY-MM-DD
  RealColumn get bbtValue => real().nullable()();
  TextColumn get bbtUnit =>
      text().withDefault(const Constant('celsius'))(); // celsius | fahrenheit
  TextColumn get bbtMeasurementTime => text().nullable()(); // HH:mm
  TextColumn get cervicalMucus =>
      text().nullable()(); // dry | sticky | creamy | watery | eggWhite | custom
  TextColumn get cervicalMucusCustom => text().nullable()();
  TextColumn get ovulationTestResult =>
      text().nullable()(); // positive | negative | notTested
  TextColumn get ovulationSymptomsJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
