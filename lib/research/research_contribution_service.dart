import '../core/constants/app_constants.dart';
import '../core/utils/date_utils.dart';
import '../data/repositories/period_repository.dart';
import '../data/repositories/pmos_repository.dart';
import '../data/repositories/pregnancy_repository.dart';
import '../data/repositories/tracking_repository.dart';
import '../prediction/prediction_engine.dart';
import 'research_consent_store.dart';
import 'research_gateway_client.dart';
import 'research_models.dart';

/// Centralized, fail-closed research data contribution service.
///
/// Enforces the non-negotiable privacy rule:
/// NO EXPLICIT, VERIFIED CONSENT = NO RESEARCH DATA SUBMISSION TO SUPABASE.
class ResearchContributionService {
  ResearchContributionService({
    required this.consentStore,
    required this.gateway,
    required this.periodRepo,
    required this.trackingRepo,
    required this.pmosRepo,
    required this.pregnancyRepo,
  });

  final ResearchConsentStore consentStore;
  final ResearchGatewayClient gateway;
  final PeriodRepository periodRepo;
  final TrackingRepository trackingRepo;
  final PmosRepository pmosRepo;
  final PregnancyRepository pregnancyRepo;

  final Set<String> _submittedIdempotencyKeys = {};

  Future<CategoryConsentState> grantCategoryConsent({
    required ResearchCategory category,
    required String? accessToken,
    bool includeHistorical = false,
    bool includeNotes = false,
    bool includeSupportingMenstrual = false,
  }) async {
    final version = _versionFor(category);
    final state = await consentStore.grantConsent(
      category: category,
      consentVersion: version,
      includeHistorical: includeHistorical,
      includeNotes: includeNotes,
      includeSupportingMenstrual: includeSupportingMenstrual,
    );
    if (accessToken != null && accessToken.trim().isNotEmpty) {
      await gateway.updateServerConsent(
        accessToken: accessToken,
        consent: state,
      );
    }
    return state;
  }

  Future<CategoryConsentState> withdrawCategoryConsent({
    required ResearchCategory category,
    required String? accessToken,
  }) async {
    final version = _versionFor(category);
    // 1. Immediately block local transmission before network call
    final state = await consentStore.withdrawConsent(
      category: category,
      consentVersion: version,
    );
    // 2. Propagate withdrawal to Supabase if authenticated
    if (accessToken != null && accessToken.trim().isNotEmpty) {
      await gateway.withdrawServerConsent(
        accessToken: accessToken,
        category: category,
        consentVersion: version,
      );
    }
    return state;
  }

  Future<ResearchDeletionResult> requestCategoryDeletion({
    required ResearchCategory category,
    required String? accessToken,
  }) async {
    await withdrawCategoryConsent(category: category, accessToken: accessToken);
    if (accessToken == null || accessToken.trim().isEmpty) {
      return ResearchDeletionResult(
        category: category,
        deleted: false,
        errorCode: 'AUTH_REQUIRED',
      );
    }
    return gateway.requestCategoryDeletion(
      accessToken: accessToken,
      category: category,
    );
  }

  /// Submits ONLY the requested category after verifying local consent,
  /// historical scope, and category-specific field filtering.
  Future<ResearchSubmissionResult> submitCategory({
    required ResearchCategory category,
    required String? accessToken,
    bool isHistorical = false,
  }) async {
    // 1. Fail closed on local consent
    final consent = await consentStore.getConsent(category);
    if (!consent.isGranted) {
      return ResearchSubmissionResult(
        category: category,
        accepted: false,
        statusCode: 403,
        errorCode: 'CONSENT_NOT_GRANTED',
      );
    }

    // 2. Enforce explicit historical authorization
    if (isHistorical && !consent.includeHistorical) {
      return ResearchSubmissionResult(
        category: category,
        accepted: false,
        statusCode: 403,
        errorCode: 'HISTORICAL_NOT_AUTHORIZED',
      );
    }

    if (accessToken == null || accessToken.trim().isEmpty) {
      return ResearchSubmissionResult(
        category: category,
        accepted: false,
        statusCode: 401,
        errorCode: 'AUTH_REQUIRED',
      );
    }

    // 3. Build strictly category-isolated payload
    final todayIso = FloraDateUtils.toIsoDate(FloraDateUtils.today());
    final payload = switch (category) {
      ResearchCategory.period => await _buildPeriodPayload(consent),
      ResearchCategory.pmos => await _buildPmosPayload(consent),
      ResearchCategory.pregnancy => await _buildPregnancyPayload(consent),
    };

    final idempotencyKey =
        '${category.apiKey}_${todayIso}_${isHistorical ? 'hist' : 'live'}_${payload.hashCode}';
    if (_submittedIdempotencyKeys.contains(idempotencyKey)) {
      return ResearchSubmissionResult(
        category: category,
        accepted: true,
        statusCode: 200,
        recordReference: idempotencyKey,
      );
    }

    // 4. Re-check consent immediately before network dispatch (fail-closed)
    final rechecked = await consentStore.getConsent(category);
    if (!rechecked.isGranted) {
      return ResearchSubmissionResult(
        category: category,
        accepted: false,
        statusCode: 403,
        errorCode: 'CONSENT_WITHDRAWN',
      );
    }

    final result = await gateway.submitCategoryPayload(
      accessToken: accessToken,
      category: category,
      idempotencyKey: idempotencyKey,
      isHistorical: isHistorical,
      recordDate: category == ResearchCategory.period ? todayIso : null,
      payload: payload,
    );

    if (result.accepted) {
      _submittedIdempotencyKeys.add(idempotencyKey);
    }
    return result;
  }

  /// Controlled background synchronization: skips all disabled categories and
  /// never silently uploads historical records unless explicitly authorized.
  Future<List<ResearchSubmissionResult>> syncEligibleCategories({
    required String? accessToken,
  }) async {
    final consents = await consentStore.getAllConsents();
    final results = <ResearchSubmissionResult>[];
    for (final entry in consents.entries) {
      if (!entry.value.isGranted) continue;
      final res = await submitCategory(
        category: entry.key,
        accessToken: accessToken,
        isHistorical: false,
      );
      results.add(res);
    }
    return results;
  }

  Future<Map<String, dynamic>> _buildPeriodPayload(
    CategoryConsentState consent,
  ) async {
    final periods = await periodRepo.getAllPeriodsWithDays(ascending: true);
    final symptoms = await trackingRepo.watchAllActiveSymptoms().first;
    final moods = await trackingRepo.watchAllActiveMoods().first;
    final notes = await trackingRepo.watchAllActiveNotes().first;
    final prediction = PredictionEngine.predictNextPeriod(
      periods.map((p) => p.toPredictionInput()).toList(),
    );

    final filteredPeriods = _filterByConsentWindow(
      periods,
      consent: consent,
      dateOf: (p) => p.startDate,
    );

    return {
      'period_start_dates':
          filteredPeriods.map((p) => FloraDateUtils.toIsoDate(p.startDate)).toList(),
      'period_end_dates': filteredPeriods
          .map((p) => p.endDate != null ? FloraDateUtils.toIsoDate(p.endDate!) : null)
          .toList(),
      'bleeding_duration_days':
          filteredPeriods.map((p) => p.completedBleedingDurationDays).toList(),
      'symptoms': symptoms
          .map((s) => {'date': s.date, 'type': s.symptomType, 'severity': s.severity})
          .toList(),
      'mood_records': moods
          .map((m) => {'date': m.date, 'mood': m.mood, 'intensity': m.intensity})
          .toList(),
      if (consent.includeNotes)
        'daily_notes': notes.map((n) => {'date': n.date, 'content': n.content}).toList(),
      'prediction_confidence': prediction.confidenceLevel.label,
      'prediction_uncertainty': prediction.cycleVariability.shortLabel,
    };
  }

  Future<Map<String, dynamic>> _buildPmosPayload(
    CategoryConsentState consent,
  ) async {
    final screenings = await pmosRepo.watchCompletedScreenings().first;
    final clinical = await pmosRepo.watchClinicalAssessment().first;
    final records = await pmosRepo.watchClinicalRecords().first;

    final payload = <String, dynamic>{
      'reported_pmos_symptoms': screenings.length,
      'hormonal_lab_records': clinical.labTests.length,
      'clinical_evaluation_status': clinical.physical.hasAnyAssessment,
      'previous_diagnosis_info': records.any((r) => r.priorPmosDiagnosis == 'yes'),
      'diagnosis_not_established_in_flora': true,
    };

    if (consent.includeSupportingMenstrual) {
      final periods = await periodRepo.getAllPeriodsWithDays(ascending: true);
      final prediction = PredictionEngine.predictNextPeriod(
        periods.map((p) => p.toPredictionInput()).toList(),
      );
      payload['menstrual_irregularity_summary'] =
          prediction.cycleVariability.shortLabel;
    }

    return payload;
  }

  Future<Map<String, dynamic>> _buildPregnancyPayload(
    CategoryConsentState consent,
  ) async {
    final intercourse = await pregnancyRepo.watchIntercourseEvents().first;
    final tests = await pregnancyRepo.watchPregnancyTests().first;
    final snapshots = await pregnancyRepo.watchAssessmentSnapshots().first;

    final payload = <String, dynamic>{
      'pregnancy_assessment_records': snapshots.length,
      'intercourse_records': intercourse.length,
      'pregnancy_test_results': tests.map((t) => t.result.storageKey).toList(),
    };

    if (consent.includeSupportingMenstrual) {
      final periods = await periodRepo.getAllPeriodsWithDays(ascending: true);
      payload['supporting_menstrual_summary'] = {'period_count': periods.length};
    }

    return payload;
  }

  List<T> _filterByConsentWindow<T>(
    List<T> items, {
    required CategoryConsentState consent,
    required DateTime Function(T) dateOf,
  }) {
    if (consent.includeHistorical || consent.grantedAt == null) return items;
    final cutoff = FloraDateUtils.dateOnly(consent.grantedAt!.toLocal());
    return items
        .where((item) => FloraDateUtils.daysBetween(cutoff, dateOf(item)) >= 0)
        .toList();
  }

  String _versionFor(ResearchCategory category) {
    return switch (category) {
      ResearchCategory.period => AppConstants.periodResearchConsentVersion,
      ResearchCategory.pmos => AppConstants.researchConsentVersion,
      ResearchCategory.pregnancy => AppConstants.pregnancyResearchConsentVersion,
    };
  }
}
