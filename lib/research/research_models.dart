import 'dart:convert';

enum ResearchCategory {
  period('PERIOD', 'Period / Menstrual Tracking'),
  pmos('PMOS', 'PMOS Research'),
  pregnancy('PREGNANCY', 'Pregnancy Control');

  const ResearchCategory(this.apiKey, this.label);
  final String apiKey;
  final String label;

  static ResearchCategory fromApiKey(String key) {
    return ResearchCategory.values.firstWhere(
      (c) => c.apiKey == key,
      orElse: () => ResearchCategory.period,
    );
  }
}

class CategoryConsentState {
  const CategoryConsentState({
    required this.category,
    this.isGranted = false,
    this.consentVersion = 'v3.0',
    this.includeHistorical = false,
    this.includeNotes = false,
    this.includeSupportingMenstrual = false,
    this.grantedAt,
    this.withdrawnAt,
  });

  final ResearchCategory category;
  final bool isGranted;
  final String consentVersion;
  final bool includeHistorical;
  final bool includeNotes;
  final bool includeSupportingMenstrual;
  final DateTime? grantedAt;
  final DateTime? withdrawnAt;

  Map<String, dynamic> get authorizedScope => {
        'include_notes': includeNotes,
        'include_supporting_menstrual': includeSupportingMenstrual,
      };

  Map<String, dynamic> toJson() => {
        'category': category.apiKey,
        'isGranted': isGranted,
        'consentVersion': consentVersion,
        'includeHistorical': includeHistorical,
        'includeNotes': includeNotes,
        'includeSupportingMenstrual': includeSupportingMenstrual,
        'grantedAt': grantedAt?.toIso8601String(),
        'withdrawnAt': withdrawnAt?.toIso8601String(),
      };

  factory CategoryConsentState.fromJson(
    ResearchCategory category,
    Map<String, dynamic> json,
  ) {
    return CategoryConsentState(
      category: category,
      isGranted: json['isGranted'] == true,
      consentVersion: (json['consentVersion'] as String?) ?? 'v3.0',
      includeHistorical: json['includeHistorical'] == true,
      includeNotes: json['includeNotes'] == true,
      includeSupportingMenstrual: json['includeSupportingMenstrual'] == true,
      grantedAt: json['grantedAt'] != null
          ? DateTime.tryParse(json['grantedAt'] as String)
          : null,
      withdrawnAt: json['withdrawnAt'] != null
          ? DateTime.tryParse(json['withdrawnAt'] as String)
          : null,
    );
  }

  String encode() => jsonEncode(toJson());
}

class ResearchSubmissionResult {
  const ResearchSubmissionResult({
    required this.category,
    required this.accepted,
    required this.statusCode,
    this.recordReference,
    this.errorCode,
  });

  final ResearchCategory category;
  final bool accepted;
  final int statusCode;
  final String? recordReference;
  final String? errorCode;
}

class ResearchDeletionResult {
  const ResearchDeletionResult({
    required this.category,
    required this.deleted,
    this.errorCode,
  });

  final ResearchCategory category;
  final bool deleted;
  final String? errorCode;
}
