import 'dart:convert';

import 'package:http/http.dart' as http;

import 'research_models.dart';

/// Gateway contract for calling Supabase Edge Functions.
/// Never holds or exposes the Supabase service-role key.
abstract class ResearchGatewayClient {
  bool get isConfigured;

  Future<bool> updateServerConsent({
    required String accessToken,
    required CategoryConsentState consent,
  });

  Future<bool> withdrawServerConsent({
    required String accessToken,
    required ResearchCategory category,
    required String consentVersion,
  });

  Future<ResearchSubmissionResult> submitCategoryPayload({
    required String accessToken,
    required ResearchCategory category,
    required String idempotencyKey,
    required bool isHistorical,
    required Map<String, dynamic> payload,
    String? recordDate,
  });

  Future<ResearchDeletionResult> requestCategoryDeletion({
    required String accessToken,
    required ResearchCategory category,
  });
}

/// Production HTTPS client calling Flora's Supabase Edge Functions using ONLY
/// the public anon key + authenticated user JWT (never a service-role key).
class SupabaseResearchGatewayClient implements ResearchGatewayClient {
  SupabaseResearchGatewayClient({
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    http.Client? httpClient,
  }) : _http = httpClient ?? http.Client();

  final String supabaseUrl;
  final String supabaseAnonKey;
  final http.Client _http;

  @override
  bool get isConfigured =>
      supabaseUrl.trim().startsWith('https://') &&
      supabaseAnonKey.trim().isNotEmpty;

  Uri _functionUri(String functionName) {
    final base = supabaseUrl.endsWith('/')
        ? supabaseUrl.substring(0, supabaseUrl.length - 1)
        : supabaseUrl;
    return Uri.parse('$base/functions/v1/$functionName');
  }

  Map<String, String> _headers(String accessToken) => {
        'Content-Type': 'application/json',
        'apikey': supabaseAnonKey,
        'Authorization': 'Bearer $accessToken',
      };

  @override
  Future<bool> updateServerConsent({
    required String accessToken,
    required CategoryConsentState consent,
  }) async {
    if (!isConfigured || accessToken.trim().isEmpty) return false;
    try {
      final res = await _http.post(
        _functionUri('research-consent-update'),
        headers: _headers(accessToken),
        body: jsonEncode({
          'consent_category': consent.category.apiKey,
          'is_granted': consent.isGranted,
          'consent_version': consent.consentVersion,
          'include_historical': consent.includeHistorical,
          'authorized_scope': consent.authorizedScope,
        }),
      );
      return res.statusCode >= 200 && res.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> withdrawServerConsent({
    required String accessToken,
    required ResearchCategory category,
    required String consentVersion,
  }) async {
    if (!isConfigured || accessToken.trim().isEmpty) return false;
    try {
      final res = await _http.post(
        _functionUri('research-consent-withdraw'),
        headers: _headers(accessToken),
        body: jsonEncode({
          'consent_category': category.apiKey,
          'consent_version': consentVersion,
        }),
      );
      return res.statusCode >= 200 && res.statusCode < 300;
    } catch (_) {
      return false;
    }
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
    if (!isConfigured) {
      return ResearchSubmissionResult(
        category: category,
        accepted: false,
        statusCode: 503,
        errorCode: 'SUPABASE_NOT_CONFIGURED',
      );
    }
    if (accessToken.trim().isEmpty) {
      return ResearchSubmissionResult(
        category: category,
        accepted: false,
        statusCode: 401,
        errorCode: 'AUTH_REQUIRED',
      );
    }

    final fnName = switch (category) {
      ResearchCategory.period => 'research-submit-period',
      ResearchCategory.pmos => 'research-submit-pmos',
      ResearchCategory.pregnancy => 'research-submit-pregnancy',
    };

    try {
      final body = <String, dynamic>{
        'idempotency_key': idempotencyKey,
        'is_historical': isHistorical,
        'payload': payload,
        'record_date': ?recordDate,
      };
      final res = await _http.post(
        _functionUri(fnName),
        headers: _headers(accessToken),
        body: jsonEncode(body),
      );
      final parsed = _tryDecode(res.body);
      final ok = res.statusCode >= 200 && res.statusCode < 300;
      return ResearchSubmissionResult(
        category: category,
        accepted: ok,
        statusCode: res.statusCode,
        recordReference: parsed?['record_reference'] as String?,
        errorCode: ok ? null : (parsed?['error'] as String? ?? 'HTTP_${res.statusCode}'),
      );
    } catch (_) {
      return ResearchSubmissionResult(
        category: category,
        accepted: false,
        statusCode: 0,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  @override
  Future<ResearchDeletionResult> requestCategoryDeletion({
    required String accessToken,
    required ResearchCategory category,
  }) async {
    if (!isConfigured || accessToken.trim().isEmpty) {
      return ResearchDeletionResult(
        category: category,
        deleted: false,
        errorCode: isConfigured ? 'AUTH_REQUIRED' : 'SUPABASE_NOT_CONFIGURED',
      );
    }
    try {
      final res = await _http.post(
        _functionUri('research-delete-data'),
        headers: _headers(accessToken),
        body: jsonEncode({'consent_category': category.apiKey}),
      );
      final ok = res.statusCode >= 200 && res.statusCode < 300;
      return ResearchDeletionResult(
        category: category,
        deleted: ok,
        errorCode: ok ? null : 'HTTP_${res.statusCode}',
      );
    } catch (_) {
      return ResearchDeletionResult(
        category: category,
        deleted: false,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  Map<String, dynamic>? _tryDecode(String body) {
    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }
}
