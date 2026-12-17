import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../../prediction/prediction_models.dart';
import '../database/app_database.dart';

class PeriodWithDays {
  const PeriodWithDays({
    required this.period,
    required this.days,
  });

  final MenstrualPeriod period;
  final List<DailyBleedingRecord> days;

  DateTime get startDate => FloraDateUtils.parseIsoDate(period.startDate);

  DateTime? get endDate => FloraDateUtils.tryParseIsoDate(period.endDate);

  bool get isOngoing => period.isOngoing || period.endDate == null;

  EntryMethod get entryMethod => EntryMethod.fromKey(period.entryMethod);

  FlowIntensity? get flowIntensity =>
      FlowIntensity.fromKey(period.flowIntensity);

  /// Completed bleeding duration in days, or null if ongoing / unconfirmed.
  int? get completedBleedingDurationDays {
    if (isOngoing || endDate == null) return null;
    final daysCount = FloraDateUtils.daysBetween(startDate, endDate!) + 1;
    return daysCount > 0 ? daysCount : null;
  }

  /// Actual confirmed bleeding day count recorded in daily_bleeding_records.
  int get loggedBleedingDayCount => days
      .where(
        (d) =>
            d.deletedAt == null &&
            d.bleedingStatus == BleedingStatus.actualBleeding.storageKey,
      )
      .length;

  /// Active daily bleeding records ordered chronologically.
  List<DailyBleedingRecord> get activeDaysSorted {
    final active = days.where((d) => d.deletedAt == null).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return active;
  }

  /// Recorded blood colours among active daily records (excluding unset days).
  Set<BloodColor> get distinctBloodColors => activeDaysSorted
      .map((d) => BloodColor.fromKey(d.bloodColor))
      .whereType<BloodColor>()
      .toSet();

  MenstrualRecordInput toPredictionInput() {
    return MenstrualRecordInput(
      id: period.id,
      startDate: startDate,
      endDate: endDate,
      isOngoing: isOngoing,
      isSpottingOnly: false,
    );
  }
}
