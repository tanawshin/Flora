import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/flora_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../data/database/app_database.dart';
import '../../fertility/fertility_models.dart';
import '../../fertility/fertility_theme_config.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/blood_color_picker.dart';
import '../../shared/widgets/flora_card.dart';
import '../../shared/widgets/legacy_material_bridge.dart';
import '../symptom_tracking/symptom_mood_screen.dart';
import 'widgets/calendar_quick_log_sheet.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _focusedDay = FloraDateUtils.today();
  DateTime _selectedDay = FloraDateUtils.today();

  @override
  Widget build(BuildContext context) {
    final dailyRecords =
        ref.watch(allDailyBleedingProvider).asData?.value ?? const [];
    final symptoms = ref.watch(allSymptomsProvider).asData?.value ?? const [];
    final moods = ref.watch(allMoodsProvider).asData?.value ?? const [];
    final notes = ref.watch(allNotesProvider).asData?.value ?? const [];
    final prediction = ref.watch(currentPredictionProvider);
    final fertilityEstimate = ref.watch(currentFertilityEstimateProvider);
    final fertilityObs =
        ref.watch(fertilityObservationsProvider).asData?.value ?? const [];

    final actualDates = <String, DailyBleedingRecord>{};
    final spottingDates = <String, DailyBleedingRecord>{};
    for (final rec in dailyRecords) {
      if (rec.bleedingStatus == BleedingStatus.spotting.storageKey) {
        spottingDates[rec.date] = rec;
      } else {
        actualDates[rec.date] = rec;
      }
    }

    final symptomDates = symptoms.map((s) => s.date).toSet();
    final moodDates = moods.map((m) => m.date).toSet();
    final fertilityObsByIso = <String, FertilityObservationModel>{
      for (final obs in fertilityObs) obs.isoDate: obs,
    };

    // Predicted upcoming period span.
    final predictedDates = <String>{};
    if (!prediction.insufficientData &&
        prediction.predictedNextPeriodDate != null) {
      final predStart = prediction.predictedNextPeriodDate!;
      final predLen = prediction.predictedBleedingDuration ?? 5;
      for (var i = 0; i < predLen; i++) {
        predictedDates.add(
          FloraDateUtils.toIsoDate(FloraDateUtils.addDays(predStart, i)),
        );
      }
    }

    // Separate estimated fertile window, follicular/luteal phases & ovulation
    // dates (informational Peach & Terracotta calendar treatments).
    final fertileDates = <String>{};
    final follicularDates = <String>{};
    final lutealDates = <String>{};
    if (!fertilityEstimate.insufficientData) {
      if (fertilityEstimate.fertileWindowStart != null &&
          fertilityEstimate.fertileWindowEnd != null) {
        var cursor = fertilityEstimate.fertileWindowStart!;
        final end = fertilityEstimate.fertileWindowEnd!;
        while (!cursor.isAfter(end)) {
          fertileDates.add(FloraDateUtils.toIsoDate(cursor));
          cursor = FloraDateUtils.addDays(cursor, 1);
        }
      }
      if (fertilityEstimate.follicularPhaseStart != null &&
          fertilityEstimate.follicularPhaseEnd != null) {
        var cursor = fertilityEstimate.follicularPhaseStart!;
        final end = fertilityEstimate.follicularPhaseEnd!;
        while (!cursor.isAfter(end)) {
          follicularDates.add(FloraDateUtils.toIsoDate(cursor));
          cursor = FloraDateUtils.addDays(cursor, 1);
        }
      }
      if (fertilityEstimate.lutealPhaseStart != null &&
          fertilityEstimate.lutealPhaseEnd != null) {
        var cursor = fertilityEstimate.lutealPhaseStart!;
        final end = fertilityEstimate.lutealPhaseEnd!;
        while (!cursor.isAfter(end)) {
          lutealDates.add(FloraDateUtils.toIsoDate(cursor));
          cursor = FloraDateUtils.addDays(cursor, 1);
        }
      }
    }
    final estimatedOvulationIso = fertilityEstimate.estimatedOvulationDate != null
        ? FloraDateUtils.toIsoDate(fertilityEstimate.estimatedOvulationDate!)
        : null;
    final retrospectiveOvulationIso =
        fertilityEstimate.retrospectivePossibleOvulationDate != null
            ? FloraDateUtils.toIsoDate(
                fertilityEstimate.retrospectivePossibleOvulationDate!,
              )
            : null;

    final selectedIso = FloraDateUtils.toIsoDate(_selectedDay);
    final selectedActual = actualDates[selectedIso];
    final selectedSpotting = spottingDates[selectedIso];
    final selectedSymptoms =
        symptoms.where((s) => s.date == selectedIso).toList();
    final selectedMoods = moods.where((m) => m.date == selectedIso).toList();
    final selectedNotes = notes.where((n) => n.date == selectedIso).toList();
    final isSelectedPredicted = predictedDates.contains(selectedIso);
    final isSelectedFertile = fertileDates.contains(selectedIso);
    final isSelectedFollicular = follicularDates.contains(selectedIso);
    final isSelectedLuteal = lutealDates.contains(selectedIso);
    final isSelectedEstimatedOvulation = selectedIso == estimatedOvulationIso;
    final isSelectedRetrospectiveOvulation =
        selectedIso == retrospectiveOvulationIso;
    final selectedFertilityObs = fertilityObsByIso[selectedIso];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cycle Calendar'),
        actions: [
          PopupMenuButton<EntryMethod>(
            icon: const Icon(Icons.add_circle_outline_rounded),
            tooltip: 'Log Period',
            onSelected: (method) {
              context.go('/log', extra: {
                'date': _selectedDay,
                'mode': method,
              });
            },
            itemBuilder: (ctx) => const [
              PopupMenuItem(
                value: EntryMethod.individual,
                child: ListTile(
                  leading: Icon(Icons.today_outlined),
                  title: Text('Log Individual Days'),
                ),
              ),
              PopupMenuItem(
                value: EntryMethod.dateRange,
                child: ListTile(
                  leading: Icon(Icons.date_range_outlined),
                  title: Text('Enter Date Range'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          FloraCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                LegacyMaterialBridge(
                  child: TableCalendar<void>(
                    firstDay: DateTime(2015, 1, 1),
                    lastDay: DateTime(2035, 12, 31),
                    focusedDay: _focusedDay,
                    availableGestures: AvailableGestures.horizontalSwipe,
                    availableCalendarFormats: const {
                      CalendarFormat.month: 'Month',
                    },
                    selectedDayPredicate: (day) =>
                        FloraDateUtils.isSameDay(day, _selectedDay),
                    onDaySelected: (selected, focused) {
                      final normalized = FloraDateUtils.dateOnly(selected);
                      setState(() {
                        _selectedDay = normalized;
                        _focusedDay = focused;
                      });
                      if (FloraDateUtils.isFutureDate(normalized)) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            const SnackBar(
                              content: Text(
                                'You can only record information for today or previous dates.',
                              ),
                            ),
                          );
                      } else {
                        showCalendarQuickLogSheet(context, date: normalized);
                      }
                    },
                    onPageChanged: (focused) => _focusedDay = focused,
                    headerStyle: const HeaderStyle(
                      formatButtonVisible: false,
                      titleCentered: true,
                    ),
                    daysOfWeekHeight: 30,
                    rowHeight: 54,
                    calendarBuilders: CalendarBuilders(
                      dowBuilder: (ctx, day) {
                        final isDark =
                            Theme.of(ctx).brightness == Brightness.dark;
                        final label = DateFormat.E().format(day);
                        return Center(
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.15,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? FloraColors.eveningSecondaryText
                                  : FloraColors.secondaryText,
                            ),
                          ),
                        );
                      },
                      prioritizedBuilder: (ctx, day, focusedDay) {
                        final iso = FloraDateUtils.toIsoDate(day);
                        final rec = actualDates[iso] ?? spottingDates[iso];
                        final isOutside = day.month != focusedDay.month;
                        final isToday = FloraDateUtils.isSameDay(
                          day,
                          FloraDateUtils.today(),
                        );
                        final isSelected = FloraDateUtils.isSameDay(
                          day,
                          _selectedDay,
                        );
                          final obs = fertilityObsByIso[iso];
                          return _buildDayCell(
                            ctx,
                            day: day,
                            isToday: isToday,
                            isSelected: isSelected,
                            isOutside: isOutside,
                            isActual: actualDates.containsKey(iso),
                            isPredicted: predictedDates.contains(iso),
                            isSpotting: spottingDates.containsKey(iso),
                            isFertileWindow: fertileDates.contains(iso),
                            isFollicularPhase: follicularDates.contains(iso),
                            isLutealPhase: lutealDates.contains(iso),
                            isEstimatedOvulation: iso == estimatedOvulationIso,
                            isRetrospectiveOvulation:
                                iso == retrospectiveOvulationIso,
                            hasBbtObs: obs?.bbtValue != null,
                            hasMucusObs: obs?.cervicalMucus != null,
                            lhTestResult: obs?.ovulationTestResult,
                            bloodColor: BloodColor.fromKey(rec?.bloodColor),
                            hasIndicator: symptomDates.contains(iso) ||
                                moodDates.contains(iso),
                          );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Builder(
                  builder: (ctx) {
                    final isDark = Theme.of(ctx).brightness == Brightness.dark;
                    return Wrap(
                      spacing: 14,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        const _LegendItem(
                          color: FloraColors.deepViolet,
                          label: 'Period',
                        ),
                        const _LegendItem(
                          color: FloraColors.lightLavender,
                          label: 'Predicted',
                        ),
                        const _LegendItem(
                          color: FloraColors.softPink,
                          label: 'Spotting',
                        ),
                        _LegendItem(
                          color: isDark
                              ? FertilityColors.darkHighlightBackground
                              : FertilityColors.lightHighlightBackground,
                          borderColor: isDark
                              ? FertilityColors.darkPrimaryAccent
                              : FertilityColors.lightPrimaryAccent,
                          label: 'Fertile Window',
                        ),
                        _LegendItem(
                          color: isDark
                              ? FertilityColors.darkPrimaryAccent
                              : FertilityColors.lightActiveSelection,
                          label: 'Est. Ovulation',
                        ),
                        _LegendItem(
                          color: Colors.transparent,
                          borderColor: isDark
                              ? FertilityColors.darkSecondaryAccent
                              : FertilityColors.lightSecondaryAccent,
                          label: 'Follicular',
                        ),
                        _LegendItem(
                          color: isDark
                              ? FertilityColors.darkSecondaryBackground
                              : FertilityColors.lightSecondaryBackground,
                          borderColor: isDark
                              ? FertilityColors.darkBorder
                              : FertilityColors.lightBorder,
                          label: 'Luteal',
                        ),
                        _LegendItem(
                          color: isDark
                              ? FertilityColors.darkPrimaryAccent
                              : FertilityColors.lightPrimaryAccent,
                          label: 'BBT',
                          isSmallDot: true,
                        ),
                        _LegendItem(
                          color: isDark
                              ? FertilityColors.darkSecondaryAccent
                              : FertilityColors.lightSecondaryAccent,
                          label: 'Mucus',
                          isSmallDot: true,
                        ),
                        _LegendItem(
                          color: isDark
                              ? FertilityColors.darkActiveSelection
                              : FertilityColors.lightActiveSelection,
                          label: 'LH Test',
                          isSmallDot: true,
                        ),
                        const _LegendItem(
                          color: FloraColors.periwinkle,
                          label: 'Symptoms / Mood',
                          isSmallDot: true,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _CalendarQuickFeaturesRow(selectedDay: _selectedDay),
          const SizedBox(height: 16),
          FloraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Text(
                      FloraDateUtils.formatWeekdayHeader(_selectedDay),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        OutlinedButton(
                          onPressed: FloraDateUtils.isFutureDate(_selectedDay)
                              ? null
                              : () => context.go('/log', extra: {
                                    'date': _selectedDay,
                                    'mode': EntryMethod.individual,
                                  }),
                          child: const Text('Log Day'),
                        ),
                        FilledButton.tonal(
                          onPressed: FloraDateUtils.isFutureDate(_selectedDay)
                              ? null
                              : () => context.go('/log', extra: {
                                    'date': _selectedDay,
                                    'mode': EntryMethod.dateRange,
                                  }),
                          child: const Text('Date Range'),
                        ),
                      ],
                    ),
                  ],
                ),
                if (FloraDateUtils.isFutureDate(_selectedDay)) ...[
                  const SizedBox(height: 8),
                  Text(
                    'You can only record information for today or previous dates.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
                const SizedBox(height: 12),
                if (selectedActual != null) ...[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: FloraColors.deepViolet,
                      foregroundColor: FloraColors.warmWhite,
                      child: Icon(Icons.water_drop_rounded, size: 18),
                    ),
                    title: const Text('Actual Menstrual Bleeding'),
                    subtitle: Text(
                      [
                        if (selectedActual.flowIntensity != null)
                          '${FlowIntensity.fromKey(selectedActual.flowIntensity)?.label} flow'
                        else
                          'Edit flow or blood colour in the Log tab',
                        if (BloodColor.fromKey(selectedActual.bloodColor) != null)
                          'Colour: ${BloodColor.fromKey(selectedActual.bloodColor)!.label}',
                        if (selectedActual.notes != null) selectedActual.notes!,
                      ].join(' • '),
                    ),
                    trailing: IconButton(
                      tooltip: 'Remove bleeding day',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => ref
                          .read(periodRepositoryProvider)
                          .deleteDailyRecord(selectedActual.id),
                    ),
                  ),
                  if (BloodColor.fromKey(selectedActual.bloodColor) != null) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: BloodColorBadge(
                        bloodColor: BloodColor.fromKey(selectedActual.bloodColor)!,
                      ),
                    ),
                  ],
                ],
                if (selectedSpotting != null) ...[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: FloraColors.softPink,
                      foregroundColor: FloraColors.deepViolet,
                      child: Icon(Icons.grain_rounded, size: 18),
                    ),
                    title: const Text('Spotting'),
                    subtitle: Text(
                      [
                        if (BloodColor.fromKey(selectedSpotting.bloodColor) !=
                            null)
                          'Colour: ${BloodColor.fromKey(selectedSpotting.bloodColor)!.label}',
                        selectedSpotting.notes ?? 'Tracked separately',
                      ].join(' • '),
                    ),
                    trailing: IconButton(
                      tooltip: 'Remove spotting',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => ref
                          .read(periodRepositoryProvider)
                          .deleteDailyRecord(selectedSpotting.id),
                    ),
                  ),
                  if (BloodColor.fromKey(selectedSpotting.bloodColor) != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: BloodColorBadge(
                        bloodColor:
                            BloodColor.fromKey(selectedSpotting.bloodColor)!,
                      ),
                    ),
                ],
                if (isSelectedPredicted && selectedActual == null)
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: FloraColors.lightLavender,
                      foregroundColor: FloraColors.deepViolet,
                      child: Icon(Icons.auto_awesome, size: 18),
                    ),
                    title: Text('Predicted Period Window'),
                    subtitle: Text(
                      'Estimated from your historical cycle pattern.',
                    ),
                  ),
                if (isSelectedEstimatedOvulation || isSelectedFertile)
                  Builder(
                    builder: (ctx) {
                      final isDark = Theme.of(ctx).brightness == Brightness.dark;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: isDark
                              ? FertilityColors.darkHighlightBackground
                              : FertilityColors.lightHighlightBackground,
                          foregroundColor: isDark
                              ? FertilityColors.darkActiveSelection
                              : FertilityColors.lightActiveSelection,
                          child: const Icon(Icons.auto_awesome_outlined, size: 18),
                        ),
                        title: Text(
                          isSelectedEstimatedOvulation
                              ? 'Estimated Ovulation Date'
                              : 'Estimated Fertile Window',
                        ),
                        subtitle: const Text(
                          'Cycle-history estimate only—not a confirmed biological event or reliable contraception.',
                        ),
                      );
                    },
                  ),
                if (!isSelectedEstimatedOvulation &&
                    !isSelectedFertile &&
                    selectedActual == null &&
                    (isSelectedFollicular || isSelectedLuteal))
                  Builder(
                    builder: (ctx) {
                      final isDark = Theme.of(ctx).brightness == Brightness.dark;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: isDark
                              ? FertilityColors.darkSecondaryBackground
                              : FertilityColors.lightSecondaryBackground,
                          foregroundColor: isDark
                              ? FertilityColors.darkPrimaryAccent
                              : FertilityColors.lightPrimaryAccent,
                          child: Icon(
                            isSelectedFollicular
                                ? Icons.trending_up_rounded
                                : Icons.wb_twilight_outlined,
                            size: 18,
                          ),
                        ),
                        title: Text(
                          isSelectedFollicular
                              ? 'Estimated Follicular Phase'
                              : 'Estimated Luteal Phase',
                        ),
                        subtitle: const Text(
                          'Informational phase boundary based on cycle history.',
                        ),
                      );
                    },
                  ),
                if (isSelectedRetrospectiveOvulation)
                  Builder(
                    builder: (ctx) {
                      final isDark = Theme.of(ctx).brightness == Brightness.dark;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: isDark
                              ? FertilityColors.darkPrimaryAccent
                              : FertilityColors.lightActiveSelection,
                          foregroundColor: isDark
                              ? FertilityColors.darkBackground
                              : Colors.white,
                          child: const Icon(Icons.thermostat_outlined, size: 18),
                        ),
                        title: const Text('Retrospective Possible Ovulation'),
                        subtitle: const Text(
                          'Observed pattern from recorded BBT / LH / cervical mucus.',
                        ),
                      );
                    },
                  ),
                if (selectedFertilityObs != null &&
                    selectedFertilityObs.hasAnyData)
                  Builder(
                    builder: (ctx) {
                      final isDark = Theme.of(ctx).brightness == Brightness.dark;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: isDark
                              ? FertilityColors.darkHighlightBackground
                              : FertilityColors.lightHighlightBackground,
                          foregroundColor: isDark
                              ? FertilityColors.darkActiveSelection
                              : FertilityColors.lightActiveSelection,
                          child: const Icon(Icons.biotech_outlined, size: 18),
                        ),
                        title: const Text('Recorded Fertility Observation'),
                        subtitle: Text(
                          [
                            if (selectedFertilityObs.formattedBbt != null)
                              'BBT: ${selectedFertilityObs.formattedBbt!}',
                            if (selectedFertilityObs.cervicalMucusDisplay !=
                                null)
                              'Mucus: ${selectedFertilityObs.cervicalMucusDisplay!}',
                            if (selectedFertilityObs.ovulationTestResult != null)
                              'LH: ${selectedFertilityObs.ovulationTestResult!.label}',
                            if (selectedFertilityObs.ovulationSymptoms.isNotEmpty)
                              selectedFertilityObs.ovulationSymptoms
                                  .map((e) => e.label)
                                  .join(', '),
                          ].join(' • '),
                        ),
                        trailing: IconButton(
                          tooltip: 'Edit fertility observation',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () =>
                              context.push('/fertility', extra: _selectedDay),
                        ),
                      );
                    },
                  ),
                if (selectedSymptoms.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: selectedSymptoms.map((s) {
                      final type = SymptomType.fromKey(s.symptomType);
                      return Chip(
                        label: Text('${type.label} (${s.severity}/5)'),
                        onDeleted: () => ref
                            .read(trackingRepositoryProvider)
                            .deleteSymptom(s.id),
                      );
                    }).toList(),
                  ),
                ],
                if (selectedMoods.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: selectedMoods.map((m) {
                      final mood = MoodType.fromKey(m.mood);
                      return Chip(
                        backgroundColor:
                            Theme.of(context).brightness == Brightness.dark
                                ? const Color(0xFF4B2B44)
                                : FloraColors.blush,
                        label: Text('Mood: ${mood.label}'),
                        onDeleted: () => ref
                            .read(trackingRepositoryProvider)
                            .deleteMood(m.id),
                      );
                    }).toList(),
                  ),
                ],
                if (selectedNotes.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  ...selectedNotes.map(
                    (n) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.sticky_note_2_outlined,
                        color: FloraColors.royalPurple,
                      ),
                      title: Text(n.content),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => ref
                            .read(trackingRepositoryProvider)
                            .deleteNote(n.id),
                      ),
                    ),
                  ),
                ],
                if (selectedActual == null &&
                    selectedSpotting == null &&
                    !isSelectedPredicted &&
                    !isSelectedFertile &&
                    !isSelectedFollicular &&
                    !isSelectedLuteal &&
                    !isSelectedEstimatedOvulation &&
                    !isSelectedRetrospectiveOvulation &&
                    selectedFertilityObs == null &&
                    selectedSymptoms.isEmpty &&
                    selectedMoods.isEmpty &&
                    selectedNotes.isEmpty)
                  Text(
                    'Nothing logged for this date yet.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCell(
    BuildContext context, {
    required DateTime day,
    required bool isToday,
    required bool isSelected,
    required bool isOutside,
    required bool isActual,
    required bool isPredicted,
    required bool isSpotting,
    required bool isFertileWindow,
    required bool isFollicularPhase,
    required bool isLutealPhase,
    required bool isEstimatedOvulation,
    required bool isRetrospectiveOvulation,
    required bool hasBbtObs,
    required bool hasMucusObs,
    required OvulationTestResult? lhTestResult,
    required bool hasIndicator,
    BloodColor? bloodColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseText = isOutside
        ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.42)
        : Theme.of(context).colorScheme.onSurface;

    Color? fillColor;
    Color textColor = baseText;
    Border? fertilityBorder;

    final ovuFill = isDark
        ? FertilityColors.darkPrimaryAccent
        : FertilityColors.lightActiveSelection;
    final ovuText =
        isDark ? FertilityColors.darkBackground : FertilityColors.lightBackground;
    final fertileFill = isDark
        ? FertilityColors.darkHighlightBackground
        : FertilityColors.lightHighlightBackground;
    final fertileBorderColor = isDark
        ? FertilityColors.darkPrimaryAccent
        : FertilityColors.lightPrimaryAccent;
    final fertileText =
        isDark ? FertilityColors.darkPrimaryText : FertilityColors.lightPrimaryText;
    final lutealFill = isDark
        ? FertilityColors.darkSecondaryBackground
        : FertilityColors.lightSecondaryBackground;
    final lutealBorderColor =
        isDark ? FertilityColors.darkBorder : FertilityColors.lightBorder;
    final follicularBorderColor = isDark
        ? FertilityColors.darkSecondaryAccent
        : FertilityColors.lightSecondaryAccent;

    if (isSelected) {
      fillColor = isDark ? FloraColors.royalPurple : FloraColors.deepViolet;
      textColor = FloraColors.warmWhite;
    } else if (isActual) {
      fillColor = FloraColors.deepViolet.withValues(alpha: isOutside ? 0.55 : 0.92);
      textColor = FloraColors.warmWhite;
    } else if (isSpotting) {
      fillColor = FloraColors.softPink.withValues(alpha: isOutside ? 0.55 : 1.0);
      textColor = FloraColors.darkText;
    } else if (isPredicted) {
      fillColor = isDark
          ? FloraColors.deepViolet.withValues(alpha: 0.38)
          : FloraColors.lightLavender.withValues(alpha: isOutside ? 0.5 : 0.95);
      textColor = isDark ? FloraColors.paleLilac : FloraColors.deepViolet;
    } else if (isEstimatedOvulation || isRetrospectiveOvulation) {
      fillColor = ovuFill.withValues(alpha: isOutside ? 0.45 : 0.95);
      textColor = ovuText;
    } else if (isFertileWindow) {
      fillColor = fertileFill.withValues(alpha: isOutside ? 0.45 : 0.95);
      textColor = fertileText;
      fertilityBorder = Border.all(
        color: fertileBorderColor.withValues(alpha: 0.78),
        width: 1.2,
      );
    } else if (isFollicularPhase) {
      fertilityBorder = Border.all(
        color: follicularBorderColor.withValues(alpha: isOutside ? 0.35 : 0.75),
        width: 1.0,
      );
    } else if (isLutealPhase) {
      fillColor = lutealFill.withValues(alpha: isOutside ? 0.38 : 0.72);
      textColor = fertileText;
      fertilityBorder = Border.all(
        color: lutealBorderColor.withValues(alpha: 0.8),
        width: 0.9,
      );
    } else if (isToday) {
      fillColor = isDark
          ? FloraColors.lavender.withValues(alpha: 0.14)
          : FloraColors.deepViolet.withValues(alpha: 0.10);
      textColor = isDark ? FloraColors.paleLilac : FloraColors.deepViolet;
    }

    final showBottomDots =
        hasIndicator || bloodColor != null || hasBbtObs || hasMucusObs;
    const dotColor = FloraColors.periwinkle;
    final bbtDotColor = isDark
        ? FertilityColors.darkPrimaryAccent
        : FertilityColors.lightPrimaryAccent;
    final mucusDotColor = isDark
        ? FertilityColors.darkSecondaryAccent
        : FertilityColors.lightSecondaryAccent;
    final lhDotColor = lhTestResult == OvulationTestResult.positive
        ? (isDark
            ? FertilityColors.darkActiveSelection
            : FertilityColors.lightActiveSelection)
        : (isDark
            ? FertilityColors.darkSecondaryText
            : FertilityColors.lightSecondaryText);

    return SizedBox.expand(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: fillColor,
              shape: BoxShape.circle,
              border: isToday && !isSelected
                  ? Border.all(
                      color: isActual
                          ? FloraColors.lavender
                          : (isDark
                              ? FloraColors.lavender.withValues(alpha: 0.78)
                              : FloraColors.royalPurple.withValues(alpha: 0.75)),
                      width: 1.6,
                    )
                  : (isSelected && isToday
                      ? Border.all(
                          color: FloraColors.softPink,
                          width: 1.8,
                        )
                      : fertilityBorder),
            ),
            child: Text(
              '${day.day}',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontSize: 13.5,
                height: 1.0,
                fontFeatures: const [FontFeature.tabularFigures()],
                fontWeight: (isActual ||
                        isSelected ||
                        isToday ||
                        isEstimatedOvulation)
                    ? FontWeight.w700
                    : FontWeight.w500,
              ),
            ),
          ),
          if (isEstimatedOvulation &&
              (isSelected || isActual || isPredicted || isSpotting))
            Positioned(
              top: 3,
              right: 5,
              child: Container(
                width: 6.5,
                height: 6.5,
                decoration: BoxDecoration(
                  color: ovuFill,
                  shape: BoxShape.circle,
                  border: Border.all(color: FloraColors.warmWhite, width: 0.8),
                ),
              ),
            ),
          if (lhTestResult != null)
            Positioned(
              top: 3,
              left: 5,
              child: Container(
                width: 5.5,
                height: 5.5,
                decoration: BoxDecoration(
                  color: lhDotColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: FloraColors.warmWhite, width: 0.6),
                ),
              ),
            ),
          if (showBottomDots)
            Positioned(
              bottom: 1.5,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (bloodColor != null)
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: FloraColors.bloodColorSwatch(bloodColor),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: FloraColors.warmWhite.withValues(alpha: 0.9),
                          width: 0.7,
                        ),
                      ),
                    ),
                  if (bloodColor != null &&
                      (hasIndicator || hasBbtObs || hasMucusObs))
                    const SizedBox(width: 2.5),
                  if (hasIndicator)
                    Container(
                      width: 4.5,
                      height: 4.5,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  if (hasIndicator && (hasBbtObs || hasMucusObs))
                    const SizedBox(width: 2.5),
                  if (hasBbtObs)
                    Container(
                      width: 4.5,
                      height: 4.5,
                      decoration: BoxDecoration(
                        color: bbtDotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  if (hasBbtObs && hasMucusObs) const SizedBox(width: 2.5),
                  if (hasMucusObs)
                    Container(
                      width: 4.5,
                      height: 4.5,
                      decoration: BoxDecoration(
                        color: mucusDotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    this.borderColor,
    this.isSmallDot = false,
  });

  final Color color;
  final String label;
  final Color? borderColor;
  final bool isSmallDot;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: isSmallDot ? 8 : 12,
          height: isSmallDot ? 8 : 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: borderColor != null
                ? Border.all(color: borderColor!, width: 1.2)
                : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _CalendarQuickFeaturesRow extends StatelessWidget {
  const _CalendarQuickFeaturesRow({required this.selectedDay});

  final DateTime selectedDay;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = [
      _CalendarFeatureActionCard(
        key: const ValueKey('calendar_feature_fertility'),
        icon: Icons.thermostat_outlined,
        label: 'Ovulation & Fertility',
        iconBackgroundColor: isDark
            ? FertilityColors.darkHighlightBackground
            : FertilityColors.lightHighlightBackground,
        iconColor: isDark
            ? FertilityColors.darkActiveSelection
            : FertilityColors.lightActiveSelection,
        onTap: () => context.push('/fertility', extra: selectedDay),
      ),
      _CalendarFeatureActionCard(
        key: const ValueKey('calendar_feature_symptoms'),
        icon: Icons.spa_outlined,
        label: 'Log Symptoms',
        iconBackgroundColor: isDark
            ? FloraColors.deepViolet.withValues(alpha: 0.42)
            : FloraColors.royalPurple.withValues(alpha: 0.12),
        iconColor: isDark ? FloraColors.lightLavender : FloraColors.royalPurple,
        onTap: () => context.go(
          '/track',
          extra: {
            'date': selectedDay,
            'section': TrackSection.symptoms,
          },
        ),
      ),
      _CalendarFeatureActionCard(
        key: const ValueKey('calendar_feature_mood_note'),
        icon: Icons.edit_note_outlined,
        label: 'Log Mood or Note',
        iconBackgroundColor: isDark
            ? FloraColors.dustyRose.withValues(alpha: 0.28)
            : FloraColors.dustyRose.withValues(alpha: 0.18),
        iconColor: isDark ? FloraColors.softPink : FloraColors.deepViolet,
        onTap: () => context.go(
          '/track',
          extra: {
            'date': selectedDay,
            'section': TrackSection.mood,
          },
        ),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 290) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                items[i],
              ],
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(child: items[i]),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _CalendarFeatureActionCard extends StatelessWidget {
  const _CalendarFeatureActionCard({
    super.key,
    required this.icon,
    required this.label,
    required this.iconBackgroundColor,
    required this.iconColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color iconBackgroundColor;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return FloraCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: iconBackgroundColor,
            foregroundColor: iconColor,
            child: Icon(icon, size: 19),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}
