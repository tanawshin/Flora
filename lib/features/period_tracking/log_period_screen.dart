import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/flora_colors.dart';
import '../../core/errors/flora_exceptions.dart';
import '../../core/utils/date_utils.dart';
import '../../data/database/app_database.dart';
import '../../data/models/period_with_days.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/blood_color_picker.dart';
import '../../shared/widgets/flora_card.dart';
import '../../shared/widgets/flora_dialogs.dart';
import '../../shared/widgets/overlap_resolution_dialog.dart';

class LogPeriodScreen extends ConsumerStatefulWidget {
  const LogPeriodScreen({
    super.key,
    this.initialDate,
    this.initialMode,
  });

  final DateTime? initialDate;
  final EntryMethod? initialMode;

  @override
  ConsumerState<LogPeriodScreen> createState() => _LogPeriodScreenState();
}

class _LogPeriodScreenState extends ConsumerState<LogPeriodScreen> {
  late EntryMethod _mode;
  late DateTime _individualDate;
  late DateTime _rangeStart;
  late DateTime _rangeEnd;
  BleedingStatus _bleedingStatus = BleedingStatus.actualBleeding;
  FlowIntensity _flowIntensity = FlowIntensity.medium;
  final Map<String, BloodColor?> _individualBloodColors = {};
  final Set<String> _loadedIndividualColorDates = {};
  BloodColor? _rangeBloodColor;
  bool _isOngoing = false;
  bool _submitting = false;
  final _notesController = TextEditingController();

  BloodColor? _resolvedIndividualBloodColor(
    List<DailyBleedingRecord> dailyRecords,
  ) {
    final iso = FloraDateUtils.toIsoDate(_individualDate);
    if (_individualBloodColors.containsKey(iso)) {
      return _individualBloodColors[iso];
    }
    for (final rec in dailyRecords) {
      if (rec.date == iso && rec.deletedAt == null) {
        return BloodColor.fromKey(rec.bloodColor);
      }
    }
    return null;
  }

  void _syncIndividualDraftFromRecord(
    DateTime date,
    List<DailyBleedingRecord> dailyRecords,
  ) {
    final iso = FloraDateUtils.toIsoDate(date);
    if (_loadedIndividualColorDates.contains(iso)) return;
    _loadedIndividualColorDates.add(iso);
    for (final rec in dailyRecords) {
      if (rec.date == iso && rec.deletedAt == null) {
        _individualBloodColors[iso] = BloodColor.fromKey(rec.bloodColor);
        return;
      }
    }
    _individualBloodColors.putIfAbsent(iso, () => null);
  }

  @override
  void initState() {
    super.initState();
    final base = FloraDateUtils.dateOnly(
      widget.initialDate ?? FloraDateUtils.today(),
    );
    _mode = widget.initialMode ?? EntryMethod.individual;
    _individualDate = base;
    _rangeStart = base;
    _rangeEnd = FloraDateUtils.addDays(base, 4);
    final today = FloraDateUtils.today();
    if (FloraDateUtils.daysBetween(today, _rangeEnd) > 0) {
      _rangeEnd = today;
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveIndividualDay(
    List<DailyBleedingRecord> dailyRecords,
  ) async {
    setState(() => _submitting = true);
    final repo = ref.read(periodRepositoryProvider);
    final selectedColor = _resolvedIndividualBloodColor(dailyRecords);
    try {
      await repo.logIndividualDay(
        date: _individualDate,
        bleedingStatus: _bleedingStatus,
        flowIntensity: _flowIntensity,
        bloodColor: selectedColor,
        updateBloodColor: true,
        notes: _notesController.text,
        isOngoing: _isOngoing,
      );
      if (mounted) {
        _notesController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Saved ${_bleedingStatus.label.toLowerCase()} for ${FloraDateUtils.formatMedium(_individualDate)}',
            ),
          ),
        );
      }
    } on DuplicateBleedingDayException {
      if (!mounted) return;
      final shouldEdit = await showDuplicateDayDialog(
        context,
        date: _individualDate,
      );
      if (shouldEdit) {
        await repo.logIndividualDay(
          date: _individualDate,
          bleedingStatus: _bleedingStatus,
          flowIntensity: _flowIntensity,
          bloodColor: selectedColor,
          updateBloodColor: true,
          notes: _notesController.text,
          isOngoing: _isOngoing,
          updateExisting: true,
        );
        if (mounted) {
          _notesController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Updated existing bleeding record.')),
          );
        }
      }
    } on GapNearPeriodException catch (e) {
      if (!mounted) return;
      final choice = await showGapConfirmationDialog(
        context,
        date: _individualDate,
        gapDays: e.gapDays,
      );
      if (choice == GapUserChoice.keepSeparate) {
        await repo.logIndividualDay(
          date: _individualDate,
          bleedingStatus: _bleedingStatus,
          flowIntensity: _flowIntensity,
          bloodColor: selectedColor,
          updateBloodColor: true,
          notes: _notesController.text,
          isOngoing: _isOngoing,
          keepSeparateOnGap: true,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Saved as separate bleeding entry.')),
          );
        }
      } else if (choice == GapUserChoice.confirmContinuous) {
        await repo.logIndividualDay(
          date: _individualDate,
          bleedingStatus: _bleedingStatus,
          flowIntensity: _flowIntensity,
          bloodColor: selectedColor,
          updateBloodColor: true,
          notes: _notesController.text,
          isOngoing: _isOngoing,
          allowGapMerge: true,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Confirmed continuous period range.')),
          );
        }
      }
    } on FloraException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _saveDateRange() async {
    setState(() => _submitting = true);
    final repo = ref.read(periodRepositoryProvider);
    try {
      await repo.logDateRange(
        startDate: _rangeStart,
        endDate: _isOngoing ? null : _rangeEnd,
        bloodColor: _rangeBloodColor,
        notes: _notesController.text,
        isOngoing: _isOngoing,
      );
      if (mounted) {
        _notesController.clear();
        setState(() => _rangeBloodColor = null);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isOngoing
                  ? 'Started ongoing period from ${FloraDateUtils.formatMedium(_rangeStart)}'
                  : 'Saved period: ${FloraDateUtils.formatRange(_rangeStart, _rangeEnd)}',
            ),
          ),
        );
      }
    } on PeriodOverlapException catch (e) {
      if (!mounted) return;
      final choice = await showOverlapResolutionDialog(
        context,
        proposedStart: _rangeStart,
        proposedEnd: _isOngoing ? null : _rangeEnd,
        overlapCount: e.overlappingPeriodIds.length,
      );
      if (choice == OverlapUserChoice.merge) {
        await repo.mergeWithOverlappingPeriods(
          overlappingPeriodIds: e.overlappingPeriodIds,
          startDate: _rangeStart,
          endDate: _isOngoing ? null : _rangeEnd,
          defaultBloodColor: _rangeBloodColor,
          notes: _notesController.text,
          isOngoing: _isOngoing,
        );
        if (mounted) {
          setState(() => _rangeBloodColor = null);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Periods merged cleanly.')),
          );
        }
      } else if (choice == OverlapUserChoice.editExisting &&
          e.overlappingPeriodIds.isNotEmpty) {
        final periods = await repo.getAllPeriodsWithDays();
        final match = periods
            .where((p) => p.period.id == e.overlappingPeriodIds.first)
            .firstOrNull;
        if (match != null && mounted) {
          await _openEditPeriodDialog(match);
        }
      }
    } on FloraException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _openEditPeriodDialog(PeriodWithDays item) async {
    var start = item.startDate;
    var end = item.endDate ?? item.startDate;
    var ongoing = item.isOngoing;
    final notesCtrl = TextEditingController(text: item.period.notes ?? '');

    final distinctColors = item.distinctBloodColors;
    final initialRangeColor =
        distinctColors.length == 1 ? distinctColors.first : null;
    var selectedRangeColor = initialRangeColor;
    var colorEdited = false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => FloraDialog(
          title: 'Edit Period Record',
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Start Date'),
                subtitle: Text(FloraDateUtils.formatMedium(start)),
                trailing: const Icon(Icons.edit_calendar_outlined),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: start,
                    firstDate: DateTime(2015),
                    lastDate: FloraDateUtils.today(),
                  );
                  if (picked != null) {
                    setDialogState(() {
                      start = FloraDateUtils.dateOnly(picked);
                      if (FloraDateUtils.daysBetween(start, end) < 0) {
                        end = start;
                      }
                    });
                  }
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Ongoing period'),
                value: ongoing,
                onChanged: (v) => setDialogState(() => ongoing = v),
              ),
              if (!ongoing)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('End Date'),
                  subtitle: Text(FloraDateUtils.formatMedium(end)),
                  trailing: const Icon(Icons.edit_calendar_outlined),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: end,
                      firstDate: start,
                      lastDate: FloraDateUtils.today(),
                    );
                    if (picked != null) {
                      setDialogState(
                        () => end = FloraDateUtils.dateOnly(picked),
                      );
                    }
                  },
                ),
              const SizedBox(height: 12),
              BloodColorPickerSection(
                selectedColor: selectedRangeColor,
                compact: true,
                instruction: distinctColors.length > 1
                    ? 'Some days in this range have custom colours.'
                    : 'Optional default blood colour for days in this range.',
                onChanged: (c) => setDialogState(() {
                  selectedRangeColor = c;
                  colorEdited = true;
                }),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(labelText: 'Notes'),
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            FloraDialogAction(
              label: 'Cancel',
              style: FloraDialogActionStyle.text,
              onPressed: () => Navigator.of(ctx).pop(false),
            ),
            FloraDialogAction(
              label: 'Save Changes',
              style: FloraDialogActionStyle.primary,
              onPressed: () => Navigator.of(ctx).pop(true),
            ),
          ],
        ),
      ),
    );

    if (saved == true && mounted) {
      var overwriteExistingColors = false;
      final hasDifferentExistingDays = item.activeDaysSorted.any(
        (d) =>
            d.bloodColor != null &&
            BloodColor.fromKey(d.bloodColor) != selectedRangeColor,
      );

      if (colorEdited && hasDifferentExistingDays) {
        final decision = await showDialog<String>(
          context: context,
          builder: (ctx) => FloraDialog(
            title: 'Customized Daily Colours Found',
            content: const Text(
              'One or more days in this range already have a recorded blood colour. Keep those customized daily colours, or overwrite every day in the range?',
            ),
            actions: [
              FloraDialogAction(
                label: 'Cancel',
                style: FloraDialogActionStyle.text,
                onPressed: () => Navigator.of(ctx).pop('cancel'),
              ),
              FloraDialogAction(
                label: 'Keep Customized Days',
                style: FloraDialogActionStyle.secondary,
                onPressed: () => Navigator.of(ctx).pop('keep'),
              ),
              FloraDialogAction(
                label: 'Overwrite All Days',
                style: FloraDialogActionStyle.primary,
                onPressed: () => Navigator.of(ctx).pop('overwrite'),
              ),
            ],
          ),
        );
        if (decision == null || decision == 'cancel') {
          notesCtrl.dispose();
          return;
        }
        overwriteExistingColors = decision == 'overwrite';
      }

      try {
        await ref.read(periodRepositoryProvider).updatePeriod(
              periodId: item.period.id,
              startDate: start,
              endDate: ongoing ? null : end,
              flowIntensity: item.flowIntensity,
              defaultBloodColor: selectedRangeColor,
              updateBloodColors: colorEdited,
              overwriteExistingBloodColors: overwriteExistingColors,
              notes: notesCtrl.text,
              isOngoing: ongoing,
            );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Period updated & predictions refreshed.')),
          );
        }
      } on FloraException catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(e.message)));
        }
      }
    }
    notesCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final periodsAsync = ref.watch(periodsWithDaysProvider);
    final periods = periodsAsync.asData?.value ?? const <PeriodWithDays>[];
    final dailyRecords =
        ref.watch(allDailyBleedingProvider).asData?.value ?? const <DailyBleedingRecord>[];
    _syncIndividualDraftFromRecord(_individualDate, dailyRecords);
    final selectedIndividualColor = _resolvedIndividualBloodColor(dailyRecords);
    final today = FloraDateUtils.today();
    final rangeDaysCount = _isOngoing
        ? null
        : FloraDateUtils.daysBetween(_rangeStart, _rangeEnd) + 1;

    return Scaffold(
      appBar: AppBar(title: const Text('Log Period')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          SegmentedButton<EntryMethod>(
            segments: const [
              ButtonSegment(
                value: EntryMethod.individual,
                label: Text('Individual Days'),
                icon: Icon(Icons.today_outlined),
              ),
              ButtonSegment(
                value: EntryMethod.dateRange,
                label: Text('Date Range'),
                icon: Icon(Icons.date_range_outlined),
              ),
            ],
            selected: {_mode},
            onSelectionChanged: (s) => setState(() => _mode = s.first),
          ),
          const SizedBox(height: 16),
          FloraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_mode == EntryMethod.individual) ...[
                  Text(
                    'Log a single bleeding or spotting day',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.calendar_today_outlined,
                      color: FloraColors.deepViolet,
                    ),
                    title: const Text('Date'),
                    subtitle: Text(FloraDateUtils.formatLong(_individualDate)),
                    trailing: const Text('Change'),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _individualDate,
                        firstDate: DateTime(2015),
                        lastDate: today,
                      );
                      if (picked != null) {
                        setState(() {
                          _individualDate = FloraDateUtils.dateOnly(picked);
                          _loadedIndividualColorDates.remove(
                            FloraDateUtils.toIsoDate(_individualDate),
                          );
                          _individualBloodColors.remove(
                            FloraDateUtils.toIsoDate(_individualDate),
                          );
                          _syncIndividualDraftFromRecord(
                            _individualDate,
                            dailyRecords,
                          );
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Bleeding Type',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    children: BleedingStatus.values.map((status) {
                      final selected = _bleedingStatus == status;
                      return ChoiceChip(
                        label: Text(status.label),
                        selected: selected,
                        onSelected: (_) =>
                            setState(() => _bleedingStatus = status),
                      );
                    }).toList(),
                  ),
                  if (_bleedingStatus == BleedingStatus.spotting) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Spotting is tracked on your calendar separately and will not start a new menstrual cycle.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ] else ...[
                  Text(
                    'Enter a complete period range',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.play_circle_outline,
                      color: FloraColors.deepViolet,
                    ),
                    title: const Text('Start Date'),
                    subtitle: Text(FloraDateUtils.formatLong(_rangeStart)),
                    trailing: const Text('Pick'),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _rangeStart,
                        firstDate: DateTime(2015),
                        lastDate: today,
                      );
                      if (picked != null) {
                        setState(() {
                          _rangeStart = FloraDateUtils.dateOnly(picked);
                          if (FloraDateUtils.daysBetween(_rangeStart, _rangeEnd) <
                              0) {
                            _rangeEnd = _rangeStart;
                          }
                        });
                      }
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Ongoing period (end date not confirmed)'),
                    value: _isOngoing,
                    onChanged: (v) => setState(() => _isOngoing = v),
                  ),
                  if (!_isOngoing)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.stop_circle_outlined,
                        color: FloraColors.royalPurple,
                      ),
                      title: const Text('End Date'),
                      subtitle: Text(FloraDateUtils.formatLong(_rangeEnd)),
                      trailing: const Text('Pick'),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _rangeEnd,
                          firstDate: _rangeStart,
                          lastDate: today,
                        );
                        if (picked != null) {
                          setState(
                            () => _rangeEnd = FloraDateUtils.dateOnly(picked),
                          );
                        }
                      },
                    ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? FloraColors.eveningSurface
                          : FloraColors.warmWhite,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? FloraColors.eveningBorder
                            : FloraColors.lightLavender,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isOngoing
                              ? '${FloraDateUtils.formatMedium(_rangeStart)} – Ongoing'
                              : FloraDateUtils.formatRange(_rangeStart, _rangeEnd),
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? FloraColors.paleLilac
                                    : FloraColors.deepViolet,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          rangeDaysCount != null
                              ? '$rangeDaysCount day(s) of bleeding'
                              : 'Duration will finalize once you confirm the end date',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                if (_mode == EntryMethod.individual &&
                    _bleedingStatus == BleedingStatus.actualBleeding) ...[
                  Text(
                    'Flow Intensity',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    children: FlowIntensity.values.map((flow) {
                      return ChoiceChip(
                        label: Text(flow.label),
                        selected: _flowIntensity == flow,
                        onSelected: (_) => setState(() => _flowIntensity = flow),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                ] else if (_mode == EntryMethod.dateRange) ...[
                  Text(
                    'Tip: To record daily blood flow or customize a single day, select dates on the Calendar after saving.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                ],
                BloodColorPickerSection(
                  selectedColor: _mode == EntryMethod.individual
                      ? selectedIndividualColor
                      : _rangeBloodColor,
                  instruction: _mode == EntryMethod.individual
                      ? 'Select the colour you observed today.'
                      : 'Select the colour you observed today to apply across this range.',
                  onChanged: (color) {
                    setState(() {
                      if (_mode == EntryMethod.individual) {
                        final iso = FloraDateUtils.toIsoDate(_individualDate);
                        _loadedIndividualColorDates.add(iso);
                        _individualBloodColors[iso] = color;
                      } else {
                        _rangeBloodColor = color;
                      }
                    });
                  },
                ),
                const SizedBox(height: 14),
                if (_mode == EntryMethod.individual &&
                    _bleedingStatus == BleedingStatus.actualBleeding)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Mark period as ongoing'),
                    value: _isOngoing,
                    onChanged: (v) => setState(() => _isOngoing = v),
                  ),
                TextField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    hintText: 'Any gentle observations for this entry...',
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _submitting
                        ? null
                        : (_mode == EntryMethod.individual
                            ? () => _saveIndividualDay(dailyRecords)
                            : _saveDateRange),
                    icon: const Icon(Icons.check_rounded),
                    label: Text(
                      _mode == EntryMethod.individual
                          ? 'Save Day'
                          : 'Save Period Range',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Recorded Periods (${periods.length})',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          if (periods.isEmpty)
            const FloraCard(
              child: Text(
                'No periods recorded yet. Add an individual day or a date range above.',
              ),
            )
          else
            ...periods.map((item) {
              final duration = item.completedBleedingDurationDays;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FloraCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: item.isOngoing
                            ? FloraColors.dustyRose
                            : FloraColors.deepViolet,
                        foregroundColor: FloraColors.warmWhite,
                        child: Icon(
                          item.isOngoing
                              ? Icons.hourglass_bottom_rounded
                              : Icons.water_drop_rounded,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              FloraDateUtils.formatRange(
                                item.startDate,
                                item.endDate,
                              ),
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              [
                                if (duration != null)
                                  '$duration day(s) of bleeding'
                                else
                                  'Ongoing (${item.loggedBleedingDayCount} day logged)',
                                item.entryMethod.label,
                                if (item.flowIntensity != null)
                                  '${item.flowIntensity!.label} flow',
                              ].join(' • '),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Edit period',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _openEditPeriodDialog(item),
                      ),
                      IconButton(
                        tooltip: 'Delete period',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => FloraDialog(
                              title: 'Delete Period?',
                              content: Text(
                                'Remove ${FloraDateUtils.formatRange(item.startDate, item.endDate)} and its daily bleeding records?',
                              ),
                              actions: [
                                FloraDialogAction(
                                  label: 'Cancel',
                                  style: FloraDialogActionStyle.text,
                                  onPressed: () => Navigator.of(ctx).pop(false),
                                ),
                                FloraDialogAction(
                                  label: 'Delete',
                                  style: FloraDialogActionStyle.destructive,
                                  onPressed: () => Navigator.of(ctx).pop(true),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await ref
                                .read(periodRepositoryProvider)
                                .deletePeriod(item.period.id);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
