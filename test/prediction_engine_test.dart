import 'package:flutter_test/flutter_test.dart';

import 'package:flora/data/database/app_database.dart';
import 'package:flora/data/repositories/period_repository.dart';
import 'package:flora/data/repositories/prediction_repository.dart';
import 'package:flora/data/repositories/profile_repository.dart';
import 'package:flora/data/services/notification_service.dart';
import 'package:flora/prediction/prediction_engine.dart';
import 'package:flora/prediction/prediction_models.dart';

void main() {
  group('Test 9: Prediction Engine', () {
    test('Insufficient data with 0 or 1 period never fabricates prediction', () {
      final empty = predictNextPeriod(const []);
      expect(empty.insufficientData, isTrue);
      expect(empty.predictedNextPeriodDate, isNull);
      expect(empty.confidenceLevel, PredictionConfidence.insufficient);

      final single = predictNextPeriod([
        MenstrualRecordInput(
          id: '1',
          startDate: DateTime(2026, 10, 1),
          endDate: DateTime(2026, 10, 5),
        ),
      ]);
      expect(single.insufficientData, isTrue);
      expect(single.predictedNextPeriodDate, isNull);
      expect(single.predictedBleedingDuration, 5);
    });

    test('1 and 2 valid intervals yield preliminary/early low-confidence estimates',
        () {
      final oneInterval = predictNextPeriod([
        MenstrualRecordInput(
          id: '1',
          startDate: DateTime(2026, 1, 1),
          endDate: DateTime(2026, 1, 5),
        ),
        MenstrualRecordInput(
          id: '2',
          startDate: DateTime(2026, 1, 29),
          endDate: DateTime(2026, 2, 2),
        ),
      ]);

      expect(oneInterval.insufficientData, isFalse);
      expect(oneInterval.validCycleCount, 1);
      expect(oneInterval.predictedCycleLength, 28);
      expect(oneInterval.predictedNextPeriodDate, DateTime(2026, 2, 26));
      expect(oneInterval.confidenceLevel, PredictionConfidence.low);
      expect(oneInterval.stats.sampleStandardDeviation, isNull);
    });

    test('Consistent 6+ cycles yield High confidence and exact WMA prediction',
        () {
      // Starts spaced by: 28, 28, 29, 28, 28, 29 days
      final starts = [
        DateTime(2026, 1, 1),
        DateTime(2026, 1, 29), // 28
        DateTime(2026, 2, 26), // 28
        DateTime(2026, 3, 27), // 29
        DateTime(2026, 4, 24), // 28
        DateTime(2026, 5, 22), // 28
        DateTime(2026, 6, 20), // 29
      ];
      final records = [
        for (var i = 0; i < starts.length; i++)
          MenstrualRecordInput(
            id: '$i',
            startDate: starts[i],
            endDate: DateTime(starts[i].year, starts[i].month, starts[i].day + 4),
          ),
      ];

      final res = predictNextPeriod(records);
      expect(res.validCycleCount, 6);
      expect(res.cycleVariability, CycleVariability.consistent);
      expect(res.confidenceLevel, PredictionConfidence.high);
      expect(res.predictedCycleLength, 28);
      expect(res.predictedBleedingDuration, 5);
      expect(res.predictedNextPeriodDate, DateTime(2026, 7, 18));
      expect(res.earliestEstimatedDate, DateTime(2026, 7, 16));
      expect(res.latestEstimatedDate, DateTime(2026, 7, 20));
    });

    test('Moderately variable cycles (SD 3-7) yield Moderate variability & Medium confidence',
        () {
      // Intervals: 25, 32, 27, 34 -> SD ~ 4.20
      final starts = [
        DateTime(2026, 1, 1),
        DateTime(2026, 1, 26), // 25
        DateTime(2026, 2, 27), // 32
        DateTime(2026, 3, 26), // 27
        DateTime(2026, 4, 29), // 34
      ];
      final records = [
        for (var i = 0; i < starts.length; i++)
          MenstrualRecordInput(
            id: '$i',
            startDate: starts[i],
            endDate: DateTime(starts[i].year, starts[i].month, starts[i].day + 4),
          ),
      ];

      final res = predictNextPeriod(records);
      expect(res.cycleVariability, CycleVariability.moderate);
      expect(res.confidenceLevel, PredictionConfidence.medium);
    });

    test('Highly variable cycles (SD > 7) yield High variability & Low confidence',
        () {
      // Intervals: 21, 40, 22, 42 -> SD ~ 11.3
      final starts = [
        DateTime(2026, 1, 1),
        DateTime(2026, 1, 22), // 21
        DateTime(2026, 3, 3), // 40
        DateTime(2026, 3, 25), // 22
        DateTime(2026, 5, 6), // 42
      ];
      final records = [
        for (var i = 0; i < starts.length; i++)
          MenstrualRecordInput(
            id: '$i',
            startDate: starts[i],
            endDate: DateTime(starts[i].year, starts[i].month, starts[i].day + 4),
          ),
      ];

      final res = predictNextPeriod(records);
      expect(res.cycleVariability, CycleVariability.high);
      expect(res.confidenceLevel, PredictionConfidence.low);
    });

    test('Adaptive updating on add, edit, and delete updates predictions and history',
        () async {
      final db = AppDatabase.inMemory();
      final profileRepo = ProfileRepository(db);
      final predRepo = PredictionRepository(db);
      final periodRepo = PeriodRepository(db, profileRepo, predRepo);

      try {
        final p1 = await periodRepo.logDateRange(
          startDate: DateTime(2026, 1, 1),
          endDate: DateTime(2026, 1, 5),
        );
        await periodRepo.logDateRange(
          startDate: DateTime(2026, 1, 29),
          endDate: DateTime(2026, 2, 2),
        );
        await periodRepo.logDateRange(
          startDate: DateTime(2026, 2, 26),
          endDate: DateTime(2026, 3, 2),
        );

        var latest = await predRepo.recalculateAndSave(persistHistory: false);
        expect(latest.predictedNextPeriodDate, DateTime(2026, 3, 26));

        // Add a new period (31-day cycle)
        await periodRepo.logDateRange(
          startDate: DateTime(2026, 3, 29),
          endDate: DateTime(2026, 4, 2),
        );
        latest = await predRepo.recalculateAndSave(persistHistory: false);
        expect(latest.validCycleCount, 3);
        expect(latest.predictedNextPeriodDate, DateTime(2026, 4, 27));

        // Edit historical period p1 to a later date (34 day cycle)
        await periodRepo.updatePeriod(
          periodId: p1,
          startDate: DateTime(2026, 1, 3),
          endDate: DateTime(2026, 1, 7),
        );
        latest = await predRepo.recalculateAndSave(persistHistory: false);
        expect(latest.validCycleCount, 3);

        // Delete historical period p1
        await periodRepo.deletePeriod(p1);
        latest = await predRepo.recalculateAndSave(persistHistory: false);
        expect(latest.validCycleCount, 2);

        final history = await predRepo.getPredictionHistory();
        expect(history.length, greaterThanOrEqualTo(3));
      } finally {
        await db.close();
      }
    });

    test('Period reminder schedule creates 3 daily messages before predicted period',
        () {
      final plans = PeriodNotificationService.buildReminderPlans(
        predictedNextPeriodDate: DateTime(2026, 12, 25),
        now: DateTime(2026, 12, 20, 10, 0),
      );

      expect(plans.length, 3);
      expect(plans[0].scheduledDate, DateTime(2026, 12, 22, 9, 0));
      expect(plans[0].body, 'Your period will arrive after 3 days.');
      expect(plans[1].scheduledDate, DateTime(2026, 12, 23, 9, 0));
      expect(plans[1].body, 'Your period will arrive after 2 days.');
      expect(plans[2].scheduledDate, DateTime(2026, 12, 24, 9, 0));
      expect(plans[2].body, 'Your period will arrive after 1 days.');

      expect(
        PeriodNotificationService.buildReminderPlans(
          predictedNextPeriodDate: null,
          now: DateTime(2026, 12, 20),
        ),
        isEmpty,
      );
    });
  });
}
