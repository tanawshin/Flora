import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/security/encryption_service.dart';
import '../../core/security/secure_storage_service.dart';
import '../../data/database/app_database.dart';
import '../../data/models/period_with_days.dart';
import '../../data/repositories/period_repository.dart';
import '../../data/repositories/pmos_repository.dart';
import '../../data/repositories/prediction_repository.dart';
import '../../data/repositories/profile_repository.dart';
import '../../data/repositories/sync_repository.dart';
import '../../data/repositories/tracking_repository.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/demo_data_service.dart';
import '../../data/services/drive_sync_service.dart';
import '../../data/services/notification_service.dart';
import '../../pmos/pmos_models.dart';
import '../../prediction/prediction_models.dart';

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

final researchConsentStreamProvider =
    StreamProvider<ResearchConsentState>((ref) {
  return ref.watch(pmosRepositoryProvider).watchResearchConsent();
});
