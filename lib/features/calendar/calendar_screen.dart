import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/flora_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../data/database/app_database.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/flora_card.dart';
import '../../shared/widgets/legacy_material_bridge.dart';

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

    final selectedIso = FloraDateUtils.toIsoDate(_selectedDay);
    final selectedActual = actualDates[selectedIso];
    final selectedSpotting = spottingDates[selectedIso];
    final selectedSymptoms =
        symptoms.where((s) => s.date == selectedIso).toList();
    final selectedMoods = moods.where((m) => m.date == selectedIso).toList();
    final selectedNotes = notes.where((n) => n.date == selectedIso).toList();
    final isSelectedPredicted = predictedDates.contains(selectedIso);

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
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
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
                    availableCalendarFormats: const {
                      CalendarFormat.month: 'Month',
                    },
                    selectedDayPredicate: (day) =>
                        FloraDateUtils.isSameDay(day, _selectedDay),
                    onDaySelected: (selected, focused) {
                      setState(() {
                        _selectedDay = FloraDateUtils.dateOnly(selected);
                        _focusedDay = focused;
                      });
                    },
                    onPageChanged: (focused) => _focusedDay = focused,
                    headerStyle: const HeaderStyle(
                      formatButtonVisible: false,
                      titleCentered: true,
                    ),
                    calendarBuilders: CalendarBuilders(
                      defaultBuilder: (ctx, day, focusedDay) => _buildDayCell(
                        ctx,
                        day: day,
                        isToday: false,
                        isSelected: false,
                        isActual:
                            actualDates.containsKey(FloraDateUtils.toIsoDate(day)),
                        isPredicted: predictedDates
                            .contains(FloraDateUtils.toIsoDate(day)),
                        isSpotting: spottingDates
                            .containsKey(FloraDateUtils.toIsoDate(day)),
                        hasIndicator: symptomDates
                                .contains(FloraDateUtils.toIsoDate(day)) ||
                            moodDates.contains(FloraDateUtils.toIsoDate(day)),
                      ),
                      todayBuilder: (ctx, day, focusedDay) => _buildDayCell(
                        ctx,
                        day: day,
                        isToday: true,
                        isSelected: false,
                        isActual:
                            actualDates.containsKey(FloraDateUtils.toIsoDate(day)),
                        isPredicted: predictedDates
                            .contains(FloraDateUtils.toIsoDate(day)),
                        isSpotting: spottingDates
                            .containsKey(FloraDateUtils.toIsoDate(day)),
                        hasIndicator: symptomDates
                                .contains(FloraDateUtils.toIsoDate(day)) ||
                            moodDates.contains(FloraDateUtils.toIsoDate(day)),
                      ),
                      selectedBuilder: (ctx, day, focusedDay) => _buildDayCell(
                        ctx,
                        day: day,
                        isToday: FloraDateUtils.isSameDay(
                          day,
                          FloraDateUtils.today(),
                        ),
                        isSelected: true,
                        isActual:
                            actualDates.containsKey(FloraDateUtils.toIsoDate(day)),
                        isPredicted: predictedDates
                            .contains(FloraDateUtils.toIsoDate(day)),
                        isSpotting: spottingDates
                            .containsKey(FloraDateUtils.toIsoDate(day)),
                        hasIndicator: symptomDates
                                .contains(FloraDateUtils.toIsoDate(day)) ||
                            moodDates.contains(FloraDateUtils.toIsoDate(day)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 14,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: const [
                    _LegendItem(
                      color: FloraColors.deepViolet,
                      label: 'Period',
                    ),
                    _LegendItem(
                      color: FloraColors.lightLavender,
                      label: 'Predicted',
                    ),
                    _LegendItem(
                      color: FloraColors.softPink,
                      label: 'Spotting',
                    ),
                    _LegendItem(
                      color: FloraColors.periwinkle,
                      label: 'Symptoms / Mood',
                      isSmallDot: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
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
                          onPressed: () => context.go('/log', extra: {
                            'date': _selectedDay,
                            'mode': EntryMethod.individual,
                          }),
                          child: const Text('Log Day'),
                        ),
                        FilledButton.tonal(
                          onPressed: () => context.go('/log', extra: {
                            'date': _selectedDay,
                            'mode': EntryMethod.dateRange,
                          }),
                          child: const Text('Date Range'),
                        ),
                      ],
                    ),
                  ],
                ),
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
                          'Tap a flow level below to record today\'s flow',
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
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: FlowIntensity.values.map((flow) {
                      final isSelectedFlow =
                          selectedActual.flowIntensity == flow.storageKey;
                      return ChoiceChip(
                        label: Text('${flow.label} flow'),
                        selected: isSelectedFlow,
                        onSelected: (_) async {
                          await ref
                              .read(periodRepositoryProvider)
                              .logIndividualDay(
                                date: _selectedDay,
                                bleedingStatus: BleedingStatus.actualBleeding,
                                flowIntensity: flow,
                                notes: selectedActual.notes,
                                updateExisting: true,
                              );
                        },
                      );
                    }).toList(),
                  ),
                ],
                if (selectedSpotting != null)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: FloraColors.softPink,
                      foregroundColor: FloraColors.deepViolet,
                      child: Icon(Icons.grain_rounded, size: 18),
                    ),
                    title: const Text('Spotting'),
                    subtitle: Text(selectedSpotting.notes ?? 'Tracked separately'),
                    trailing: IconButton(
                      tooltip: 'Remove spotting',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => ref
                          .read(periodRepositoryProvider)
                          .deleteDailyRecord(selectedSpotting.id),
                    ),
                  ),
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
                        backgroundColor: FloraColors.blush,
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
                    selectedSymptoms.isEmpty &&
                    selectedMoods.isEmpty &&
                    selectedNotes.isEmpty)
                  Text(
                    'Nothing logged for this date yet.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => context.go('/track', extra: _selectedDay),
                    icon: const Icon(Icons.spa_outlined),
                    label: const Text('Log Symptoms, Mood or Note'),
                  ),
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
    required bool isActual,
    required bool isPredicted,
    required bool isSpotting,
    required bool hasIndicator,
  }) {
    Color? fillColor;
    Color textColor = Theme.of(context).colorScheme.onSurface;

    if (isSelected) {
      fillColor = FloraColors.deepViolet;
      textColor = FloraColors.warmWhite;
    } else if (isActual) {
      fillColor = FloraColors.deepViolet;
      textColor = FloraColors.warmWhite;
    } else if (isSpotting) {
      fillColor = FloraColors.softPink;
      textColor = FloraColors.darkText;
    } else if (isPredicted) {
      fillColor = FloraColors.lightLavender;
      textColor = FloraColors.deepViolet;
    }

    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: fillColor,
        shape: BoxShape.circle,
        border: isToday
            ? Border.all(
                color: isSelected
                    ? FloraColors.warmWhite
                    : FloraColors.royalPurple,
                width: 2,
              )
            : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            '${day.day}',
            style: TextStyle(
              color: textColor,
              fontWeight: (isActual || isSelected || isToday)
                  ? FontWeight.w700
                  : FontWeight.w500,
            ),
          ),
          if (hasIndicator)
            Positioned(
              bottom: 5,
              child: Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: (isActual || isSelected)
                      ? FloraColors.warmWhite
                      : FloraColors.periwinkle,
                  shape: BoxShape.circle,
                ),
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
    this.isSmallDot = false,
  });

  final Color color;
  final String label;
  final bool isSmallDot;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: isSmallDot ? 8 : 12,
          height: isSmallDot ? 8 : 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
