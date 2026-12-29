import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flora/core/theme/flora_theme.dart';
import 'package:flora/core/utils/date_utils.dart';
import 'package:flora/data/database/app_database.dart';
import 'package:flora/data/repositories/period_repository.dart';
import 'package:flora/data/repositories/prediction_repository.dart';
import 'package:flora/data/repositories/profile_repository.dart';
import 'package:flora/features/dashboard/widgets/menstrual_cycle_dial.dart';
import 'package:flora/fertility/fertility_estimator.dart';
import 'package:flora/prediction/prediction_engine.dart';

void main() {
  group('CycleDialCalculator — Dynamic Cycle-Length Adaptation', () {
    Future<CycleDialData?> buildDialForCycleLength({
      required int cycleLength,
      required int bleedingDays,
      required int currentDayOffset,
    }) async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);

      final profileRepo = ProfileRepository(db);
      final predRepo = PredictionRepository(db);
      final periodRepo = PeriodRepository(db, profileRepo, predRepo);

      final today = FloraDateUtils.today();
      final p3Start = FloraDateUtils.addDays(today, -currentDayOffset);
      final p2Start = FloraDateUtils.addDays(p3Start, -cycleLength);
      final p1Start = FloraDateUtils.addDays(p2Start, -cycleLength);

      for (final start in [p1Start, p2Start, p3Start]) {
        await periodRepo.logDateRange(
          startDate: start,
          endDate: FloraDateUtils.addDays(start, bleedingDays - 1),
        );
      }

      final periods = await periodRepo.getAllPeriodsWithDays();
      final prediction = PredictionEngine.predictNextPeriod(
        periods.map((p) => p.toPredictionInput()).toList(),
      );
      final fertility = FertilityEstimator.estimate(
        periods: periods,
        prediction: prediction,
        observations: const [],
      );
      final cycleState = PredictionEngine.estimateCurrentCycleState(
        today: today,
        lastConfirmedPeriodStart: periods.first.startDate,
        lastConfirmedPeriodEnd: periods.first.endDate,
        predictedCycleLength: prediction.predictedCycleLength,
        predictedBleedingDuration: prediction.predictedBleedingDuration,
        isCurrentlyOngoing: periods.first.isOngoing,
      );

      return CycleDialCalculator.build(
        periods: periods,
        prediction: prediction,
        fertility: fertility,
        cycleDay: cycleState.cycleDay,
        phase: cycleState.phase,
      );
    }

    test('adapts dynamically to 24, 28, 32, and 35-day cycles without hardcoding Day 14 ovulation',
        () async {
      for (final len in [24, 28, 32, 35]) {
        final data = await buildDialForCycleLength(
          cycleLength: len,
          bleedingDays: 5,
          currentDayOffset: 8,
        );
        expect(data, isNotNull);
        expect(data!.totalCycleDays, len);
        expect(data.currentCycleDay, 9);
        expect(data.segments.length, 4);

        final ov = data.segmentFor(DialPhaseType.ovulation);
        if (len == 24) {
          expect(ov.startDay, lessThan(14));
        } else if (len == 35) {
          expect(ov.startDay, greaterThan(14));
        }

        // Day 1 is at 12 o'clock (-pi / 2); Day N distributes evenly around 360°
        expect(data.angleForDay(1), closeTo(-math.pi / 2, 0.001));
        final expectedDay9Angle = -math.pi / 2 + (8 / len) * 2 * math.pi;
        expect(data.angleForDay(9), closeTo(expectedDay9Angle, 0.001));
      }
    });

    test('returns null when historical cycle data is insufficient', () {
      final prediction = PredictionEngine.predictNextPeriod(const []);
      final fertility = FertilityEstimator.estimate(
        periods: const [],
        prediction: prediction,
        observations: const [],
      );
      final dial = CycleDialCalculator.build(
        periods: const [],
        prediction: prediction,
        fertility: fertility,
        cycleDay: null,
        phase: null,
      );
      expect(dial, isNull);
    });
  });

  testWidgets('MenstrualCycleDial renders central day/phase and reveals explanation on phase tap',
      (WidgetTester tester) async {
    const data = CycleDialData(
      totalCycleDays: 32,
      currentCycleDay: 9,
      currentPhase: DialPhaseType.follicular,
      segments: [
        CycleDialPhaseSegment(
          type: DialPhaseType.menstrual,
          label: 'Menstrual Phase',
          shortLabel: 'Menstrual',
          startDay: 1,
          endDay: 5,
          icon: Icons.water_drop_rounded,
          explanation: 'Menstrual explanation.',
        ),
        CycleDialPhaseSegment(
          type: DialPhaseType.follicular,
          label: 'Follicular Phase',
          shortLabel: 'Follicular',
          startDay: 6,
          endDay: 16,
          icon: Icons.eco_outlined,
          explanation: 'Follicular explanation.',
        ),
        CycleDialPhaseSegment(
          type: DialPhaseType.ovulation,
          label: 'Ovulation',
          shortLabel: 'Ovulation',
          startDay: 17,
          endDay: 19,
          icon: Icons.wb_sunny_outlined,
          explanation: 'Ovulation explanation.',
        ),
        CycleDialPhaseSegment(
          type: DialPhaseType.luteal,
          label: 'Luteal Phase',
          shortLabel: 'Luteal',
          startDay: 20,
          endDay: 32,
          icon: Icons.nights_stay_outlined,
          explanation: 'Luteal explanation.',
        ),
      ],
      isUncertain: false,
      uncertaintyLabel: 'Estimated from your 32-day personal cycle',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: FloraTheme.light(),
        home: const Scaffold(
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: MenstrualCycleDial(data: data),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('TODAY — DAY 9'), findsOneWidget);
    expect(find.text('DAY'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    expect(find.text('CURRENT PHASE'), findsNothing);
    expect(find.text('FOLLICULAR PHASE'), findsOneWidget);
    expect(find.text('Ovulation · Days 17–19'), findsOneWidget);

    await tester.tap(find.text('Ovulation · Days 17–19'));
    await tester.pumpAndSettle();
    expect(find.text('Ovulation explanation.'), findsOneWidget);
  });
}
