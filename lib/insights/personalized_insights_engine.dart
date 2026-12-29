import 'dart:math' as math;

import '../core/constants/app_constants.dart';
import '../core/utils/date_utils.dart';
import '../data/database/app_database.dart';
import '../data/models/period_with_days.dart';

enum InsightCategory {
  cycleLength,
  regularity,
  periodDuration,
  symptoms,
  mood,
  phasePattern,
}

class PersonalizedInsight {
  const PersonalizedInsight({
    required this.id,
    required this.category,
    required this.observation,
    required this.timeframe,
    required this.pattern,
    required this.supportingSummary,
    this.explanation,
  });

  final String id;
  final InsightCategory category;
  final String observation;
  final String timeframe;
  final String pattern;
  final String supportingSummary;
  final String? explanation;
}

class PersonalizedInsightsReport {
  const PersonalizedInsightsReport({
    required this.insights,
    required this.recordedCycleCount,
    required this.completedPeriodCount,
    required this.symptomLogCount,
    required this.moodLogCount,
  });

  final List<PersonalizedInsight> insights;
  final int recordedCycleCount;
  final int completedPeriodCount;
  final int symptomLogCount;
  final int moodLogCount;

  bool get hasSufficientData => insights.isNotEmpty;
}

/// Deterministic, non-diagnostic personalised insights engine derived strictly
/// from the user's voluntarily recorded menstrual, symptom, and mood history.
abstract final class PersonalizedInsightsEngine {
  static PersonalizedInsightsReport analyze({
    required List<PeriodWithDays> periods,
    required List<DailySymptom> symptoms,
    required List<MoodRecord> moods,
  }) {
    final sortedPeriods = [...periods]
      ..sort((a, b) => a.startDate.compareTo(b.startDate));

    final validIntervals = <int>[];
    for (var i = 1; i < sortedPeriods.length; i++) {
      final diff = FloraDateUtils.daysBetween(
        sortedPeriods[i - 1].startDate,
        sortedPeriods[i].startDate,
      );
      if (diff >= AppConstants.minPlausibleCycleDays &&
          diff <= AppConstants.maxPlausibleCycleDays) {
        validIntervals.add(diff);
      }
    }

    final completedDurations = sortedPeriods
        .where((p) => !p.isOngoing && p.endDate != null)
        .map((p) => FloraDateUtils.daysBetween(p.startDate, p.endDate!) + 1)
        .where((d) => d > 0)
        .toList();

    final insights = <PersonalizedInsight>[];

    // 1. Cycle length & variation insight (>= 2 valid intervals)
    if (validIntervals.length >= 2) {
      final avg =
          validIntervals.reduce((a, b) => a + b) / validIntervals.length;
      final minLen = validIntervals.reduce(math.min);
      final maxLen = validIntervals.reduce(math.max);
      final spread = maxLen - minLen;
      final timeframe = 'Across ${validIntervals.length} recorded cycles';

      if (validIntervals.length >= 4) {
        final split = validIntervals.length ~/ 2;
        final earlier = validIntervals.sublist(0, split);
        final recent = validIntervals.sublist(split);
        final earlierAvg = earlier.reduce((a, b) => a + b) / earlier.length;
        final recentAvg = recent.reduce((a, b) => a + b) / recent.length;
        final delta = recentAvg - earlierAvg;

        if (delta.abs() >= 3.0) {
          final direction = delta > 0 ? 'longer' : 'shorter';
          insights.add(
            PersonalizedInsight(
              id: 'cycle_length_change',
              category: InsightCategory.regularity,
              observation:
                  'Your average cycle length has changed compared with your previous records.',
              timeframe: timeframe,
              pattern:
                  'Recent cycles averaged ${recentAvg.toStringAsFixed(1)} days vs ${earlierAvg.toStringAsFixed(1)} days earlier ($direction by ~${delta.abs().toStringAsFixed(1)} days).',
              supportingSummary:
                  'Based on ${validIntervals.length} recorded cycles',
              explanation:
                  'Cycle lengths can naturally shift with stress, sleep, travel, or life changes. If a persistent shift concerns you, consider discussing your log with a healthcare professional.',
            ),
          );
        } else {
          insights.add(
            PersonalizedInsight(
              id: 'cycle_length_summary',
              category: InsightCategory.cycleLength,
              observation: spread <= 4
                  ? 'Your cycle length has stayed relatively consistent.'
                  : 'Your cycle length has varied across recent cycles.',
              timeframe: timeframe,
              pattern:
                  'Average ${avg.toStringAsFixed(1)} days (range $minLen–$maxLen days).',
              supportingSummary:
                  'Based on ${validIntervals.length} recorded cycles',
              explanation: spread <= 4
                  ? 'Small day-to-day differences are normal in natural menstrual cycles.'
                  : 'Because cycle lengths vary, Flora widens your estimated prediction window rather than relying on a fixed 28-day assumption.',
            ),
          );
        }
      } else {
        insights.add(
          PersonalizedInsight(
            id: 'cycle_length_summary',
            category: InsightCategory.cycleLength,
            observation: spread <= 4
                ? 'Your recorded cycles have followed a fairly steady rhythm.'
                : 'Your recorded cycle lengths show some natural variation.',
            timeframe: timeframe,
            pattern:
                'Average ${avg.toStringAsFixed(1)} days (range $minLen–$maxLen days).',
            supportingSummary:
                'Based on ${validIntervals.length} recorded cycles',
            explanation:
                'Logging additional cycles helps Flora refine your personal baseline.',
          ),
        );
      }
    }

    // 2. Period duration consistency / changes (>= 2 completed periods)
    if (completedDurations.length >= 2) {
      final avgDur = completedDurations.reduce((a, b) => a + b) /
          completedDurations.length;
      final minDur = completedDurations.reduce(math.min);
      final maxDur = completedDurations.reduce(math.max);
      final durSpread = maxDur - minDur;
      final timeframe =
          'Across ${completedDurations.length} completed periods';

      insights.add(
        PersonalizedInsight(
          id: 'period_duration',
          category: InsightCategory.periodDuration,
          observation: durSpread <= 2
              ? 'Your period duration has remained relatively consistent.'
              : 'Your period duration has varied across recorded periods.',
          timeframe: timeframe,
          pattern:
              'Average ${avgDur.toStringAsFixed(1)} days (range $minDur–$maxDur days).',
          supportingSummary:
              'Based on ${completedDurations.length} completed periods',
          explanation: durSpread <= 2
              ? 'Consistent bleeding length is a helpful personal baseline to track over time.'
              : 'Mild variation in bleeding length can happen from cycle to cycle.',
        ),
      );
    }

    // 3. Symptom patterns associated with cycle phases (pre-period vs menstrual)
    if (symptoms.length >= 2 && sortedPeriods.isNotEmpty) {
      final prePeriodCounts = <SymptomType, int>{};
      final menstrualCounts = <SymptomType, int>{};

      for (final s in symptoms) {
        final sDate = FloraDateUtils.tryParseIsoDate(s.date);
        if (sDate == null) continue;
        final type = SymptomType.fromKey(s.symptomType);

        var matchedMenstrual = false;
        var matchedPrePeriod = false;
        for (final p in sortedPeriods) {
          final pEnd = p.endDate ?? FloraDateUtils.today();
          if (FloraDateUtils.daysBetween(p.startDate, sDate) >= 0 &&
              FloraDateUtils.daysBetween(sDate, pEnd) >= 0) {
            matchedMenstrual = true;
            break;
          }
          final daysBefore = FloraDateUtils.daysBetween(sDate, p.startDate);
          if (daysBefore >= 1 && daysBefore <= 5) {
            matchedPrePeriod = true;
          }
        }
        if (matchedMenstrual) {
          menstrualCounts[type] = (menstrualCounts[type] ?? 0) + 1;
        } else if (matchedPrePeriod) {
          prePeriodCounts[type] = (prePeriodCounts[type] ?? 0) + 1;
        }
      }

      final topPrePeriod = _topEntry(prePeriodCounts, minCount: 2);
      if (topPrePeriod != null) {
        final label = topPrePeriod.key.label.toLowerCase();
        insights.add(
          PersonalizedInsight(
            id: 'phase_pre_period_${topPrePeriod.key.storageKey}',
            category: InsightCategory.phasePattern,
            observation: 'You frequently experience $label before your period.',
            timeframe: '1–5 days before period start',
            pattern:
                'Recorded ${topPrePeriod.value} times in the days leading up to menstruation.',
            supportingSummary:
                'Based on ${topPrePeriod.value} pre-period observations',
            explanation:
                'Noticing recurring pre-period symptoms can help you plan rest and self-care ahead of time.',
          ),
        );
      }

      final topMenstrual = _topEntry(menstrualCounts, minCount: 2);
      if (topMenstrual != null) {
        final label = topMenstrual.key.label.toLowerCase();
        insights.add(
          PersonalizedInsight(
            id: 'phase_menstrual_${topMenstrual.key.storageKey}',
            category: InsightCategory.phasePattern,
            observation:
                'You have recorded $label during several menstrual cycles.',
            timeframe: 'During recorded bleeding days',
            pattern:
                '${topMenstrual.key.label} logged ${topMenstrual.value} times while bleeding.',
            supportingSummary:
                'Based on ${topMenstrual.value} bleeding-day observations',
            explanation:
                'Keeping a log of symptom timing and severity is helpful if you ever share your history with a clinician.',
          ),
        );
      }
    }

    // 4. Overall frequently recorded symptoms (if not already covered by phase insight)
    if (symptoms.length >= 2) {
      final freq = <SymptomType, int>{};
      for (final s in symptoms) {
        final type = SymptomType.fromKey(s.symptomType);
        freq[type] = (freq[type] ?? 0) + 1;
      }
      final top = _topEntry(freq, minCount: 2);
      if (top != null &&
          !insights.any((i) => i.id.endsWith('_${top.key.storageKey}'))) {
        insights.add(
          PersonalizedInsight(
            id: 'frequent_symptom_${top.key.storageKey}',
            category: InsightCategory.symptoms,
            observation:
                '${top.key.label} is your most frequently recorded symptom.',
            timeframe: 'Across ${symptoms.length} symptom entries',
            pattern: 'Logged ${top.value} times in your history.',
            supportingSummary: 'Based on ${top.value} recorded observations',
            explanation:
                'Tracking when this symptom appears alongside your cycle can reveal helpful personal patterns.',
          ),
        );
      }
    }

    // 5. Recurring mood patterns (>= 2 occurrences of a mood)
    if (moods.length >= 2) {
      final moodFreq = <MoodType, int>{};
      for (final m in moods) {
        final type = MoodType.fromKey(m.mood);
        moodFreq[type] = (moodFreq[type] ?? 0) + 1;
      }
      final topMood = _topEntry(moodFreq, minCount: 2);
      if (topMood != null) {
        insights.add(
          PersonalizedInsight(
            id: 'recurring_mood_${topMood.key.storageKey}',
            category: InsightCategory.mood,
            observation:
                'Your most commonly logged mood is ${topMood.key.quickLogLabel.toLowerCase()}.',
            timeframe: 'Across ${moods.length} mood entries',
            pattern:
                '${topMood.key.quickLogLabel} recorded ${topMood.value} times.',
            supportingSummary: 'Based on ${topMood.value} mood observations',
            explanation:
                'Observing emotional patterns over time is for self-awareness and does not represent a clinical assessment.',
          ),
        );
      }
    }

    return PersonalizedInsightsReport(
      insights: insights,
      recordedCycleCount: validIntervals.length,
      completedPeriodCount: completedDurations.length,
      symptomLogCount: symptoms.length,
      moodLogCount: moods.length,
    );
  }

  static MapEntry<K, int>? _topEntry<K>(
    Map<K, int> counts, {
    required int minCount,
  }) {
    MapEntry<K, int>? best;
    for (final entry in counts.entries) {
      if (entry.value < minCount) continue;
      if (best == null || entry.value > best.value) {
        best = entry;
      }
    }
    return best;
  }
}
