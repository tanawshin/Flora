import 'package:flutter_test/flutter_test.dart';

import 'package:flora/core/constants/app_constants.dart';
import 'package:flora/core/errors/flora_exceptions.dart';
import 'package:flora/data/database/app_database.dart';
import 'package:flora/data/repositories/period_repository.dart';
import 'package:flora/data/repositories/prediction_repository.dart';
import 'package:flora/data/repositories/profile_repository.dart';

void main() {
  late AppDatabase db;
  late ProfileRepository profileRepo;
  late PredictionRepository predictionRepo;
  late PeriodRepository periodRepo;

  setUp(() {
    db = AppDatabase.inMemory();
    profileRepo = ProfileRepository(db);
    predictionRepo = PredictionRepository(db);
    periodRepo = PeriodRepository(db, profileRepo, predictionRepo);
  });

  tearDown(() async {
    await db.close();
  });

  test('Test 1: Individual day entry groups consecutive days into one episode',
      () async {
    for (var day = 1; day <= 5; day++) {
      await periodRepo.logIndividualDay(
        date: DateTime(2026, 10, day),
        bleedingStatus: BleedingStatus.actualBleeding,
        flowIntensity: FlowIntensity.medium,
      );
    }

    final periods = await periodRepo.getAllPeriodsWithDays();
    final daily = await periodRepo.getAllActiveDailyRecords();

    expect(periods.length, 1);
    expect(daily.length, 5);
    expect(periods.first.startDate, DateTime(2026, 10, 1));
    expect(periods.first.endDate, DateTime(2026, 10, 5));
    expect(periods.first.completedBleedingDurationDays, 5);
    expect(
      daily.every((d) => d.periodId == periods.first.period.id),
      isTrue,
    );
  });

  test('Test 2: Date range entry saves one episode and generates 5 daily records',
      () async {
    final periodId = await periodRepo.logDateRange(
      startDate: DateTime(2026, 10, 1),
      endDate: DateTime(2026, 10, 5),
      flowIntensity: FlowIntensity.heavy,
    );

    final periods = await periodRepo.getAllPeriodsWithDays();
    final daily = await periodRepo.getAllActiveDailyRecords();

    expect(periods.length, 1);
    expect(periods.first.period.id, periodId);
    expect(periods.first.startDate, DateTime(2026, 10, 1));
    expect(periods.first.endDate, DateTime(2026, 10, 5));
    expect(periods.first.completedBleedingDurationDays, 5);
    expect(daily.length, 5);
    expect(daily.every((d) => d.periodId == periodId), isTrue);
  });

  test(
      'Test 3: Equivalent data representation between Method A and Method B for predictions',
      () async {
    final dbB = AppDatabase.inMemory();
    final profileB = ProfileRepository(dbB);
    final predRepoB = PredictionRepository(dbB);
    final periodRepoB = PeriodRepository(dbB, profileB, predRepoB);

    try {
      final cycleStarts = [
        DateTime(2026, 1, 1),
        DateTime(2026, 1, 30), // 29 days
        DateTime(2026, 2, 27), // 28 days
        DateTime(2026, 3, 28), // 29 days
      ];

      // DB A: Individual days
      for (final start in cycleStarts) {
        for (var offset = 0; offset < 5; offset++) {
          await periodRepo.logIndividualDay(
            date: DateTime(start.year, start.month, start.day + offset),
          );
        }
      }

      // DB B: Date ranges
      for (final start in cycleStarts) {
        await periodRepoB.logDateRange(
          startDate: start,
          endDate: DateTime(start.year, start.month, start.day + 4),
        );
      }

      final predA = await predictionRepo.recalculateAndSave();
      final predB = await predRepoB.recalculateAndSave();

      expect(predA.predictedCycleLength, predB.predictedCycleLength);
      expect(predA.predictedBleedingDuration, predB.predictedBleedingDuration);
      expect(predA.predictedNextPeriodDate, predB.predictedNextPeriodDate);
      expect(predA.earliestEstimatedDate, predB.earliestEstimatedDate);
      expect(predA.latestEstimatedDate, predB.latestEstimatedDate);
      expect(predA.validCycleCount, predB.validCycleCount);
    } finally {
      await dbB.close();
    }
  });

  test('Test 4: Duplicate prevention on existing date range & adjacent update',
      () async {
    await periodRepo.logDateRange(
      startDate: DateTime(2026, 10, 1),
      endDate: DateTime(2026, 10, 5),
      flowIntensity: FlowIntensity.medium,
    );

    await expectLater(
      () => periodRepo.logIndividualDay(date: DateTime(2026, 10, 3)),
      throwsA(isA<DuplicateBleedingDayException>()),
    );

    // Updating existing record in place does not duplicate.
    await periodRepo.logIndividualDay(
      date: DateTime(2026, 10, 3),
      flowIntensity: FlowIntensity.heavy,
      notes: 'Updated flow',
      updateExisting: true,
    );
    expect((await periodRepo.getAllPeriodsWithDays()).length, 1);
    expect((await periodRepo.getAllActiveDailyRecords()).length, 5);

    // Adding consecutive day Oct 6 extends the existing date range period.
    await periodRepo.logIndividualDay(date: DateTime(2026, 10, 6));
    final periods = await periodRepo.getAllPeriodsWithDays();
    expect(periods.length, 1);
    expect(periods.first.endDate, DateTime(2026, 10, 6));
    expect(periods.first.completedBleedingDurationDays, 6);
  });

  test('Test 5: Overlapping date ranges require explicit resolution', () async {
    await periodRepo.logDateRange(
      startDate: DateTime(2026, 10, 1),
      endDate: DateTime(2026, 10, 5),
    );

    PeriodOverlapException? caught;
    try {
      await periodRepo.logDateRange(
        startDate: DateTime(2026, 10, 4),
        endDate: DateTime(2026, 10, 8),
      );
    } on PeriodOverlapException catch (e) {
      caught = e;
    }

    expect(caught, isNotNull);
    expect(caught!.overlappingPeriodIds.length, 1);

    // Explicit user merge produces one continuous episode Oct 1-8 without duplicates.
    await periodRepo.mergeWithOverlappingPeriods(
      overlappingPeriodIds: caught.overlappingPeriodIds,
      startDate: DateTime(2026, 10, 4),
      endDate: DateTime(2026, 10, 8),
    );

    final periods = await periodRepo.getAllPeriodsWithDays();
    final daily = await periodRepo.getAllActiveDailyRecords();
    expect(periods.length, 1);
    expect(periods.first.startDate, DateTime(2026, 10, 1));
    expect(periods.first.endDate, DateTime(2026, 10, 8));
    expect(daily.length, 8);
  });

  test('Test 6: Individual days with gaps never silently invent missing dates',
      () async {
    await periodRepo.logIndividualDay(date: DateTime(2026, 10, 1));
    await periodRepo.logIndividualDay(date: DateTime(2026, 10, 2));

    // Oct 4 after Oct 2 has a 1-day gap (Oct 3). Should prompt rather than invent Oct 3.
    await expectLater(
      () => periodRepo.logIndividualDay(date: DateTime(2026, 10, 4)),
      throwsA(isA<GapNearPeriodException>()),
    );

    // Keeping separate records preserves Oct 1-2 and Oct 4-5 without inventing Oct 3.
    await periodRepo.logIndividualDay(
      date: DateTime(2026, 10, 4),
      keepSeparateOnGap: true,
    );
    await periodRepo.logIndividualDay(date: DateTime(2026, 10, 5));

    final dailyDates = (await periodRepo.getAllActiveDailyRecords())
        .map((e) => e.date)
        .toList();
    expect(dailyDates, ['2026-10-01', '2026-10-02', '2026-10-04', '2026-10-05']);
    expect(dailyDates.contains('2026-10-03'), isFalse);
  });

  test('Test 7: Ongoing period does not finalize bleeding duration', () async {
    await periodRepo.logDateRange(
      startDate: DateTime(2026, 10, 1),
      endDate: null,
      isOngoing: true,
    );

    final periods = await periodRepo.getAllPeriodsWithDays();
    expect(periods.length, 1);
    expect(periods.first.isOngoing, isTrue);
    expect(periods.first.endDate, isNull);
    expect(periods.first.completedBleedingDurationDays, isNull);

    final prediction = await predictionRepo.recalculateAndSave();
    expect(prediction.predictedBleedingDuration, isNull);
  });

  test('Test 8: Spotting is stored separately and does not start a new cycle',
      () async {
    await periodRepo.logIndividualDay(
      date: DateTime(2026, 10, 15),
      bleedingStatus: BleedingStatus.spotting,
      notes: 'Light mid-cycle spotting',
    );

    final periods = await periodRepo.getAllPeriodsWithDays();
    final daily = await periodRepo.getAllActiveDailyRecords();

    expect(periods, isEmpty);
    expect(daily.length, 1);
    expect(daily.first.periodId, isNull);
    expect(daily.first.bleedingStatus, BleedingStatus.spotting.storageKey);
  });
}
