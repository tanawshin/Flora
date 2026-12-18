import 'dart:convert';

import '../core/utils/date_utils.dart';

/// Measurement unit for Basal Body Temperature (BBT).
enum BbtUnit {
  celsius('celsius', '°C'),
  fahrenheit('fahrenheit', '°F');

  const BbtUnit(this.storageKey, this.symbol);
  final String storageKey;
  final String symbol;

  static BbtUnit fromKey(String? key) {
    for (final v in BbtUnit.values) {
      if (v.storageKey == key) return v;
    }
    return BbtUnit.celsius;
  }

  double toCelsius(double value) =>
      this == BbtUnit.celsius ? value : (value - 32.0) * 5.0 / 9.0;

  double fromCelsius(double celsius) =>
      this == BbtUnit.celsius ? celsius : (celsius * 9.0 / 5.0) + 32.0;

  bool isPlausible(double value) {
    final c = toCelsius(value);
    return c >= 34.5 && c <= 40.5;
  }
}

/// Cervical mucus quality categories for fertility awareness tracking.
enum CervicalMucusType {
  dry('dry', 'Dry', 'Minimal or no noticeable vaginal discharge'),
  sticky('sticky', 'Sticky', 'Thick, tacky, or crumbly discharge (lower fertility)'),
  creamy('creamy', 'Creamy', 'Lotion-like, smooth, opaque or white discharge'),
  watery('watery', 'Watery', 'Clear, fluid discharge resembling water (higher fertility)'),
  eggWhite(
    'eggWhite',
    'Egg-White',
    'Clear, stretchy, slippery discharge (peak fertile quality)',
  ),
  custom('custom', 'Custom', 'Custom user-described observation');

  const CervicalMucusType(this.storageKey, this.label, this.description);
  final String storageKey;
  final String label;
  final String description;

  bool get isFertileQuality =>
      this == CervicalMucusType.watery || this == CervicalMucusType.eggWhite;

  static CervicalMucusType? fromKey(String? key) {
    if (key == null || key.isEmpty) return null;
    for (final v in CervicalMucusType.values) {
      if (v.storageKey == key) return v;
    }
    return null;
  }
}

/// Optional urine luteinizing hormone (LH) ovulation test result.
enum OvulationTestResult {
  positive('positive', 'Positive (LH Surge)'),
  negative('negative', 'Negative'),
  notTested('notTested', 'Not Tested');

  const OvulationTestResult(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static OvulationTestResult? fromKey(String? key) {
    if (key == null || key.isEmpty) return null;
    for (final v in OvulationTestResult.values) {
      if (v.storageKey == key) return v;
    }
    return null;
  }
}

/// Common ovulation-related physical or cycle-phase symptoms.
enum OvulationSymptomType {
  pelvicTwinge('pelvicTwinge', 'One-sided pelvic twinge'),
  increasedLibido('increasedLibido', 'Increased libido'),
  breastSensitivity('breastSensitivity', 'Breast sensitivity'),
  bloating('bloating', 'Mid-cycle bloating'),
  lightSpotting('lightSpotting', 'Light mid-cycle spotting'),
  energyShift('energyShift', 'Higher energy / clarity'),
  cervicalSoftness('cervicalSoftness', 'Soft / open cervix feeling');

  const OvulationSymptomType(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static OvulationSymptomType? fromKey(String key) {
    for (final v in OvulationSymptomType.values) {
      if (v.storageKey == key) return v;
    }
    return null;
  }
}

/// Educational reproductive phase overview derived from cycle history & logs.
enum ReproductivePhase {
  menstrual(
    'Menstrual Phase',
    'The uterine lining sheds during bleeding. New ovarian follicles are starting to be recruited in the background.',
  ),
  follicular(
    'Follicular Phase',
    'Estrogen gradually rises as an ovarian follicle matures. Follicular phase length naturally varies from person to person and cycle to cycle—ovulation does not always occur on cycle day 14.',
  ),
  ovulatoryWindow(
    'Estimated Fertile / Ovulatory Window',
    'Estrogen peaks and luteinizing hormone (LH) typically surges before an egg is released. Sperm can survive up to about 5 days in fertile cervical mucus, so fertile days span before and around ovulation.',
  ),
  luteal(
    'Luteal Phase',
    'After ovulation, the corpus luteum releases progesterone, which raises resting Basal Body Temperature slightly and thickens cervical mucus until the next period or pregnancy.',
  ),
  insufficient(
    'Insufficient Cycle Data',
    'Log at least one confirmed period start date to view estimated phase boundaries. Even without period logs, you can still track daily BBT, cervical mucus, and ovulation tests here.',
  );

  const ReproductivePhase(this.title, this.explanation);
  final String title;
  final String explanation;
}

/// Uncertainty level for fertility/ovulation estimates.
enum FertilityUncertaintyLevel {
  insufficient('Insufficient Data'),
  low('More Consistent Pattern'),
  moderate('Moderate Uncertainty'),
  high('High Variability / Wide Range');

  const FertilityUncertaintyLevel(this.label);
  final String label;
}

/// Domain model for a single day's fertility & ovulation observation.
class FertilityObservationModel {
  const FertilityObservationModel({
    required this.id,
    required this.date,
    this.bbtValue,
    this.bbtUnit = BbtUnit.celsius,
    this.bbtMeasurementTime,
    this.cervicalMucus,
    this.cervicalMucusCustom,
    this.ovulationTestResult,
    this.ovulationSymptoms = const [],
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final DateTime date;
  final double? bbtValue;
  final BbtUnit bbtUnit;
  final String? bbtMeasurementTime;
  final CervicalMucusType? cervicalMucus;
  final String? cervicalMucusCustom;
  final OvulationTestResult? ovulationTestResult;
  final List<OvulationSymptomType> ovulationSymptoms;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get isoDate => FloraDateUtils.toIsoDate(date);

  double? get bbtCelsius =>
      bbtValue == null ? null : bbtUnit.toCelsius(bbtValue!);

  String? get formattedBbt => bbtValue == null
      ? null
      : '${bbtValue!.toStringAsFixed(2)} ${bbtUnit.symbol}';

  String? get cervicalMucusDisplay {
    if (cervicalMucus == null) return null;
    if (cervicalMucus == CervicalMucusType.custom &&
        (cervicalMucusCustom?.trim().isNotEmpty ?? false)) {
      return cervicalMucusCustom!.trim();
    }
    return cervicalMucus!.label;
  }

  bool get hasAnyData =>
      bbtValue != null ||
      cervicalMucus != null ||
      ovulationTestResult != null ||
      ovulationSymptoms.isNotEmpty ||
      (notes?.trim().isNotEmpty ?? false);

  static List<OvulationSymptomType> decodeSymptoms(String raw) {
    if (raw.trim().isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => OvulationSymptomType.fromKey(e.toString()))
          .whereType<OvulationSymptomType>()
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static String encodeSymptoms(List<OvulationSymptomType> list) =>
      jsonEncode(list.map((e) => e.storageKey).toList());
}

/// Retrospective Basal Body Temperature shift analysis using the conservative
/// 3-over-6 thermal shift pattern (requires 6 baseline readings + >= 3 elevated
/// readings >= 0.2°C above the baseline high). Never confirms from 1 reading.
class BbtThermalShiftSummary {
  const BbtThermalShiftSummary({
    required this.shiftDetected,
    this.shiftDate,
    this.baselineCelsius,
    this.elevatedAverageCelsius,
    required this.readingCount,
    required this.explanation,
  });

  final bool shiftDetected;
  final DateTime? shiftDate;
  final double? baselineCelsius;
  final double? elevatedAverageCelsius;
  final int readingCount;
  final String explanation;
}

/// Complete, non-diagnostic fertility & ovulation estimate combining read-only
/// cycle prediction output with user-recorded BBT, cervical mucus, and LH tests.
class FertilityEstimate {
  const FertilityEstimate({
    required this.insufficientData,
    required this.currentPhase,
    required this.uncertaintyLevel,
    this.estimatedOvulationDate,
    this.fertileWindowStart,
    this.fertileWindowEnd,
    this.follicularPhaseStart,
    this.follicularPhaseEnd,
    this.lutealPhaseStart,
    this.lutealPhaseEnd,
    this.estimatedCycleLengthDays,
    this.estimatedLutealLengthDays,
    this.uncertaintyWindowDays,
    this.retrospectivePossibleOvulationDate,
    this.retrospectiveBasis,
    this.bbtShiftSummary,
    this.recentPositiveLhDate,
    this.recentPeakMucusDate,
    required this.guidanceSummary,
    required this.uncertaintyExplanation,
    required this.scientificLimitationNotice,
    this.emptyStateReason,
  });

  final bool insufficientData;
  final ReproductivePhase currentPhase;
  final FertilityUncertaintyLevel uncertaintyLevel;

  /// Calendar-derived estimated ovulation date (never hardcoded to Day 14).
  final DateTime? estimatedOvulationDate;

  /// Calendar-derived estimated fertile window (approx. 5 days prior through
  /// 1 day after estimated ovulation, widened under higher cycle variability).
  final DateTime? fertileWindowStart;
  final DateTime? fertileWindowEnd;

  final DateTime? follicularPhaseStart;
  final DateTime? follicularPhaseEnd;
  final DateTime? lutealPhaseStart;
  final DateTime? lutealPhaseEnd;

  final int? estimatedCycleLengthDays;
  final int? estimatedLutealLengthDays;
  final int? uncertaintyWindowDays;

  /// Separate retrospective marker derived from recorded BBT thermal shift,
  /// LH surge, or fertile cervical mucus — never conflated with calendar prediction.
  final DateTime? retrospectivePossibleOvulationDate;
  final String? retrospectiveBasis;
  final BbtThermalShiftSummary? bbtShiftSummary;
  final DateTime? recentPositiveLhDate;
  final DateTime? recentPeakMucusDate;

  final String guidanceSummary;
  final String uncertaintyExplanation;
  final String scientificLimitationNotice;
  final String? emptyStateReason;
}
