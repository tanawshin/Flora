import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/flora_exceptions.dart';
import '../../core/utils/date_utils.dart';
import '../database/app_database.dart';
import '../models/period_with_days.dart';
import 'prediction_repository.dart';
import 'profile_repository.dart';

/// Repository managing menstrual episodes (Method A & Method B), daily bleeding
/// records, overlap/duplicate protection, reconciliation, and prediction updates.
class PeriodRepository {
  PeriodRepository(this._db, this._profileRepo, this._predictionRepo);

  final AppDatabase _db;
  final ProfileRepository _profileRepo;
  final PredictionRepository _predictionRepo;
  static const _uuid = Uuid();

  Stream<List<PeriodWithDays>> watchPeriodsWithDays() {
    final periodsStream = (_db.select(_db.menstrualPeriods)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.startDate)]))
        .watch();

    return periodsStream.asyncMap((periods) async {
      final days = await (_db.select(_db.dailyBleedingRecords)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.date)]))
          .get();

      final byPeriod = <String, List<DailyBleedingRecord>>{};
      for (final day in days) {
        final pid = day.periodId;
        if (pid != null) {
          byPeriod.putIfAbsent(pid, () => []).add(day);
        }
      }
      return periods
          .map((p) => PeriodWithDays(period: p, days: byPeriod[p.id] ?? []))
          .toList();
    });
  }

  Future<List<PeriodWithDays>> getAllPeriodsWithDays({
    bool ascending = false,
  }) async {
    final periods = await (_db.select(_db.menstrualPeriods)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([
            (t) => ascending
                ? OrderingTerm.asc(t.startDate)
                : OrderingTerm.desc(t.startDate),
          ]))
        .get();

    final days = await (_db.select(_db.dailyBleedingRecords)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.date)]))
        .get();

    final byPeriod = <String, List<DailyBleedingRecord>>{};
    for (final day in days) {
      final pid = day.periodId;
      if (pid != null) {
        byPeriod.putIfAbsent(pid, () => []).add(day);
      }
    }

    return periods
        .map((p) => PeriodWithDays(period: p, days: byPeriod[p.id] ?? []))
        .toList();
  }

  Stream<List<DailyBleedingRecord>> watchAllActiveDailyRecords() {
    return (_db.select(_db.dailyBleedingRecords)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.date)]))
        .watch();
  }

  Future<List<DailyBleedingRecord>> getAllActiveDailyRecords() {
    return (_db.select(_db.dailyBleedingRecords)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.date)]))
        .get();
  }

  /// METHOD A: Log a single day of bleeding or spotting.
  ///
  /// Consecutive actual bleeding days automatically attach to the same parent
  /// menstrual episode without duplicating periods or records.
  Future<void> logIndividualDay({
    required DateTime date,
    BleedingStatus bleedingStatus = BleedingStatus.actualBleeding,
    FlowIntensity? flowIntensity,
    BloodColor? bloodColor,
    bool updateBloodColor = false,
    String? notes,
    bool isOngoing = false,
    bool updateExisting = false,
    bool allowGapMerge = false,
    bool keepSeparateOnGap = false,
  }) async {
    final normalizedDate = FloraDateUtils.dateOnly(date);
    if (FloraDateUtils.isFutureDate(normalizedDate)) {
      throw const FutureDateNotAllowedException();
    }
    final dateStr = FloraDateUtils.toIsoDate(normalizedDate);
    final trimmedNotes = notes?.trim().isEmpty == true ? null : notes?.trim();

    await _db.transaction(() async {
      final now = DateTime.now().toUtc();
      final existingDay = await (_db.select(_db.dailyBleedingRecords)
            ..where((t) => t.date.equals(dateStr) & t.deletedAt.isNull())
            ..limit(1))
          .getSingleOrNull();

      if (existingDay != null) {
        if (!updateExisting) {
          throw DuplicateBleedingDayException(
            date: normalizedDate,
            existingRecordId: existingDay.id,
            existingPeriodId: existingDay.periodId,
            message:
                'A bleeding record already exists for ${FloraDateUtils.formatMedium(normalizedDate)}.',
          );
        }

        // Update existing daily record in place.
        if (bleedingStatus == BleedingStatus.spotting) {
          final oldPeriodId = existingDay.periodId;
          await (_db.update(_db.dailyBleedingRecords)
                ..where((t) => t.id.equals(existingDay.id)))
              .write(
            DailyBleedingRecordsCompanion(
              periodId: const Value(null),
              bleedingStatus: Value(BleedingStatus.spotting.storageKey),
              flowIntensity: Value(flowIntensity?.storageKey),
              bloodColor: updateBloodColor
                  ? Value(bloodColor?.storageKey)
                  : const Value.absent(),
              notes: Value(trimmedNotes),
              updatedAt: Value(now),
            ),
          );
          if (oldPeriodId != null) {
            await _reconcilePeriodFromDailyRecords(oldPeriodId, now);
          }
        } else {
          await (_db.update(_db.dailyBleedingRecords)
                ..where((t) => t.id.equals(existingDay.id)))
              .write(
            DailyBleedingRecordsCompanion(
              bleedingStatus: Value(BleedingStatus.actualBleeding.storageKey),
              flowIntensity: Value(flowIntensity?.storageKey),
              bloodColor: updateBloodColor
                  ? Value(bloodColor?.storageKey)
                  : const Value.absent(),
              notes: Value(trimmedNotes),
              updatedAt: Value(now),
            ),
          );
        }
        return;
      }

      // New spotting day: store separately without creating or extending a cycle.
      if (bleedingStatus == BleedingStatus.spotting) {
        await _db.into(_db.dailyBleedingRecords).insert(
              DailyBleedingRecordsCompanion.insert(
                id: _uuid.v4(),
                periodId: const Value(null),
                date: dateStr,
                flowIntensity: Value(flowIntensity?.storageKey),
                bleedingStatus: BleedingStatus.spotting.storageKey,
                bloodColor: Value(bloodColor?.storageKey),
                notes: Value(trimmedNotes),
                createdAt: now,
                updatedAt: now,
              ),
            );
        return;
      }

      // Actual menstrual bleeding day: inspect active periods for adjacency/bridging/gaps.
      final activePeriods = await getAllPeriodsWithDays(ascending: true);

      PeriodWithDays? leftAdjacent;
      PeriodWithDays? rightAdjacent;
      PeriodWithDays? coveringPeriod;

      for (final p in activePeriods) {
        final effectiveEnd = _effectivePeriodEndForAdjacency(p);
        final diffFromStart =
            FloraDateUtils.daysBetween(normalizedDate, p.startDate);
        final diffAfterEnd =
            FloraDateUtils.daysBetween(effectiveEnd, normalizedDate);

        // Inside an ongoing or completed period span (e.g., logging a missing middle day).
        if (FloraDateUtils.daysBetween(p.startDate, normalizedDate) >= 0 &&
            FloraDateUtils.daysBetween(normalizedDate, effectiveEnd) >= 0) {
          coveringPeriod = p;
          break;
        }

        if (diffFromStart == 1) {
          rightAdjacent = p;
        } else if (diffAfterEnd == 1) {
          leftAdjacent = p;
        }
      }

      if (coveringPeriod != null) {
        await _db.into(_db.dailyBleedingRecords).insert(
              DailyBleedingRecordsCompanion.insert(
                id: _uuid.v4(),
                periodId: Value(coveringPeriod.period.id),
                date: dateStr,
                flowIntensity: Value(flowIntensity?.storageKey),
                bleedingStatus: BleedingStatus.actualBleeding.storageKey,
                bloodColor: Value(bloodColor?.storageKey),
                notes: Value(trimmedNotes),
                createdAt: now,
                updatedAt: now,
              ),
            );
        await _reconcilePeriodFromDailyRecords(coveringPeriod.period.id, now);
        return;
      }

      // Bridges two adjacent periods (e.g., Oct 1-2 + Oct 3 + Oct 4-5 -> Oct 1-5).
      if (leftAdjacent != null && rightAdjacent != null) {
        final survivorId = leftAdjacent.period.id;
        final absorbedId = rightAdjacent.period.id;
        await _db.into(_db.dailyBleedingRecords).insert(
              DailyBleedingRecordsCompanion.insert(
                id: _uuid.v4(),
                periodId: Value(survivorId),
                date: dateStr,
                flowIntensity: Value(flowIntensity?.storageKey),
                bleedingStatus: BleedingStatus.actualBleeding.storageKey,
                bloodColor: Value(bloodColor?.storageKey),
                notes: Value(trimmedNotes),
                createdAt: now,
                updatedAt: now,
              ),
            );
        await (_db.update(_db.dailyBleedingRecords)
              ..where((t) => t.periodId.equals(absorbedId) & t.deletedAt.isNull()))
            .write(
          DailyBleedingRecordsCompanion(
            periodId: Value(survivorId),
            updatedAt: Value(now),
          ),
        );
        await (_db.update(_db.menstrualPeriods)
              ..where((t) => t.id.equals(absorbedId)))
            .write(
          MenstrualPeriodsCompanion(
            deletedAt: Value(now),
            updatedAt: Value(now),
          ),
        );
        await (_db.update(_db.menstrualPeriods)
              ..where((t) => t.id.equals(survivorId)))
            .write(
          MenstrualPeriodsCompanion(
            endDate: rightAdjacent.isOngoing
                ? const Value(null)
                : Value(rightAdjacent.period.endDate),
            isOngoing: Value(rightAdjacent.isOngoing),
            updatedAt: Value(now),
          ),
        );
        return;
      }

      // Immediately consecutive after an existing period (Method A or extending Method B).
      if (leftAdjacent != null) {
        await _db.into(_db.dailyBleedingRecords).insert(
              DailyBleedingRecordsCompanion.insert(
                id: _uuid.v4(),
                periodId: Value(leftAdjacent.period.id),
                date: dateStr,
                flowIntensity: Value(flowIntensity?.storageKey),
                bleedingStatus: BleedingStatus.actualBleeding.storageKey,
                bloodColor: Value(bloodColor?.storageKey),
                notes: Value(trimmedNotes),
                createdAt: now,
                updatedAt: now,
              ),
            );
        await (_db.update(_db.menstrualPeriods)
              ..where((t) => t.id.equals(leftAdjacent!.period.id)))
            .write(
          MenstrualPeriodsCompanion(
            endDate: leftAdjacent.isOngoing && isOngoing
                ? const Value(null)
                : Value(dateStr),
            isOngoing: Value(leftAdjacent.isOngoing && isOngoing),
            updatedAt: Value(now),
          ),
        );
        return;
      }

      // Immediately consecutive before an existing period.
      if (rightAdjacent != null) {
        await _db.into(_db.dailyBleedingRecords).insert(
              DailyBleedingRecordsCompanion.insert(
                id: _uuid.v4(),
                periodId: Value(rightAdjacent.period.id),
                date: dateStr,
                flowIntensity: Value(flowIntensity?.storageKey),
                bleedingStatus: BleedingStatus.actualBleeding.storageKey,
                bloodColor: Value(bloodColor?.storageKey),
                notes: Value(trimmedNotes),
                createdAt: now,
                updatedAt: now,
              ),
            );
        await (_db.update(_db.menstrualPeriods)
              ..where((t) => t.id.equals(rightAdjacent!.period.id)))
            .write(
          MenstrualPeriodsCompanion(
            startDate: Value(dateStr),
            updatedAt: Value(now),
          ),
        );
        return;
      }

      // Check for a small 1-2 day gap near an existing period (e.g., Oct 1-2 then Oct 4).
      PeriodWithDays? nearbyPeriod;
      int nearbyGap = 999;
      var nearbyIsBefore = false;

      for (final p in activePeriods) {
        final effectiveEnd = _effectivePeriodEndForAdjacency(p);
        final gapAfter = FloraDateUtils.daysBetween(effectiveEnd, normalizedDate) - 1;
        final gapBefore = FloraDateUtils.daysBetween(normalizedDate, p.startDate) - 1;

        if (gapAfter >= 1 && gapAfter <= 2 && gapAfter < nearbyGap) {
          nearbyGap = gapAfter;
          nearbyPeriod = p;
          nearbyIsBefore = false;
        } else if (gapBefore >= 1 && gapBefore <= 2 && gapBefore < nearbyGap) {
          nearbyGap = gapBefore;
          nearbyPeriod = p;
          nearbyIsBefore = true;
        }
      }

      if (nearbyPeriod != null) {
        if (!allowGapMerge && !keepSeparateOnGap) {
          throw GapNearPeriodException(
            date: normalizedDate,
            adjacentPeriodId: nearbyPeriod.period.id,
            gapDays: nearbyGap,
            message:
                'This date is $nearbyGap day(s) away from your period (${FloraDateUtils.formatRange(nearbyPeriod.startDate, nearbyPeriod.endDate)}). Keep separate or confirm a continuous range?',
          );
        }

        if (allowGapMerge) {
          final spanStart = nearbyIsBefore
              ? normalizedDate
              : FloraDateUtils.addDays(
                  _effectivePeriodEndForAdjacency(nearbyPeriod),
                  1,
                );
          final spanEnd = nearbyIsBefore
              ? FloraDateUtils.addDays(nearbyPeriod.startDate, -1)
              : normalizedDate;

          for (final d in FloraDateUtils.inclusiveRange(spanStart, spanEnd)) {
            final dIso = FloraDateUtils.toIsoDate(d);
            final existingForGap = await (_db.select(_db.dailyBleedingRecords)
                  ..where((t) => t.date.equals(dIso) & t.deletedAt.isNull())
                  ..limit(1))
                .getSingleOrNull();
            if (existingForGap == null) {
              await _db.into(_db.dailyBleedingRecords).insert(
                    DailyBleedingRecordsCompanion.insert(
                      id: _uuid.v4(),
                      periodId: Value(nearbyPeriod.period.id),
                      date: dIso,
                      flowIntensity: Value(
                        dIso == dateStr
                            ? flowIntensity?.storageKey
                            : nearbyPeriod.period.flowIntensity,
                      ),
                      bleedingStatus: BleedingStatus.actualBleeding.storageKey,
                      bloodColor: Value(
                        dIso == dateStr ? bloodColor?.storageKey : null,
                      ),
                      notes: Value(dIso == dateStr ? trimmedNotes : null),
                      createdAt: now,
                      updatedAt: now,
                    ),
                  );
            }
          }

          final newStart = nearbyIsBefore ? dateStr : nearbyPeriod.period.startDate;
          final newEnd = nearbyIsBefore
              ? nearbyPeriod.period.endDate
              : (nearbyPeriod.isOngoing && isOngoing ? null : dateStr);

          await (_db.update(_db.menstrualPeriods)
                ..where((t) => t.id.equals(nearbyPeriod!.period.id)))
              .write(
            MenstrualPeriodsCompanion(
              startDate: Value(newStart),
              endDate: Value(newEnd),
              isOngoing: Value(newEnd == null),
              updatedAt: Value(now),
            ),
          );
          return;
        }
      }

      // Create a new menstrual episode for this individual day (no invented gap days).
      final newPeriodId = _uuid.v4();
      await _db.into(_db.menstrualPeriods).insert(
            MenstrualPeriodsCompanion.insert(
              id: newPeriodId,
              startDate: dateStr,
              endDate: Value(isOngoing ? null : dateStr),
              flowIntensity: Value(flowIntensity?.storageKey),
              notes: Value(trimmedNotes),
              entryMethod: EntryMethod.individual.storageKey,
              isOngoing: Value(isOngoing),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await _db.into(_db.dailyBleedingRecords).insert(
            DailyBleedingRecordsCompanion.insert(
              id: _uuid.v4(),
              periodId: Value(newPeriodId),
              date: dateStr,
              flowIntensity: Value(flowIntensity?.storageKey),
              bleedingStatus: BleedingStatus.actualBleeding.storageKey,
              bloodColor: Value(bloodColor?.storageKey),
              notes: Value(trimmedNotes),
              createdAt: now,
              updatedAt: now,
            ),
          );
    });

    await _profileRepo.bumpLocalRevision();
    await _predictionRepo.recalculateAndSave();
  }

  /// METHOD B: Log a menstrual period using a start date and optional end date.
  ///
  /// Automatically generates daily bleeding records for every calendar day in the
  /// inclusive range, all linked to the same parent period ID.
  Future<String> logDateRange({
    required DateTime startDate,
    DateTime? endDate,
    FlowIntensity? flowIntensity,
    BloodColor? bloodColor,
    String? notes,
    bool isOngoing = false,
  }) async {
    final start = FloraDateUtils.dateOnly(startDate);
    final end = (isOngoing || endDate == null)
        ? null
        : FloraDateUtils.dateOnly(endDate);

    if (FloraDateUtils.isFutureDate(start) ||
        (end != null && FloraDateUtils.isFutureDate(end))) {
      throw const FutureDateNotAllowedException();
    }

    if (end != null && FloraDateUtils.daysBetween(start, end) < 0) {
      throw const InvalidDateRangeException(
        'End date cannot be earlier than start date.',
      );
    }

    final overlaps = await findOverlappingPeriods(
      startDate: start,
      endDate: end,
    );
    if (overlaps.isNotEmpty) {
      throw PeriodOverlapException(
        overlappingPeriodIds: overlaps.map((e) => e.period.id).toList(),
        proposedStart: start,
        proposedEnd: end,
        message:
            'This date range overlaps with ${overlaps.length} existing period record(s).',
      );
    }

    final periodId = _uuid.v4();
    final trimmedNotes = notes?.trim().isEmpty == true ? null : notes?.trim();

    await _db.transaction(() async {
      final now = DateTime.now().toUtc();
      await _db.into(_db.menstrualPeriods).insert(
            MenstrualPeriodsCompanion.insert(
              id: periodId,
              startDate: FloraDateUtils.toIsoDate(start),
              endDate: Value(end != null ? FloraDateUtils.toIsoDate(end) : null),
              flowIntensity: Value(flowIntensity?.storageKey),
              notes: Value(trimmedNotes),
              entryMethod: EntryMethod.dateRange.storageKey,
              isOngoing: Value(isOngoing || end == null),
              createdAt: now,
              updatedAt: now,
            ),
          );

      final daysToGenerate = end != null
          ? FloraDateUtils.inclusiveRange(start, end)
          : <DateTime>[start];

      for (final day in daysToGenerate) {
        final dayIso = FloraDateUtils.toIsoDate(day);
        // If standalone spotting existed on this date, convert/attach without duplicating.
        final existing = await (_db.select(_db.dailyBleedingRecords)
              ..where((t) => t.date.equals(dayIso) & t.deletedAt.isNull())
              ..limit(1))
            .getSingleOrNull();

        if (existing != null) {
          await (_db.update(_db.dailyBleedingRecords)
                ..where((t) => t.id.equals(existing.id)))
              .write(
            DailyBleedingRecordsCompanion(
              periodId: Value(periodId),
              bleedingStatus: Value(BleedingStatus.actualBleeding.storageKey),
              flowIntensity: Value(flowIntensity?.storageKey),
              bloodColor: bloodColor != null
                  ? Value(bloodColor.storageKey)
                  : const Value.absent(),
              updatedAt: Value(now),
            ),
          );
        } else {
          await _db.into(_db.dailyBleedingRecords).insert(
                DailyBleedingRecordsCompanion.insert(
                  id: _uuid.v4(),
                  periodId: Value(periodId),
                  date: dayIso,
                  flowIntensity: Value(flowIntensity?.storageKey),
                  bleedingStatus: BleedingStatus.actualBleeding.storageKey,
                  bloodColor: Value(bloodColor?.storageKey),
                  notes: Value(day == start ? trimmedNotes : null),
                  createdAt: now,
                  updatedAt: now,
                ),
              );
        }
      }
    });

    await _profileRepo.bumpLocalRevision();
    await _predictionRepo.recalculateAndSave();
    return periodId;
  }

  /// Merges overlapping existing periods with a newly proposed range into a single
  /// continuous menstrual episode without duplicating child daily records.
  Future<String> mergeWithOverlappingPeriods({
    required List<String> overlappingPeriodIds,
    required DateTime startDate,
    DateTime? endDate,
    FlowIntensity? flowIntensity,
    BloodColor? defaultBloodColor,
    String? notes,
    bool isOngoing = false,
  }) async {
    final start = FloraDateUtils.dateOnly(startDate);
    final end = (isOngoing || endDate == null)
        ? null
        : FloraDateUtils.dateOnly(endDate);

    if (end != null && FloraDateUtils.daysBetween(start, end) < 0) {
      throw const InvalidDateRangeException(
        'End date cannot be earlier than start date.',
      );
    }

    late String survivorId;

    await _db.transaction(() async {
      final now = DateTime.now().toUtc();
      final existing = await (_db.select(_db.menstrualPeriods)
            ..where(
              (t) =>
                  t.id.isIn(overlappingPeriodIds) & t.deletedAt.isNull(),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.startDate)]))
          .get();

      if (existing.isEmpty) {
        survivorId = _uuid.v4();
        await _db.into(_db.menstrualPeriods).insert(
              MenstrualPeriodsCompanion.insert(
                id: survivorId,
                startDate: FloraDateUtils.toIsoDate(start),
                endDate: Value(
                  end != null ? FloraDateUtils.toIsoDate(end) : null,
                ),
                flowIntensity: Value(flowIntensity?.storageKey),
                notes: Value(notes),
                entryMethod: EntryMethod.dateRange.storageKey,
                isOngoing: Value(isOngoing || end == null),
                createdAt: now,
                updatedAt: now,
              ),
            );
      } else {
        survivorId = existing.first.id;
        var mergedStart = start;
        DateTime? mergedEnd = end;
        var mergedOngoing = isOngoing || end == null;

        for (final p in existing) {
          final pStart = FloraDateUtils.parseIsoDate(p.startDate);
          if (FloraDateUtils.daysBetween(pStart, mergedStart) > 0) {
            mergedStart = pStart;
          }
          if (p.endDate == null || p.isOngoing) {
            mergedOngoing = mergedOngoing && end == null;
          } else if (mergedEnd != null) {
            final pEnd = FloraDateUtils.parseIsoDate(p.endDate!);
            if (FloraDateUtils.daysBetween(mergedEnd, pEnd) > 0) {
              mergedEnd = pEnd;
            }
          }
        }

        final secondaryIds =
            existing.skip(1).map((e) => e.id).toList();
        if (secondaryIds.isNotEmpty) {
          await (_db.update(_db.dailyBleedingRecords)
                ..where(
                  (t) =>
                      t.periodId.isIn(secondaryIds) & t.deletedAt.isNull(),
                ))
              .write(
            DailyBleedingRecordsCompanion(
              periodId: Value(survivorId),
              updatedAt: Value(now),
            ),
          );
          await (_db.update(_db.menstrualPeriods)
                ..where((t) => t.id.isIn(secondaryIds)))
              .write(
            MenstrualPeriodsCompanion(
              deletedAt: Value(now),
              updatedAt: Value(now),
            ),
          );
        }

        await (_db.update(_db.menstrualPeriods)
              ..where((t) => t.id.equals(survivorId)))
            .write(
          MenstrualPeriodsCompanion(
            startDate: Value(FloraDateUtils.toIsoDate(mergedStart)),
            endDate: Value(
              mergedOngoing || mergedEnd == null
                  ? null
                  : FloraDateUtils.toIsoDate(mergedEnd),
            ),
            isOngoing: Value(mergedOngoing || mergedEnd == null),
            flowIntensity: flowIntensity != null
                ? Value(flowIntensity.storageKey)
                : const Value.absent(),
            notes: notes != null ? Value(notes) : const Value.absent(),
            updatedAt: Value(now),
          ),
        );

        await _syncDailyRecordsForRange(
          periodId: survivorId,
          start: mergedStart,
          end: mergedOngoing ? null : mergedEnd,
          defaultFlow: flowIntensity,
          defaultBloodColor: defaultBloodColor,
          now: now,
        );
      }
    });

    await _profileRepo.bumpLocalRevision();
    await _predictionRepo.recalculateAndSave();
    return survivorId;
  }

  /// Edits an existing menstrual period and reconciles its child daily records.
  ///
  /// When [updateBloodColors] is true, [defaultBloodColor] is applied to daily
  /// records within the range only when [overwriteExistingBloodColors] is true
  /// or a day currently has no recorded colour.
  Future<void> updatePeriod({
    required String periodId,
    required DateTime startDate,
    DateTime? endDate,
    FlowIntensity? flowIntensity,
    BloodColor? defaultBloodColor,
    bool updateBloodColors = false,
    bool overwriteExistingBloodColors = false,
    String? notes,
    bool isOngoing = false,
  }) async {
    final start = FloraDateUtils.dateOnly(startDate);
    final end = (isOngoing || endDate == null)
        ? null
        : FloraDateUtils.dateOnly(endDate);

    if (FloraDateUtils.isFutureDate(start) ||
        (end != null && FloraDateUtils.isFutureDate(end))) {
      throw const FutureDateNotAllowedException();
    }

    if (end != null && FloraDateUtils.daysBetween(start, end) < 0) {
      throw const InvalidDateRangeException(
        'End date cannot be earlier than start date.',
      );
    }

    final overlaps = await findOverlappingPeriods(
      startDate: start,
      endDate: end,
      excludePeriodId: periodId,
    );
    if (overlaps.isNotEmpty) {
      throw PeriodOverlapException(
        overlappingPeriodIds: overlaps.map((e) => e.period.id).toList(),
        proposedStart: start,
        proposedEnd: end,
        message: 'Updated dates overlap another existing period.',
      );
    }

    await _db.transaction(() async {
      final now = DateTime.now().toUtc();
      await (_db.update(_db.menstrualPeriods)
            ..where((t) => t.id.equals(periodId)))
          .write(
        MenstrualPeriodsCompanion(
          startDate: Value(FloraDateUtils.toIsoDate(start)),
          endDate: Value(end != null ? FloraDateUtils.toIsoDate(end) : null),
          flowIntensity: Value(flowIntensity?.storageKey),
          notes: Value(notes?.trim().isEmpty == true ? null : notes?.trim()),
          isOngoing: Value(isOngoing || end == null),
          updatedAt: Value(now),
        ),
      );

      await _syncDailyRecordsForRange(
        periodId: periodId,
        start: start,
        end: end,
        defaultFlow: flowIntensity,
        defaultBloodColor: defaultBloodColor,
        now: now,
      );

      if (updateBloodColors) {
        final days = await (_db.select(_db.dailyBleedingRecords)
              ..where((t) => t.periodId.equals(periodId) & t.deletedAt.isNull()))
            .get();
        for (final day in days) {
          if (overwriteExistingBloodColors || day.bloodColor == null) {
            await (_db.update(_db.dailyBleedingRecords)
                  ..where((t) => t.id.equals(day.id)))
                .write(
              DailyBleedingRecordsCompanion(
                bloodColor: Value(defaultBloodColor?.storageKey),
                updatedAt: Value(now),
              ),
            );
          }
        }
      }
    });

    await _profileRepo.bumpLocalRevision();
    await _predictionRepo.recalculateAndSave();
  }

  /// Updates fields on a single daily bleeding or spotting record without
  /// overwriting unrelated properties or touching other days.
  Future<void> updateDailyRecordDetails({
    required String recordId,
    FlowIntensity? flowIntensity,
    bool clearFlowIntensity = false,
    BloodColor? bloodColor,
    bool clearBloodColor = false,
    String? notes,
    bool updateNotes = false,
  }) async {
    await _db.transaction(() async {
      final now = DateTime.now().toUtc();
      final trimmedNotes = notes?.trim();
      await (_db.update(_db.dailyBleedingRecords)
            ..where((t) => t.id.equals(recordId) & t.deletedAt.isNull()))
          .write(
        DailyBleedingRecordsCompanion(
          flowIntensity: clearFlowIntensity
              ? const Value(null)
              : (flowIntensity != null
                  ? Value(flowIntensity.storageKey)
                  : const Value.absent()),
          bloodColor: clearBloodColor
              ? const Value(null)
              : (bloodColor != null
                  ? Value(bloodColor.storageKey)
                  : const Value.absent()),
          notes: updateNotes
              ? Value(
                  (trimmedNotes == null || trimmedNotes.isEmpty)
                      ? null
                      : trimmedNotes,
                )
              : const Value.absent(),
          updatedAt: Value(now),
        ),
      );
    });

    await _profileRepo.bumpLocalRevision();
  }

  /// Soft-deletes an entire menstrual episode and all of its child daily records.
  Future<void> deletePeriod(String periodId) async {
    await _db.transaction(() async {
      final now = DateTime.now().toUtc();
      await (_db.update(_db.dailyBleedingRecords)
            ..where((t) => t.periodId.equals(periodId) & t.deletedAt.isNull()))
          .write(
        DailyBleedingRecordsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
        ),
      );
      await (_db.update(_db.menstrualPeriods)
            ..where((t) => t.id.equals(periodId)))
          .write(
        MenstrualPeriodsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
        ),
      );
    });

    await _profileRepo.bumpLocalRevision();
    await _predictionRepo.recalculateAndSave();
  }

  /// Soft-deletes a single daily bleeding or spotting record and reconciles
  /// the parent period's start/end dates if necessary.
  Future<void> deleteDailyRecord(String recordId) async {
    await _db.transaction(() async {
      final now = DateTime.now().toUtc();
      final record = await (_db.select(_db.dailyBleedingRecords)
            ..where((t) => t.id.equals(recordId))
            ..limit(1))
          .getSingleOrNull();
      if (record == null) return;

      await (_db.update(_db.dailyBleedingRecords)
            ..where((t) => t.id.equals(recordId)))
          .write(
        DailyBleedingRecordsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
        ),
      );

      if (record.periodId != null) {
        await _reconcilePeriodFromDailyRecords(record.periodId!, now);
      }
    });

    await _profileRepo.bumpLocalRevision();
    await _predictionRepo.recalculateAndSave();
  }

  Future<List<PeriodWithDays>> findOverlappingPeriods({
    required DateTime startDate,
    DateTime? endDate,
    String? excludePeriodId,
  }) async {
    final start = FloraDateUtils.dateOnly(startDate);
    final proposedEnd = endDate != null
        ? FloraDateUtils.dateOnly(endDate)
        : FloraDateUtils.addDays(start, 6);

    final periods = await getAllPeriodsWithDays(ascending: true);
    final matches = <PeriodWithDays>[];

    for (final p in periods) {
      if (excludePeriodId != null && p.period.id == excludePeriodId) continue;
      final pStart = p.startDate;
      final pEnd = p.endDate ?? _effectivePeriodEndForAdjacency(p);
      final overlaps =
          FloraDateUtils.daysBetween(pStart, proposedEnd) >= 0 &&
              FloraDateUtils.daysBetween(start, pEnd) >= 0;
      if (overlaps) {
        matches.add(p);
      }
    }
    return matches;
  }

  DateTime _effectivePeriodEndForAdjacency(PeriodWithDays p) {
    if (p.endDate != null) return p.endDate!;
    if (p.days.isEmpty) return p.startDate;
    final activeDates = p.days
        .where(
          (d) =>
              d.deletedAt == null &&
              d.bleedingStatus == BleedingStatus.actualBleeding.storageKey,
        )
        .map((d) => FloraDateUtils.parseIsoDate(d.date))
        .toList()
      ..sort();
    return activeDates.isEmpty ? p.startDate : activeDates.last;
  }

  Future<void> _reconcilePeriodFromDailyRecords(
    String periodId,
    DateTime now,
  ) async {
    final period = await (_db.select(_db.menstrualPeriods)
          ..where((t) => t.id.equals(periodId))
          ..limit(1))
        .getSingleOrNull();
    if (period == null || period.deletedAt != null) return;

    final remaining = await (_db.select(_db.dailyBleedingRecords)
          ..where(
            (t) =>
                t.periodId.equals(periodId) &
                t.deletedAt.isNull() &
                t.bleedingStatus.equals(BleedingStatus.actualBleeding.storageKey),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.date)]))
        .get();

    if (remaining.isEmpty) {
      await (_db.update(_db.menstrualPeriods)
            ..where((t) => t.id.equals(periodId)))
          .write(
        MenstrualPeriodsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
        ),
      );
      return;
    }

    await (_db.update(_db.menstrualPeriods)
          ..where((t) => t.id.equals(periodId)))
        .write(
      MenstrualPeriodsCompanion(
        startDate: Value(remaining.first.date),
        endDate: period.isOngoing
            ? const Value(null)
            : Value(remaining.last.date),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> _syncDailyRecordsForRange({
    required String periodId,
    required DateTime start,
    required DateTime? end,
    required FlowIntensity? defaultFlow,
    BloodColor? defaultBloodColor,
    required DateTime now,
  }) async {
    final targetDates = end != null
        ? FloraDateUtils.inclusiveRange(start, end)
            .map(FloraDateUtils.toIsoDate)
            .toSet()
        : <String>{FloraDateUtils.toIsoDate(start)};

    final currentDays = await (_db.select(_db.dailyBleedingRecords)
          ..where((t) => t.periodId.equals(periodId) & t.deletedAt.isNull()))
        .get();

    final seenDates = <String>{};
    for (final day in currentDays) {
      if (!targetDates.contains(day.date) || seenDates.contains(day.date)) {
        // Remove days outside range or duplicate child rows.
        await (_db.update(_db.dailyBleedingRecords)
              ..where((t) => t.id.equals(day.id)))
            .write(
          DailyBleedingRecordsCompanion(
            deletedAt: Value(now),
            updatedAt: Value(now),
          ),
        );
      } else {
        seenDates.add(day.date);
      }
    }

    for (final isoDate in targetDates) {
      if (seenDates.contains(isoDate)) continue;
      // Check if an active record exists on this date (e.g., spotting or from merged period).
      final existing = await (_db.select(_db.dailyBleedingRecords)
            ..where((t) => t.date.equals(isoDate) & t.deletedAt.isNull())
            ..limit(1))
          .getSingleOrNull();
      if (existing != null) {
        await (_db.update(_db.dailyBleedingRecords)
              ..where((t) => t.id.equals(existing.id)))
            .write(
          DailyBleedingRecordsCompanion(
            periodId: Value(periodId),
            bleedingStatus: Value(BleedingStatus.actualBleeding.storageKey),
            updatedAt: Value(now),
          ),
        );
      } else {
        await _db.into(_db.dailyBleedingRecords).insert(
              DailyBleedingRecordsCompanion.insert(
                id: _uuid.v4(),
                periodId: Value(periodId),
                date: isoDate,
                flowIntensity: Value(defaultFlow?.storageKey),
                bleedingStatus: BleedingStatus.actualBleeding.storageKey,
                bloodColor: Value(defaultBloodColor?.storageKey),
                createdAt: now,
                updatedAt: now,
              ),
            );
      }
    }
  }
}
