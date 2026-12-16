import '../core/constants/app_constants.dart';
import '../core/utils/date_utils.dart';
import 'prediction_models.dart';

/// Processes raw menstrual period records into validated chronological periods,
/// cycle intervals, and completed bleeding durations.
abstract final class CycleCalculator {
  static HistoricalProcessingResult processHistory(
    List<MenstrualRecordInput> rawRecords,
  ) {
    final warnings = <String>[];
    var hasMajorConcerns = false;

    // 1. Exclude spotting-only records and invalid date spans.
    final eligible = <MenstrualRecordInput>[];
    for (final record in rawRecords) {
      if (record.isSpottingOnly) {
        continue;
      }
      final start = FloraDateUtils.dateOnly(record.startDate);
      final end = record.endDate != null
          ? FloraDateUtils.dateOnly(record.endDate!)
          : null;

      if (end != null && FloraDateUtils.daysBetween(start, end) < 0) {
        warnings.add(
          'Ignored period starting ${FloraDateUtils.toIsoDate(start)} with end date earlier than start date.',
        );
        hasMajorConcerns = true;
        continue;
      }

      eligible.add(
        MenstrualRecordInput(
          id: record.id,
          startDate: start,
          endDate: end,
          isSpottingOnly: false,
          isOngoing: record.isOngoing || end == null,
        ),
      );
    }

    // 2. Sort chronologically by start date.
    eligible.sort((a, b) => a.startDate.compareTo(b.startDate));

    // 3. Deduplicate identical start dates and detect overlapping spans.
    final confirmedPeriods = <MenstrualRecordInput>[];
    for (final candidate in eligible) {
      if (confirmedPeriods.isEmpty) {
        confirmedPeriods.add(candidate);
        continue;
      }

      final previous = confirmedPeriods.last;
      if (FloraDateUtils.isSameDay(previous.startDate, candidate.startDate)) {
        warnings.add(
          'Duplicate period start date detected on ${FloraDateUtils.toIsoDate(candidate.startDate)}.',
        );
        hasMajorConcerns = true;
        // Keep whichever has more complete endDate information.
        if (previous.endDate == null && candidate.endDate != null) {
          confirmedPeriods[confirmedPeriods.length - 1] = candidate;
        }
        continue;
      }

      if (previous.endDate != null &&
          FloraDateUtils.daysBetween(previous.endDate!, candidate.startDate) <=
              0) {
        warnings.add(
          'Overlapping period records found around ${FloraDateUtils.toIsoDate(candidate.startDate)}.',
        );
        hasMajorConcerns = true;
        continue;
      }

      confirmedPeriods.add(candidate);
    }

    // 4. Flag incomplete historical records (excluding the newest if currently ongoing).
    for (var i = 0; i < confirmedPeriods.length; i++) {
      final p = confirmedPeriods[i];
      final isNewest = i == confirmedPeriods.length - 1;
      if (p.endDate == null && !isNewest) {
        warnings.add(
          'Historical period starting ${FloraDateUtils.toIsoDate(p.startDate)} is missing an end date.',
        );
        hasMajorConcerns = true;
      }
    }

    // 5. Calculate cycle lengths between consecutive confirmed period starts.
    final allIntervals = <CycleInterval>[];
    final validIntervals = <CycleInterval>[];

    for (var i = 1; i < confirmedPeriods.length; i++) {
      final prev = confirmedPeriods[i - 1];
      final curr = confirmedPeriods[i];
      final lengthDays = FloraDateUtils.daysBetween(
        prev.startDate,
        curr.startDate,
      );

      var isValid = true;
      String? reason;

      if (lengthDays < AppConstants.minPlausibleCycleDays) {
        isValid = false;
        reason = 'Unusually short interval ($lengthDays days)';
        warnings.add(
          'Unusually short cycle interval ($lengthDays days) between ${FloraDateUtils.formatShort(prev.startDate)} and ${FloraDateUtils.formatShort(curr.startDate)}.',
        );
        hasMajorConcerns = true;
      } else if (lengthDays > AppConstants.maxPlausibleCycleDays) {
        isValid = false;
        reason =
            'Long gap ($lengthDays days) — a period may be unlogged in between';
        warnings.add(
          'Long gap of $lengthDays days between ${FloraDateUtils.formatShort(prev.startDate)} and ${FloraDateUtils.formatShort(curr.startDate)} may indicate missing history.',
        );
        hasMajorConcerns = true;
      }

      final interval = CycleInterval(
        previousPeriodId: prev.id,
        currentPeriodId: curr.id,
        previousStart: prev.startDate,
        currentStart: curr.startDate,
        lengthDays: lengthDays,
        isValid: isValid,
        flagReason: reason,
      );
      allIntervals.add(interval);
      if (isValid) {
        validIntervals.add(interval);
      }
    }

    // 6. Completed bleeding durations (most recent up to 6 used by prediction engine).
    final completedDurations = <int>[];
    for (final period in confirmedPeriods) {
      final duration = period.completedBleedingDuration;
      if (duration != null) {
        completedDurations.add(duration);
      }
    }

    return HistoricalProcessingResult(
      confirmedPeriods: confirmedPeriods,
      allIntervals: allIntervals,
      validIntervals: validIntervals,
      completedDurations: completedDurations,
      warnings: warnings,
      hasMajorDataQualityConcerns: hasMajorConcerns,
    );
  }
}
