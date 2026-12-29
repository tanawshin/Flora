import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/flora_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/flora_card.dart';

enum TrackSection { symptoms, mood }

class SymptomMoodScreen extends ConsumerStatefulWidget {
  const SymptomMoodScreen({
    super.key,
    this.initialDate,
    this.initialSection,
  });

  final DateTime? initialDate;
  final TrackSection? initialSection;

  @override
  ConsumerState<SymptomMoodScreen> createState() => _SymptomMoodScreenState();
}

class _SymptomMoodScreenState extends ConsumerState<SymptomMoodScreen> {
  late DateTime _selectedDate;
  final Set<SymptomType> _selectedSymptoms = {SymptomType.cramps};
  int _symptomSeverity = 3;
  final _symptomNotesController = TextEditingController();

  final Set<MoodType> _selectedMoods = {MoodType.calm};
  int _moodIntensity = 3;
  final _moodNotesController = TextEditingController();

  final _dailyNoteController = TextEditingController();
  final _scrollController = ScrollController();
  final _moodSectionKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _selectedDate = FloraDateUtils.dateOnly(
      widget.initialDate ?? FloraDateUtils.today(),
    );
    _scheduleSectionScroll(widget.initialSection);
  }

  @override
  void didUpdateWidget(covariant SymptomMoodScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialDate != null) {
      final incomingDate = FloraDateUtils.dateOnly(widget.initialDate!);
      if (incomingDate != _selectedDate) {
        _selectedDate = incomingDate;
      }
    }
    if (widget.initialSection != null) {
      _scheduleSectionScroll(widget.initialSection);
    }
  }

  void _scheduleSectionScroll(TrackSection? section) {
    if (section == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (section == TrackSection.mood) {
        final ctx = _moodSectionKey.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
          );
        }
      } else if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _symptomNotesController.dispose();
    _moodNotesController.dispose();
    _dailyNoteController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  IconData _moodFloralIcon(MoodType mood) {
    return switch (mood) {
      MoodType.happy => Icons.wb_sunny_outlined,
      MoodType.good => Icons.sentiment_satisfied_outlined,
      MoodType.neutral => Icons.sentiment_neutral_outlined,
      MoodType.calm => Icons.spa_outlined,
      MoodType.energetic => Icons.bolt_outlined,
      MoodType.sad => Icons.water_drop_outlined,
      MoodType.anxious => Icons.air_outlined,
      MoodType.irritated => Icons.flash_on_outlined,
      MoodType.stressed => Icons.waves_outlined,
      MoodType.lowEnergy => Icons.battery_2_bar_outlined,
      MoodType.sensitive => Icons.favorite_border_rounded,
      MoodType.tired => Icons.nights_stay_outlined,
      MoodType.other => Icons.local_florist_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final iso = FloraDateUtils.toIsoDate(_selectedDate);
    final allSymptoms = ref.watch(allSymptomsProvider).asData?.value ?? const [];
    final allMoods = ref.watch(allMoodsProvider).asData?.value ?? const [];
    final allNotes = ref.watch(allNotesProvider).asData?.value ?? const [];

    final daySymptoms = allSymptoms.where((s) => s.date == iso).toList();
    final dayMoods = allMoods.where((m) => m.date == iso).toList();
    final dayNotes = allNotes.where((n) => n.date == iso).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Symptoms, Mood & Notes')),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          FloraCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.calendar_today_outlined,
                color: FloraColors.deepViolet,
              ),
              title: const Text('Selected Date'),
              subtitle: Text(FloraDateUtils.formatWeekdayHeader(_selectedDate)),
              trailing: TextButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2015),
                    lastDate: FloraDateUtils.today(),
                  );
                  if (picked != null) {
                    setState(
                      () => _selectedDate = FloraDateUtils.dateOnly(picked),
                    );
                  }
                },
                child: const Text('Change'),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Daily Symptoms Card (multiple symptoms allowed per day)
          FloraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Symptoms',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Choose one or more symptoms for this day.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: SymptomType.values.map((s) {
                    final selected = _selectedSymptoms.contains(s);
                    final isDark =
                        Theme.of(context).brightness == Brightness.dark;
                    return FilterChip(
                      label: Text(
                        s.label,
                        style: TextStyle(
                          color: selected
                              ? Colors.white
                              : (isDark
                                  ? FloraColors.eveningText
                                  : FloraColors.darkText),
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                      selected: selected,
                      selectedColor: isDark
                          ? FloraColors.royalPurple
                          : FloraColors.deepViolet,
                      checkmarkColor: Colors.white,
                      onSelected: (isSelected) => setState(() {
                        if (isSelected) {
                          _selectedSymptoms.add(s);
                        } else {
                          _selectedSymptoms.remove(s);
                        }
                      }),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('Severity: '),
                    Expanded(
                      child: Slider(
                        value: _symptomSeverity.toDouble(),
                        min: 1,
                        max: 5,
                        divisions: 4,
                        label: '$_symptomSeverity / 5',
                        onChanged: (v) =>
                            setState(() => _symptomSeverity = v.round()),
                      ),
                    ),
                    Text('$_symptomSeverity/5'),
                  ],
                ),
                TextField(
                  controller: _symptomNotesController,
                  decoration: const InputDecoration(
                    labelText: 'Symptom notes (optional)',
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonalIcon(
                    onPressed: _selectedSymptoms.isEmpty
                        ? null
                        : () async {
                            final chosen = _selectedSymptoms.toList();
                            await ref
                                .read(trackingRepositoryProvider)
                                .addSymptoms(
                                  date: _selectedDate,
                                  symptomTypes: chosen,
                                  severity: _symptomSeverity,
                                  notes: _symptomNotesController.text,
                                );
                            _symptomNotesController.clear();
                            if (context.mounted) {
                              final labelText = chosen
                                  .map((s) => s.label)
                                  .join(', ');
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Added $labelText')),
                              );
                            }
                          },
                    icon: const Icon(Icons.add),
                    label: Text(
                      _selectedSymptoms.length > 1
                          ? 'Add Symptoms (${_selectedSymptoms.length})'
                          : 'Add Symptom',
                    ),
                  ),
                ),
                if (daySymptoms.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Divider(),
                  ...daySymptoms.map((s) {
                    final label = SymptomType.fromKey(s.symptomType).label;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('$label • Severity ${s.severity}/5'),
                      subtitle: s.notes != null ? Text(s.notes!) : null,
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => ref
                            .read(trackingRepositoryProvider)
                            .deleteSymptom(s.id),
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Mood Tracker Card
          FloraCard(
            key: _moodSectionKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily Moods',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Choose one or more moods for this day.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: MoodType.values.map((m) {
                    final selected = _selectedMoods.contains(m);
                    final isDark =
                        Theme.of(context).brightness == Brightness.dark;
                    return FilterChip(
                      avatar: Icon(
                        _moodFloralIcon(m),
                        size: 16,
                        color: selected
                            ? Colors.white
                            : (isDark
                                ? FloraColors.lavender
                                : FloraColors.deepViolet),
                      ),
                      label: Text(
                        m.label,
                        style: TextStyle(
                          color: selected
                              ? Colors.white
                              : (isDark
                                  ? FloraColors.eveningText
                                  : FloraColors.darkText),
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                      selected: selected,
                      selectedColor: isDark
                          ? FloraColors.royalPurple
                          : FloraColors.deepViolet,
                      checkmarkColor: Colors.white,
                      onSelected: (isSelected) => setState(() {
                        if (isSelected) {
                          _selectedMoods.add(m);
                        } else {
                          _selectedMoods.remove(m);
                        }
                      }),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('Intensity: '),
                    Expanded(
                      child: Slider(
                        value: _moodIntensity.toDouble(),
                        min: 1,
                        max: 5,
                        divisions: 4,
                        label: '$_moodIntensity / 5',
                        onChanged: (v) =>
                            setState(() => _moodIntensity = v.round()),
                      ),
                    ),
                    Text('$_moodIntensity/5'),
                  ],
                ),
                TextField(
                  controller: _moodNotesController,
                  decoration: const InputDecoration(
                    labelText: 'Mood note (optional)',
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonalIcon(
                    onPressed: _selectedMoods.isEmpty
                        ? null
                        : () async {
                            final chosen = _selectedMoods.toList();
                            await ref.read(trackingRepositoryProvider).logMoods(
                                  date: _selectedDate,
                                  moods: chosen,
                                  intensity: _moodIntensity,
                                  notes: _moodNotesController.text,
                                );
                            _moodNotesController.clear();
                            if (context.mounted) {
                              final labelText =
                                  chosen.map((m) => m.label).join(', ');
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Logged mood: $labelText'),
                                ),
                              );
                            }
                          },
                    icon: const Icon(Icons.local_florist_outlined),
                    label: Text(
                      _selectedMoods.length > 1
                          ? 'Save Moods (${_selectedMoods.length})'
                          : 'Save Mood',
                    ),
                  ),
                ),
                if (dayMoods.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Divider(),
                  ...dayMoods.map((m) {
                    final mood = MoodType.fromKey(m.mood);
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        _moodFloralIcon(mood),
                        color: FloraColors.dustyRose,
                      ),
                      title: Text('${mood.label} (${m.intensity}/5)'),
                      subtitle: m.notes != null ? Text(m.notes!) : null,
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => ref
                            .read(trackingRepositoryProvider)
                            .deleteMood(m.id),
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Daily Notes Card
          FloraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily Journal Note',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _dailyNoteController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Write a private note for this day...',
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      if (_dailyNoteController.text.trim().isEmpty) return;
                      await ref.read(trackingRepositoryProvider).saveNote(
                            date: _selectedDate,
                            content: _dailyNoteController.text,
                          );
                      _dailyNoteController.clear();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Note saved.')),
                        );
                      }
                    },
                    child: const Text('Save Note'),
                  ),
                ),
                if (dayNotes.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Divider(),
                  ...dayNotes.map(
                    (n) => ListTile(
                      contentPadding: EdgeInsets.zero,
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
              ],
            ),
          ),

          const SizedBox(height: 24),
          Text(
            'Recent Symptom & Mood Timeline',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          if (allSymptoms.isEmpty && allMoods.isEmpty)
            const FloraCard(
              child: Text('Your symptom and mood history will appear here.'),
            )
          else ...[
            ...allSymptoms.take(10).map((s) {
              final date = FloraDateUtils.parseIsoDate(s.date);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FloraCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.spa_outlined,
                        color: FloraColors.royalPurple,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${FloraDateUtils.formatMedium(date)} • ${SymptomType.fromKey(s.symptomType).label} (${s.severity}/5)',
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            ...allMoods.take(6).map((m) {
              final date = FloraDateUtils.parseIsoDate(m.date);
              final mood = MoodType.fromKey(m.mood);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FloraCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _moodFloralIcon(mood),
                        color: FloraColors.dustyRose,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${FloraDateUtils.formatMedium(date)} • Mood: ${mood.label} (${m.intensity}/5)',
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ],
        ),
      ),
    );
  }
}
