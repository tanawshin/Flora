import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/security/encryption_service.dart';
import '../../core/security/secure_storage_service.dart';
import '../../data/database/app_database.dart';
import '../../data/models/period_with_days.dart';
import '../../data/repositories/fertility_repository.dart';
import '../../data/repositories/period_repository.dart';
import '../../data/repositories/pmos_repository.dart';
import '../../data/repositories/pregnancy_repository.dart';
import '../../data/repositories/prediction_repository.dart';
import '../../data/repositories/profile_repository.dart';
import '../../data/repositories/sync_repository.dart';
import '../../data/repositories/tracking_repository.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/demo_data_service.dart';
import '../../data/services/drive_sync_service.dart';
import '../../data/services/notification_service.dart';
import '../../fertility/fertility_estimator.dart';
import '../../fertility/fertility_models.dart';
import '../../insights/personalized_insights_engine.dart';
import '../../pmos/pmos_models.dart';
import '../../pregnancy/pregnancy_assessment_service.dart';
import '../../pregnancy/pregnancy_models.dart';
import '../../prediction/prediction_models.dart';
import '../../research/research_consent_store.dart';
import '../../research/research_contribution_service.dart';
import '../../research/research_gateway_client.dart';
import '../../research/research_models.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return PlatformSecureStorageService();
});

final encryptionServiceProvider = Provider<EncryptionService>((ref) {
  return EncryptionService(ref.watch(secureStorageProvider));
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(appDatabaseProvider));
});

final notificationServiceProvider = Provider<PeriodNotificationService>((ref) {
  return PeriodNotificationService();
});

final predictionRepositoryProvider = Provider<PredictionRepository>((ref) {
  final notifications = ref.watch(notificationServiceProvider);
  return PredictionRepository(
    ref.watch(appDatabaseProvider),
    onPredictionUpdated: notifications.syncPeriodReminders,
  );
});

final periodRepositoryProvider = Provider<PeriodRepository>((ref) {
  return PeriodRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(profileRepositoryProvider),
    ref.watch(predictionRepositoryProvider),
  );
});

final trackingRepositoryProvider = Provider<TrackingRepository>((ref) {
  return TrackingRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(profileRepositoryProvider),
  );
});

final syncRepositoryProvider = Provider<SyncRepository>((ref) {
  return SyncRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(profileRepositoryProvider),
    ref.watch(predictionRepositoryProvider),
  );
});

final pmosRepositoryProvider = Provider<PmosRepository>((ref) {
  return PmosRepository(ref.watch(appDatabaseProvider));
});

final pregnancyRepositoryProvider = Provider<PregnancyRepository>((ref) {
  return PregnancyRepository(ref.watch(appDatabaseProvider));
});

final fertilityRepositoryProvider = Provider<FertilityRepository>((ref) {
  return FertilityRepository(ref.watch(appDatabaseProvider));
});

final googleAuthServiceProvider = Provider<GoogleAuthService>((ref) {
  return GoogleAuthService(ref.watch(secureStorageProvider));
});

final driveSyncServiceProvider = Provider<DriveSyncService>((ref) {
  return DriveSyncService(
    authService: ref.watch(googleAuthServiceProvider),
    encryptionService: ref.watch(encryptionServiceProvider),
    syncRepository: ref.watch(syncRepositoryProvider),
  );
});

final demoDataServiceProvider = Provider<DemoDataService>((ref) {
  return DemoDataService(
    profileRepo: ref.watch(profileRepositoryProvider),
    periodRepo: ref.watch(periodRepositoryProvider),
    trackingRepo: ref.watch(trackingRepositoryProvider),
  );
});

// Live reactive streams
final userProfileStreamProvider = StreamProvider<UserProfile?>((ref) {
  return ref.watch(profileRepositoryProvider).watchProfile();
});

final periodsWithDaysProvider = StreamProvider<List<PeriodWithDays>>((ref) {
  return ref.watch(periodRepositoryProvider).watchPeriodsWithDays();
});

final allDailyBleedingProvider =
    StreamProvider<List<DailyBleedingRecord>>((ref) {
  return ref.watch(periodRepositoryProvider).watchAllActiveDailyRecords();
});

final allSymptomsProvider = StreamProvider<List<DailySymptom>>((ref) {
  return ref.watch(trackingRepositoryProvider).watchAllActiveSymptoms();
});

final allMoodsProvider = StreamProvider<List<MoodRecord>>((ref) {
  return ref.watch(trackingRepositoryProvider).watchAllActiveMoods();
});

final allNotesProvider = StreamProvider<List<DailyNote>>((ref) {
  return ref.watch(trackingRepositoryProvider).watchAllActiveNotes();
});

final predictionHistoryProvider =
    StreamProvider<List<PredictionHistory>>((ref) {
  return ref.watch(predictionRepositoryProvider).watchPredictionHistory();
});

final syncMetadataStreamProvider =
    StreamProvider<SyncMetadataTableData?>((ref) {
  return ref.watch(syncRepositoryProvider).watchSyncMetadata();
});

final currentPredictionProvider = Provider<PredictionResult>((ref) {
  final periodsAsync = ref.watch(periodsWithDaysProvider);
  final periods = periodsAsync.asData?.value ?? const <PeriodWithDays>[];
  return ref.watch(predictionRepositoryProvider).computeFromPeriods(periods);
});

final googleAccountProvider = FutureProvider<GoogleAccountInfo?>((ref) async {
  return ref.watch(googleAuthServiceProvider).restoreSessionIfAvailable();
});

final themePreferenceProvider = Provider<ThemePreference>((ref) {
  final profile = ref.watch(userProfileStreamProvider).asData?.value;
  return ThemePreference.fromKey(profile?.themePreference);
});

// Live PMOS Screening, Clinical Information & Research Consent streams
final pmosScreeningsStreamProvider = StreamProvider<List<PmosScreening>>((ref) {
  return ref.watch(pmosRepositoryProvider).watchAllScreenings();
});

final inProgressPmosScreeningProvider = StreamProvider<PmosScreening?>((ref) {
  return ref.watch(pmosRepositoryProvider).watchInProgressScreening();
});

final completedPmosScreeningsProvider =
    StreamProvider<List<PmosScreening>>((ref) {
  return ref.watch(pmosRepositoryProvider).watchCompletedScreenings();
});

final clinicalRecordsStreamProvider =
    StreamProvider<List<ClinicalRecord>>((ref) {
  return ref.watch(pmosRepositoryProvider).watchClinicalRecords();
});

final clinicalAssessmentStreamProvider =
    StreamProvider<PmosClinicalAssessmentModel>((ref) {
  return ref.watch(pmosRepositoryProvider).watchClinicalAssessment();
});

final pmosClinicalStatusProvider =
    Provider<PmosClinicalStatusSummary>((ref) {
  final completed =
      ref.watch(completedPmosScreeningsProvider).asData?.value ?? const [];
  final clinicalRecords =
      ref.watch(clinicalRecordsStreamProvider).asData?.value ?? const [];
  final assessment = ref.watch(clinicalAssessmentStreamProvider).asData?.value;

  final hasPriorDiagnosis = clinicalRecords.any(
    (c) =>
        c.priorPmosDiagnosis == 'yes' ||
        (c.diagnosisTerminology?.trim().isNotEmpty ?? false),
  );

  return PmosClinicalStatusSummary(
    symptomsReported: completed.isNotEmpty,
    testsRecorded: assessment?.hasAnyTestsRecorded ?? false,
    clinicalEvaluationRecorded: assessment?.physical.hasAnyAssessment ?? false,
    previousDiagnosisRecorded: hasPriorDiagnosis,
  );
});

final researchConsentStreamProvider =
    StreamProvider<ResearchConsentState>((ref) {
  return ref.watch(pmosRepositoryProvider).watchResearchConsent();
});

// Live Pregnancy Assessment streams & reactive report
final intercourseEventsStreamProvider =
    StreamProvider<List<IntercourseEventModel>>((ref) {
  return ref.watch(pregnancyRepositoryProvider).watchIntercourseEvents();
});

final emergencyContraceptionStreamProvider =
    StreamProvider<List<EmergencyContraceptionModel>>((ref) {
  return ref.watch(pregnancyRepositoryProvider).watchEmergencyContraception();
});

final pregnancyTestsStreamProvider =
    StreamProvider<List<PregnancyTestModel>>((ref) {
  return ref.watch(pregnancyRepositoryProvider).watchPregnancyTests();
});

final pregnancySnapshotsStreamProvider =
    StreamProvider<List<PregnancyAssessmentSnapshot>>((ref) {
  return ref.watch(pregnancyRepositoryProvider).watchAssessmentSnapshots();
});

final pregnancyConsentStreamProvider =
    StreamProvider<PregnancyConsentState>((ref) {
  return ref.watch(pregnancyRepositoryProvider).watchPregnancyConsent();
});

final currentPregnancyAssessmentProvider =
    Provider<PregnancyAssessmentReport>((ref) {
  final events =
      ref.watch(intercourseEventsStreamProvider).asData?.value ?? const [];
  final ec =
      ref.watch(emergencyContraceptionStreamProvider).asData?.value ?? const [];
  final tests =
      ref.watch(pregnancyTestsStreamProvider).asData?.value ?? const [];
  final periods =
      ref.watch(periodsWithDaysProvider).asData?.value ?? const <PeriodWithDays>[];
  final prediction = ref.watch(currentPredictionProvider);

  return PregnancyAssessmentService.assess(
    intercourseEvents: events,
    emergencyContraceptionRecords: ec,
    pregnancyTests: tests,
    periods: periods,
    prediction: prediction,
  );
});

// Live Ovulation & Fertility observations + cautious biological estimate
final fertilityObservationsProvider =
    StreamProvider<List<FertilityObservationModel>>((ref) {
  return ref.watch(fertilityRepositoryProvider).watchAllObservations();
});

final currentFertilityEstimateProvider = Provider<FertilityEstimate>((ref) {
  final periods =
      ref.watch(periodsWithDaysProvider).asData?.value ?? const <PeriodWithDays>[];
  final prediction = ref.watch(currentPredictionProvider);
  final observations =
      ref.watch(fertilityObservationsProvider).asData?.value ?? const [];
  final profile = ref.watch(userProfileStreamProvider).asData?.value;

  return FertilityEstimator.estimate(
    periods: periods,
    prediction: prediction,
    observations: observations,
    preferredCycleLength: profile?.preferredCycleLength,
  );
});

final personalizedInsightsProvider =
    Provider<PersonalizedInsightsReport>((ref) {
  final periods =
      ref.watch(periodsWithDaysProvider).asData?.value ?? const <PeriodWithDays>[];
  final symptoms = ref.watch(allSymptomsProvider).asData?.value ?? const [];
  final moods = ref.watch(allMoodsProvider).asData?.value ?? const [];

  return PersonalizedInsightsEngine.analyze(
    periods: periods,
    symptoms: symptoms,
    moods: moods,
  );
});

// Centralized Supabase research consent store & contribution service
final researchConsentStoreProvider = Provider<ResearchConsentStore>((ref) {
  final store = ResearchConsentStore(ref.watch(secureStorageProvider));
  ref.onDispose(store.dispose);
  return store;
});

final researchGatewayClientProvider = Provider<ResearchGatewayClient>((ref) {
  return SupabaseResearchGatewayClient(
    supabaseUrl: AppConstants.supabaseUrl,
    supabaseAnonKey: AppConstants.supabaseAnonKey,
  );
});

final researchContributionServiceProvider =
    Provider<ResearchContributionService>((ref) {
  return ResearchContributionService(
    consentStore: ref.watch(researchConsentStoreProvider),
    gateway: ref.watch(researchGatewayClientProvider),
    periodRepo: ref.watch(periodRepositoryProvider),
    trackingRepo: ref.watch(trackingRepositoryProvider),
    pmosRepo: ref.watch(pmosRepositoryProvider),
    pregnancyRepo: ref.watch(pregnancyRepositoryProvider),
  );
});

final allCategoryConsentsProvider =
    StreamProvider<Map<ResearchCategory, CategoryConsentState>>((ref) {
  return ref.watch(researchConsentStoreProvider).watchAllConsents();
});
