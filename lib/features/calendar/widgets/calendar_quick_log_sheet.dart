import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/flora_colors.dart';
import '../../../core/errors/flora_exceptions.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/database/app_database.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/blood_color_picker.dart';

/// Compact, one-tap contextual bottom sheet opened directly when tapping any
/// current or past date on the Cycle Calendar.
Future<void> showCalendarQuickLogSheet(
  BuildContext context, {
  required DateTime date,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => CalendarQuickLogSheet(date: FloraDateUtils.dateOnly(date)),
  );
}

class CalendarQuickLogSheet extends ConsumerStatefulWidget {
  const CalendarQuickLogSheet({super.key, required this.date});

  final DateTime date;

  @override
  ConsumerState<CalendarQuickLogSheet> createState() =>
      _CalendarQuickLogSheetState();
}

class _CalendarQuickLogSheetState extends ConsumerState<CalendarQuickLogSheet> {
  bool _initialized = false;
  bool _saving = false;

  // Menstruation state
  bool _periodStarted = false;
  bool _periodEnded = false;
  bool _hasBleeding = false;
  FlowIntensity? _flowIntensity;
  BloodColor? _bloodColor;
  final _periodNotesController = TextEditingController();

  // Symptoms state
  final Set<SymptomType> _selectedSymptoms = {};
  final _customSymptomController = TextEditingController();

  // Mood state
  final Set<MoodType> _selectedMoods = {};

  // Additional notes state
  final _dailyNoteController = TextEditingController();

  // Track existing records so edits/removals sync cleanly
  DailyBleedingRecord? _existingBleeding;
  List<DailySymptom> _existingSymptoms = const [];
  List<MoodRecord> _existingMoods = const [];
  DailyNote? _existingNote;

  @override
  void dispose() {
    _periodNotesController.dispose();
    _customSymptomController.dispose();
    _dailyNoteController.dispose();
    super.dispose();
  }

  void _hydrateFromExisting({
    required DailyBleedingRecord? bleeding,
    required List<DailySymptom> symptoms,
    required List<MoodRecord> moods,
    required List<DailyNote> notes,
    required bool isPeriodStartDay,
    required bool isPeriodEndDay,
  }) {
    if (_initialized) return;
    _initialized = true;

    _existingBleeding = bleeding;
    _existingSymptoms = symptoms;
    _existingMoods = moods;
    _existingNote = notes.isNotEmpty ? notes.first : null;

    if (bleeding != null) {
      _hasBleeding = true;
      _periodStarted = isPeriodStartDay;
      _periodEnded = isPeriodEndDay;
      _flowIntensity = FlowIntensity.fromKey(bleeding.flowIntensity);
      _bloodColor = BloodColor.fromKey(bleeding.bloodColor);
      _periodNotesController.text = bleeding.notes ?? '';
    }

    for (final s in symptoms) {
      final type = SymptomType.fromKey(s.symptomType);
      _selectedSymptoms.add(type);
      if (type == SymptomType.other && (s.notes?.trim().isNotEmpty ?? false)) {
        _customSymptomController.text = s.notes!.trim();
      }
    }

    for (final m in moods) {
      _selectedMoods.add(MoodType.fromKey(m.mood));
    }

    if (_existingNote != null) {
      _dailyNoteController.text = _existingNote!.content;
    }
  }

  bool get _hasAnyExistingRecord =>
      _existingBleeding != null ||
      _existingSymptoms.isNotEmpty ||
      _existingMoods.isNotEmpty ||
      _existingNote != null;

  Future<void> _save() async {
    if (_saving) return;
    if (FloraDateUtils.isFutureDate(widget.date)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'You can only record information for today or previous dates.',
            ),
          ),
        );
      }
      return;
    }

    setState(() => _saving = true);
    try {
      final periodRepo = ref.read(periodRepositoryProvider);
      final trackingRepo = ref.read(trackingRepositoryProvider);

      // 1. Menstruation
      final wantsBleeding = _hasBleeding ||
          _periodStarted ||
          _periodEnded ||
          _flowIntensity != null ||
          _bloodColor != null;

      if (wantsBleeding) {
        final periodNoteText = _periodNotesController.text.trim();
        await periodRepo.logIndividualDay(
          date: widget.date,
          bleedingStatus: BleedingStatus.actualBleeding,
          flowIntensity: _flowIntensity,
          bloodColor: _bloodColor,
          updateBloodColor: true,
          notes: periodNoteText.isEmpty ? null : periodNoteText,
          isOngoing: _periodStarted && !_periodEnded,
          updateExisting: true,
          keepSeparateOnGap: true,
        );
      } else if (_existingBleeding != null) {
        await periodRepo.deleteDailyRecord(_existingBleeding!.id);
      }

      // 2. Symptoms (sync diff)
      final existingBySymptom = <SymptomType, DailySymptom>{
        for (final s in _existingSymptoms) SymptomType.fromKey(s.symptomType): s,
      };
      for (final entry in existingBySymptom.entries) {
        if (!_selectedSymptoms.contains(entry.key)) {
          await trackingRepo.deleteSymptom(entry.value.id);
        }
      }
      final customText = _customSymptomController.text.trim();
      final toAddSymptoms = <SymptomType>[];
      for (final s in _selectedSymptoms) {
        final existing = existingBySymptom[s];
        if (existing == null) {
          if (s == SymptomType.other) {
            await trackingRepo.addSymptom(
              date: widget.date,
              symptomType: SymptomType.other,
              notes: customText.isEmpty ? null : customText,
            );
          } else {
            toAddSymptoms.add(s);
          }
        } else if (s == SymptomType.other &&
            (existing.notes ?? '') != customText) {
          await trackingRepo.updateSymptom(
            id: existing.id,
            notes: customText,
          );
        }
      }
      if (toAddSymptoms.isNotEmpty) {
        await trackingRepo.addSymptoms(
          date: widget.date,
          symptomTypes: toAddSymptoms,
        );
      }

      // 3. Moods (sync diff)
      final existingByMood = <MoodType, MoodRecord>{
        for (final m in _existingMoods) MoodType.fromKey(m.mood): m,
      };
      for (final entry in existingByMood.entries) {
        if (!_selectedMoods.contains(entry.key)) {
          await trackingRepo.deleteMood(entry.value.id);
        }
      }
      final toAddMoods =
          _selectedMoods.where((m) => !existingByMood.containsKey(m)).toList();
      if (toAddMoods.isNotEmpty) {
        await trackingRepo.logMoods(
          date: widget.date,
          moods: toAddMoods,
        );
      }

      // 4. Additional notes
      final noteText = _dailyNoteController.text.trim();
      if (noteText.isNotEmpty) {
        await trackingRepo.saveNote(
          date: widget.date,
          content: noteText,
          existingId: _existingNote?.id,
        );
      } else if (_existingNote != null) {
        await trackingRepo.deleteNote(_existingNote!.id);
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Saved entries for ${FloraDateUtils.formatMedium(widget.date)}.',
            ),
          ),
        );
      }
    } on FloraException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _clearDay() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final periodRepo = ref.read(periodRepositoryProvider);
      final trackingRepo = ref.read(trackingRepositoryProvider);

      if (_existingBleeding != null) {
        await periodRepo.deleteDailyRecord(_existingBleeding!.id);
      }
      for (final s in _existingSymptoms) {
        await trackingRepo.deleteSymptom(s.id);
      }
      for (final m in _existingMoods) {
        await trackingRepo.deleteMood(m.id);
      }
      if (_existingNote != null) {
        await trackingRepo.deleteNote(_existingNote!.id);
      }
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Cleared entries for ${FloraDateUtils.formatMedium(widget.date)}.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final iso = FloraDateUtils.toIsoDate(widget.date);
    final dailyRecords =
        ref.watch(allDailyBleedingProvider).asData?.value ?? const [];
    final periods = ref.watch(periodsWithDaysProvider).asData?.value ?? const [];
    final allSymptoms = ref.watch(allSymptomsProvider).asData?.value ?? const [];
    final allMoods = ref.watch(allMoodsProvider).asData?.value ?? const [];
    final allNotes = ref.watch(allNotesProvider).asData?.value ?? const [];

    DailyBleedingRecord? bleeding;
    for (final rec in dailyRecords) {
      if (rec.date == iso &&
          rec.bleedingStatus == BleedingStatus.actualBleeding.storageKey) {
        bleeding = rec;
        break;
      }
    }
    final isStartDay = periods.any(
      (p) => FloraDateUtils.isSameDay(p.startDate, widget.date),
    );
    final isEndDay = periods.any(
      (p) =>
          p.endDate != null &&
          FloraDateUtils.isSameDay(p.endDate, widget.date),
    );

    _hydrateFromExisting(
      bleeding: bleeding,
      symptoms: allSymptoms.where((s) => s.date == iso).toList(),
      moods: allMoods.where((m) => m.date == iso).toList(),
      notes: allNotes.where((n) => n.date == iso).toList(),
      isPeriodStartDay: isStartDay,
      isPeriodEndDay: isEndDay,
    );

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final viewInsets = MediaQuery.viewInsetsOf(context);

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Logging for ${FloraDateUtils.formatLong(widget.date)}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'All categories are optional — tap to select and save.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Menstruation
                    Text(
                      'Menstruation',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilterChip(
                          label: const Text('Period started'),
                          selected: _periodStarted,
                          onSelected: (v) => setState(() {
                            _periodStarted = v;
                            if (v) {
                              _hasBleeding = true;
                              _periodEnded = false;
                            } else if (!_periodEnded &&
                                _flowIntensity == null &&
                                _bloodColor == null) {
                              _hasBleeding = false;
                            }
                          }),
                        ),
                        FilterChip(
                          label: const Text('Period ended'),
                          selected: _periodEnded,
                          onSelected: (v) => setState(() {
                            _periodEnded = v;
                            if (v) {
                              _hasBleeding = true;
                              _periodStarted = false;
                            } else if (!_periodStarted &&
                                _flowIntensity == null &&
                                _bloodColor == null) {
                              _hasBleeding = false;
                            }
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Flow intensity',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: FlowIntensity.values.map((flow) {
                        final selected = _flowIntensity == flow;
                        return ChoiceChip(
                          label: Text(flow.label),
                          selected: selected,
                          onSelected: (v) => setState(() {
                            _flowIntensity = v ? flow : null;
                            if (v) _hasBleeding = true;
                          }),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    BloodColorPickerSection(
                      selectedColor: _bloodColor,
                      compact: true,
                      onChanged: (color) => setState(() {
                        _bloodColor = color;
                        if (color != null) _hasBleeding = true;
                      }),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _periodNotesController,
                      maxLines: 1,
                      decoration: const InputDecoration(
                        hintText: 'Optional menstruation note',
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 2. Symptoms
                    Text(
                      'Symptoms',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: SymptomType.quickLogOptions.map((symptom) {
                        final selected = _selectedSymptoms.contains(symptom);
                        return FilterChip(
                          label: Text(
                            symptom.label,
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : (isDark
                                      ? FloraColors.eveningText
                                      : FloraColors.darkText),
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                          selected: selected,
                          onSelected: (v) => setState(() {
                            if (v) {
                              _selectedSymptoms.add(symptom);
                            } else {
                              _selectedSymptoms.remove(symptom);
                            }
                          }),
                        );
                      }).toList(),
                    ),
                    if (_selectedSymptoms.contains(SymptomType.other)) ...[
                      const SizedBox(height: 10),
                      TextField(
                        controller: _customSymptomController,
                        maxLines: 1,
                        decoration: const InputDecoration(
                          hintText: 'Describe other symptom...',
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),

                    // 3. Mood
                    Text(
                      'Mood',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: MoodType.quickLogOptions.map((mood) {
                        final selected = _selectedMoods.contains(mood);
                        return FilterChip(
                          label: Text(
                            mood.quickLogLabel,
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : (isDark
                                      ? FloraColors.eveningText
                                      : FloraColors.darkText),
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                          selected: selected,
                          onSelected: (v) => setState(() {
                            if (v) {
                              _selectedMoods.add(mood);
                            } else {
                              _selectedMoods.remove(mood);
                            }
                          }),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),

                    // 4. Additional notes
                    Text(
                      'Additional notes',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _dailyNoteController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        hintText: 'Add a short note for this day...',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Row(
                children: [
                  if (_hasAnyExistingRecord) ...[
                    TextButton(
                      onPressed: _saving ? null : _clearDay,
                      child: const Text('Clear Day'),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: _saving ? null : _save,
                      child: Text(_saving ? 'Saving...' : 'Save'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
