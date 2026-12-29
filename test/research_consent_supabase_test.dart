import 'package:flutter_test/flutter_test.dart';

import 'package:flora/core/constants/app_constants.dart';
import 'package:flora/core/security/secure_storage_service.dart';
import 'package:flora/core/utils/date_utils.dart';
import 'package:flora/data/database/app_database.dart';
import 'package:flora/data/repositories/period_repository.dart';
import 'package:flora/data/repositories/pmos_repository.dart';
import 'package:flora/data/repositories/prediction_repository.dart';
import 'package:flora/data/repositories/pregnancy_repository.dart';
import 'package:flora/data/repositories/profile_repository.dart';
import 'package:flora/data/repositories/tracking_repository.dart';
import 'package:flora/research/research_consent_store.dart';
import 'package:flora/research/research_contribution_service.dart';
import 'package:flora/research/research_gateway_client.dart';
import 'package:flora/research/research_models.dart';

/// Simulated Supabase Edge Function backend enforcing server-side JWT auth,
/// server-side consent verification, historical authorization, and deletion.
class FakeSupabaseResearchGateway implements ResearchGatewayClient {
  @override
  bool get isConfigured => true;

  final Map<ResearchCategory, CategoryConsentState> serverConsents = {};
  final Map<ResearchCategory, List<Map<String, dynamic>>> storedRecords = {
    ResearchCategory.period: [],
    ResearchCategory.pmos: [],
    ResearchCategory.pregnancy: [],
  };
  int networkCalls = 0;

  @override
  Future<bool> updateServerConsent({
    required String accessToken,
    required CategoryConsentState consent,
  }) async {
    networkCalls++;
    if (accessToken.isEmpty) return false;
    serverConsents[consent.category] = consent;
    return true;
  }

  @override
  Future<bool> withdrawServerConsent({
    required String accessToken,
    required ResearchCategory category,
    required String consentVersion,
  }) async {
    networkCalls++;
    if (accessToken.isEmpty) return false;
    serverConsents[category] = CategoryConsentState(
      category: category,
      isGranted: false,
      consentVersion: consentVersion,
      withdrawnAt: DateTime.now().toUtc(),
    );
    return true;
  }

  @override
  Future<ResearchSubmissionResult> submitCategoryPayload({
    required String accessToken,
    required ResearchCategory category,
    required String idempotencyKey,
    required bool isHistorical,
    required Map<String, dynamic> payload,
    String? recordDate,
  }) async {
    networkCalls++;
    if (accessToken.isEmpty) {
      return ResearchSubmissionResult(
        category: category,
        accepted: false,
        statusCode: 401,
        errorCode: 'AUTH_REQUIRED',
      );
    }
    final consent = serverConsents[category];
    if (consent == null || !consent.isGranted) {
      return ResearchSubmissionResult(
        category: category,
        accepted: false,
        statusCode: 403,
        errorCode: 'CONSENT_NOT_GRANTED',
      );
    }
    if (isHistorical && !consent.includeHistorical) {
      return ResearchSubmissionResult(
        category: category,
        accepted: false,
        statusCode: 403,
        errorCode: 'HISTORICAL_NOT_AUTHORIZED',
      );
    }
    storedRecords[category]!.add({
      'idempotency_key': idempotencyKey,
      'payload': payload,
    });
    return ResearchSubmissionResult(
      category: category,
      accepted: true,
      statusCode: 200,
      recordReference: idempotencyKey,
    );
  }

  @override
  Future<ResearchDeletionResult> requestCategoryDeletion({
    required String accessToken,
    required ResearchCategory category,
  }) async {
    networkCalls++;
    if (accessToken.isEmpty) {
      return ResearchDeletionResult(
        category: category,
        deleted: false,
        errorCode: 'AUTH_REQUIRED',
      );
    }
    storedRecords[category]!.clear();
    serverConsents[category] = CategoryConsentState(
      category: category,
      isGranted: false,
    );
    return ResearchDeletionResult(category: category, deleted: true);
  }
}

void main() {
  late AppDatabase db;
  late InMemorySecureStorageService storage;
  late ResearchConsentStore consentStore;
  late FakeSupabaseResearchGateway gateway;
  late PeriodRepository periodRepo;
  late TrackingRepository trackingRepo;
  late PmosRepository pmosRepo;
  late PregnancyRepository pregnancyRepo;
  late ResearchContributionService service;

  setUp(() async {
    db = AppDatabase.inMemory();
    storage = InMemorySecureStorageService();
    consentStore = ResearchConsentStore(storage);
    gateway = FakeSupabaseResearchGateway();
    final profileRepo = ProfileRepository(db);
    final predRepo = PredictionRepository(db);
    periodRepo = PeriodRepository(db, profileRepo, predRepo);
    trackingRepo = TrackingRepository(db, profileRepo);
    pmosRepo = PmosRepository(db);
    pregnancyRepo = PregnancyRepository(db);

    service = ResearchContributionService(
      consentStore: consentStore,
      gateway: gateway,
      periodRepo: periodRepo,
      trackingRepo: trackingRepo,
      pmosRepo: pmosRepo,
      pregnancyRepo: pregnancyRepo,
    );

    final today = FloraDateUtils.today();
    await periodRepo.logIndividualDay(date: today);
    await trackingRepo.addSymptom(
      date: today,
      symptomType: SymptomType.cramps,
    );
  });

  tearDown(() async {
    consentStore.dispose();
    await db.close();
  });

  test('A. No-consent scenario: all 3 categories default OFF and transmit zero records',
      () async {
    final consents = await consentStore.getAllConsents();
    for (final c in ResearchCategory.values) {
      expect(consents[c]!.isGranted, isFalse);
    }

    final syncResults =
        await service.syncEligibleCategories(accessToken: 'jwt-valid');
    expect(syncResults, isEmpty);
    expect(gateway.networkCalls, 0);

    for (final c in ResearchCategory.values) {
      final res = await service.submitCategory(
        category: c,
        accessToken: 'jwt-valid',
      );
      expect(res.accepted, isFalse);
      expect(res.errorCode, 'CONSENT_NOT_GRANTED');
    }
    expect(gateway.networkCalls, 0);
  });

  test('B & C. Individual consent combinations and strict cross-category isolation',
      () async {
    // Enable PMOS only -> Period & Pregnancy must be rejected
    await service.grantCategoryConsent(
      category: ResearchCategory.pmos,
      accessToken: 'jwt-valid',
    );
    final pmosOk = await service.submitCategory(
      category: ResearchCategory.pmos,
      accessToken: 'jwt-valid',
    );
    final periodBlocked = await service.submitCategory(
      category: ResearchCategory.period,
      accessToken: 'jwt-valid',
    );
    final pregBlocked = await service.submitCategory(
      category: ResearchCategory.pregnancy,
      accessToken: 'jwt-valid',
    );

    expect(pmosOk.accepted, isTrue);
    expect(periodBlocked.accepted, isFalse);
    expect(pregBlocked.accepted, isFalse);
    expect(gateway.storedRecords[ResearchCategory.pmos]!.length, 1);
    expect(gateway.storedRecords[ResearchCategory.period], isEmpty);
    expect(gateway.storedRecords[ResearchCategory.pregnancy], isEmpty);

    // Enable Period (future-only) -> historical submission must be rejected
    await service.grantCategoryConsent(
      category: ResearchCategory.period,
      accessToken: 'jwt-valid',
      includeHistorical: false,
    );
    final histBlocked = await service.submitCategory(
      category: ResearchCategory.period,
      accessToken: 'jwt-valid',
      isHistorical: true,
    );
    expect(histBlocked.accepted, isFalse);
    expect(histBlocked.errorCode, 'HISTORICAL_NOT_AUTHORIZED');
  });

  test('D, E & F. Withdrawal blocks future sync, deletion clears server records, local SQLite stays intact',
      () async {
    await service.grantCategoryConsent(
      category: ResearchCategory.period,
      accessToken: 'jwt-valid',
      includeHistorical: true,
    );
    final first = await service.submitCategory(
      category: ResearchCategory.period,
      accessToken: 'jwt-valid',
      isHistorical: true,
    );
    expect(first.accepted, isTrue);
    expect(gateway.storedRecords[ResearchCategory.period]!.length, 1);

    // Unauthenticated submission rejected
    final unauth = await service.submitCategory(
      category: ResearchCategory.period,
      accessToken: null,
    );
    expect(unauth.accepted, isFalse);
    expect(unauth.statusCode, 401);

    // Withdraw consent -> blocks immediate & background sync
    await service.withdrawCategoryConsent(
      category: ResearchCategory.period,
      accessToken: 'jwt-valid',
    );
    final afterWithdraw = await service.submitCategory(
      category: ResearchCategory.period,
      accessToken: 'jwt-valid',
    );
    expect(afterWithdraw.accepted, isFalse);
    expect(
      await service.syncEligibleCategories(accessToken: 'jwt-valid'),
      isEmpty,
    );

    // Request deletion -> clears Supabase records while preserving local SQLite
    final del = await service.requestCategoryDeletion(
      category: ResearchCategory.period,
      accessToken: 'jwt-valid',
    );
    expect(del.deleted, isTrue);
    expect(gateway.storedRecords[ResearchCategory.period], isEmpty);
    expect((await periodRepo.getAllActiveDailyRecords()).length, 1);
  });
}
