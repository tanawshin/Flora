import 'dart:async';
import 'dart:convert';

import '../core/security/secure_storage_service.dart';
import 'research_models.dart';

/// Local-first persistent store for independent category-level research consent.
/// All three categories (PERIOD, PMOS, PREGNANCY) strictly default to OFF.
class ResearchConsentStore {
  ResearchConsentStore(this._storage);

  final SecureStorageService _storage;
  final _controller = StreamController<Map<ResearchCategory, CategoryConsentState>>.broadcast();

  static String _keyFor(ResearchCategory category) =>
      'flora_research_consent_${category.apiKey.toLowerCase()}';

  Future<CategoryConsentState> getConsent(ResearchCategory category) async {
    final raw = await _storage.read(_keyFor(category));
    if (raw == null || raw.trim().isEmpty) {
      return CategoryConsentState(category: category, isGranted: false);
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return CategoryConsentState.fromJson(category, decoded);
    } catch (_) {
      return CategoryConsentState(category: category, isGranted: false);
    }
  }

  Future<Map<ResearchCategory, CategoryConsentState>> getAllConsents() async {
    final result = <ResearchCategory, CategoryConsentState>{};
    for (final c in ResearchCategory.values) {
      result[c] = await getConsent(c);
    }
    return result;
  }

  Stream<Map<ResearchCategory, CategoryConsentState>> watchAllConsents() async* {
    yield await getAllConsents();
    yield* _controller.stream;
  }

  Future<CategoryConsentState> grantConsent({
    required ResearchCategory category,
    required String consentVersion,
    bool includeHistorical = false,
    bool includeNotes = false,
    bool includeSupportingMenstrual = false,
  }) async {
    final state = CategoryConsentState(
      category: category,
      isGranted: true,
      consentVersion: consentVersion,
      includeHistorical: includeHistorical,
      includeNotes: includeNotes,
      includeSupportingMenstrual: includeSupportingMenstrual,
      grantedAt: DateTime.now().toUtc(),
      withdrawnAt: null,
    );
    await _storage.write(_keyFor(category), state.encode());
    _controller.add(await getAllConsents());
    return state;
  }

  Future<CategoryConsentState> withdrawConsent({
    required ResearchCategory category,
    required String consentVersion,
  }) async {
    final state = CategoryConsentState(
      category: category,
      isGranted: false,
      consentVersion: consentVersion,
      includeHistorical: false,
      includeNotes: false,
      includeSupportingMenstrual: false,
      grantedAt: null,
      withdrawnAt: DateTime.now().toUtc(),
    );
    await _storage.write(_keyFor(category), state.encode());
    _controller.add(await getAllConsents());
    return state;
  }

  void dispose() {
    _controller.close();
  }
}
