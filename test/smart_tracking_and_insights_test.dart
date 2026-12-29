import 'package:flutter_test/flutter_test.dart';

import 'package:flora/core/constants/app_constants.dart';
import 'package:flora/core/errors/flora_exceptions.dart';
import 'package:flora/core/utils/date_utils.dart';
import 'package:flora/data/database/app_database.dart';
import 'package:flora/data/repositories/fertility_repository.dart';
import 'package:flora/data/repositories/period_repository.dart';
import 'package:flora/data/repositories/prediction_repository.dart';
import 'package:flora/data/repositories/profile_repository.dart';
import 'package:flora/data/repositories/tracking_repository.dart';
import 'package:flora/insights/personalized_insights_engine.dart';

void main() {
  group('Future-date restriction across repositories', () {
    test('PeriodRepository, TrackingRepository, and FertilityRepository reject future dates',
        () async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);

      final profileRepo = ProfileRepository(db);
      final predRepo = PredictionRepository(db);
      final periodRepo = PeriodRepository(db, profileRepo, predRepo);
      final trackingRepo = TrackingRepository(db, profileRepo);
      final fertilityRepo = FertilityRepository(db);

      final tomorrow = FloraDateUtils.addDays(FloraDateUtils.today(), 1);
      final today = FloraDateUtils.today();

      await expectLater(
        () => periodRepo.logIndividualDay(date: tomorrow),
        throwsA(isA<FutureDateNotAllowedException>()),
      );
      await expectLater(
        () => periodRepo.logDateRange(startDate: today, endDate: tomorrow),
        throwsA(isA<FutureDateNotAllowedException>()),
      );
      await expectLater(
        () => trackingRepo.addSymptom(
          date: tomorrow,
          symptomType: SymptomType.cramps,
        ),
        throwsA(isA<FutureDateNotAllowedException>()),
      );
      await expectLater(
        () => trackingRepo.logMood(date: tomorrow, mood: MoodType.happy),
        throwsA(isA<FutureDateNotAllowedException>()),
      );
      await expectLater(
        () => trackingRepo.saveNote(date: tomorrow, content: 'Future note'),
        throwsA(isA<FutureDateNotAllowedException>()),
      );
      await expectLater(
        () => fertilityRepo.saveObservation(date: tomorrow, bbtValue: 36.6),
        throwsA(isA<FutureDateNotAllowedException>()),
      );

      // Today and past dates remain fully allowed
      await periodRepo.logIndividualDay(date: today);
      await trackingRepo.addSymptom(
        date: today,
        symptomType: SymptomType.headache,
      );
      await trackingRepo.logMood(date: today, mood: MoodType.good);
      await trackingRepo.saveNote(date: today, content: 'Today note');
      await fertilityRepo.saveObservation(date: today, bbtValue: 36.5);

      expect((await periodRepo.getAllActiveDailyRecords()).length, 1);
      expect((await fertilityRepo.getAllObservations()).length, 1);
    });
  });

  group('PersonalizedInsightsEngine', () {
    test('returns insufficient data state when history is empty', () {
      final report = PersonalizedInsightsEngine.analyze(
        periods: const [],
        symptoms: const [],
        moods: const [],
      );

      expect(report.hasSufficientData, isFalse);
      expect(report.insights, isEmpty);
    });

    test('generates cycle length, period duration, pre-period headache, and mood insights from history',
        () async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);

      final profileRepo = ProfileRepository(db);
      final predRepo = PredictionRepository(db);
      final periodRepo = PeriodRepository(db, profileRepo, predRepo);
      final trackingRepo = TrackingRepository(db, profileRepo);

      final today = FloraDateUtils.today();
      final p1Start = FloraDateUtils.addDays(today, -90);
      final p2Start = FloraDateUtils.addDays(today, -62);
      final p3Start = FloraDateUtils.addDays(today, -33);
      final p4Start = FloraDateUtils.addDays(today, -4);

      for (final start in [p1Start, p2Start, p3Start, p4Start]) {
        await periodRepo.logDateRange(
          startDate: start,
          endDate: FloraDateUtils.addDays(start, 3),
        );
      }

      // Log headaches 2 days before p2, p3, and p4
      for (final start in [p2Start, p3Start, p4Start]) {
        await trackingRepo.addSymptom(
          date: FloraDateUtils.addDays(start, -2),
          symptomType: SymptomType.headache,
        );
      }
      // Log recurring mood
      await trackingRepo.logMood(
        date: FloraDateUtils.addDays(today, -3),
        mood: MoodType.good,
      );
      await trackingRepo.logMood(
        date: FloraDateUtils.addDays(today, -1),
        mood: MoodType.good,
      );

      final periods = await periodRepo.getAllPeriodsWithDays(ascending: true);
      final symptoms = await trackingRepo.watchAllActiveSymptoms().first;
      final moods = await trackingRepo.watchAllActiveMoods().first;

      final report = PersonalizedInsightsEngine.analyze(
        periods: periods,
        symptoms: symptoms,
        moods: moods,
      );

      expect(report.hasSufficientData, isTrue);
      expect(report.recordedCycleCount, 3);
      expect(
        report.insights.any(
          (i) => i.observation
              .contains('You frequently experience headache before your period.'),
        ),
        isTrue,
      );
      expect(
        report.insights.any(
          (i) => i.observation.contains('period duration'),
        ),
        isTrue,
      );
      expect(
        report.insights.any(
          (i) => i.category == InsightCategory.mood,
        ),
        isTrue,
      );
    });
  });
}
