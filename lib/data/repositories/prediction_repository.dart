import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../../prediction/prediction_engine.dart';
import '../../prediction/prediction_models.dart';
import '../database/app_database.dart';
import '../models/period_with_days.dart';

class PredictionRepository {
  PredictionRepository(
    this._db, {
    this._onPredictionUpdated,
  });

  final AppDatabase _db;
  final Future<void> Function(PredictionResult result)? _onPredictionUpdated;
  static const _uuid = Uuid();

  /// Computes a live [PredictionResult] from current active menstrual periods
  /// and saves a snapshot in `prediction_histories` whenever meaningful data changes.
  Future<PredictionResult> recalculateAndSave({bool persistHistory = true}) async {
    final activePeriods = await (_db.select(_db.menstrualPeriods)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.startDate)]))
        .get();

    final inputs = activePeriods
        .map(
          (p) => MenstrualRecordInput(
            id: p.id,
            startDate: FloraDateUtils.parseIsoDate(p.startDate),
            endDate: FloraDateUtils.tryParseIsoDate(p.endDate),
            isOngoing: p.isOngoing || p.endDate == null,
          ),
        )
        .toList();

    final result = PredictionEngine.predictNextPeriod(inputs);

    if (persistHistory && activePeriods.isNotEmpty) {
      await _savePredictionSnapshotIfChanged(result);
    }

    if (_onPredictionUpdated != null) {
      await _onPredictionUpdated(result);
    }

    return result;
  }

  Future<void> _savePredictionSnapshotIfChanged(PredictionResult result) async {
    final latest = await (_db.select(_db.predictionHistories)
          ..orderBy([(t) => OrderingTerm.desc(t.generatedAt)])
          ..limit(1))
        .getSingleOrNull();

    final nextStr = result.predictedNextPeriodDate != null
        ? FloraDateUtils.toIsoDate(result.predictedNextPeriodDate!)
        : null;
    final earliestStr = result.earliestEstimatedDate != null
        ? FloraDateUtils.toIsoDate(result.earliestEstimatedDate!)
        : null;
    final latestStr = result.latestEstimatedDate != null
        ? FloraDateUtils.toIsoDate(result.latestEstimatedDate!)
        : null;

    if (latest != null &&
        latest.predictedNextPeriodDate == nextStr &&
        latest.predictedCycleLength == result.predictedCycleLength &&
        latest.predictedBleedingDuration == result.predictedBleedingDuration &&
        latest.earliestEstimatedDate == earliestStr &&
        latest.latestEstimatedDate == latestStr &&
        latest.variability == result.cycleVariability.shortLabel &&
        latest.confidenceLevel == result.confidenceLevel.label &&
        latest.validCycleCount == result.validCycleCount) {
      return;
    }

    await _db.into(_db.predictionHistories).insert(
          PredictionHistoriesCompanion.insert(
            id: _uuid.v4(),
            generatedAt: DateTime.now().toUtc(),
            predictedNextPeriodDate: Value(nextStr),
            predictedCycleLength: Value(result.predictedCycleLength),
            predictedBleedingDuration: Value(result.predictedBleedingDuration),
            earliestEstimatedDate: Value(earliestStr),
            latestEstimatedDate: Value(latestStr),
            variability: result.cycleVariability.shortLabel,
            confidenceLevel: result.confidenceLevel.label,
            algorithmVersion: AppConstants.predictionAlgorithmVersion,
            validCycleCount: Value(result.validCycleCount),
          ),
        );
  }

  Stream<List<PredictionHistory>> watchPredictionHistory() {
    return (_db.select(_db.predictionHistories)
          ..orderBy([(t) => OrderingTerm.desc(t.generatedAt)]))
        .watch();
  }

  Future<List<PredictionHistory>> getPredictionHistory() {
    return (_db.select(_db.predictionHistories)
          ..orderBy([(t) => OrderingTerm.desc(t.generatedAt)]))
        .get();
  }

  /// Helper to convert a list of [PeriodWithDays] directly into a [PredictionResult]
  /// without touching the database.
  PredictionResult computeFromPeriods(List<PeriodWithDays> periods) {
    return PredictionEngine.predictNextPeriod(
      periods.map((e) => e.toPredictionInput()).toList(),
    );
  }
}
