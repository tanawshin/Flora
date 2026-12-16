import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/flora_colors.dart';
import '../../core/errors/flora_exceptions.dart';
import '../../core/utils/date_utils.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/flora_botanical_art.dart';
import '../../shared/widgets/flora_card.dart';
import '../../shared/widgets/legacy_material_bridge.dart';

class _ImportedRangeDraft {
  _ImportedRangeDraft({
    required this.start,
    this.end,
    this.isOngoing = false,
    this.flowIntensity,
  });

  final DateTime start;
  final DateTime? end;
  final bool isOngoing;
  final FlowIntensity? flowIntensity;
}

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0; // 0: Welcome, 1: Profile & Rhythm, 2: Historical Import
  bool _saving = false;

  final _nameController = TextEditingController();
  final _cycleLengthController = TextEditingController();
  final _bleedingDurationController = TextEditingController();

  // Historical Data Import state (Method A & Method B)
  EntryMethod _importMethod = EntryMethod.dateRange;
  final List<_ImportedRangeDraft> _rangeDrafts = [];
  final Set<DateTime> _selectedIndividualDates = {};
  DateTime _focusedDay = FloraDateUtils.today();

  @override
  void dispose() {
    _nameController.dispose();
    _cycleLengthController.dispose();
    _bleedingDurationController.dispose();
    super.dispose();
  }

  Future<void> _connectGoogle() async {
    try {
      final account = await ref.read(googleAuthServiceProvider).signIn();
      await ref.read(profileRepositoryProvider).updateProfile(
            email: account.email,
            displayName: _nameController.text.trim().isEmpty
                ? account.displayName
                : null,
          );
      if (_nameController.text.trim().isEmpty && account.displayName != null) {
        _nameController.text = account.displayName!;
      }
      ref.invalidate(googleAccountProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Connected to ${account.email}')),
        );
      }
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    }
  }

  Future<void> _addDateRangeDialog() async {
    final now = FloraDateUtils.today();
    var start = FloraDateUtils.addDays(now, -28);
    var end = FloraDateUtils.addDays(now, -24);
    var isOngoing = false;
    FlowIntensity? flow = FlowIntensity.medium;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final duration = isOngoing
              ? null
              : FloraDateUtils.daysBetween(start, end) + 1;
          return AlertDialog(
            title: const Text('Add Historical Period Range'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Start Date'),
                    subtitle: Text(FloraDateUtils.formatLong(start)),
                    trailing: const Icon(Icons.calendar_today_outlined),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: start,
                        firstDate: DateTime(2015),
                        lastDate: now,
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
                    title: const Text('Ongoing period (no end date yet)'),
                    value: isOngoing,
                    onChanged: (v) => setDialogState(() => isOngoing = v),
                  ),
                  if (!isOngoing)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('End Date'),
                      subtitle: Text(FloraDateUtils.formatLong(end)),
                      trailing: const Icon(Icons.event_outlined),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: end,
                          firstDate: start,
                          lastDate: now,
                        );
                        if (picked != null) {
                          setDialogState(
                            () => end = FloraDateUtils.dateOnly(picked),
                          );
                        }
                      },
                    ),
                  const SizedBox(height: 8),
                  Text(
                    isOngoing
                        ? '${FloraDateUtils.formatMedium(start)} – Ongoing'
                        : '${FloraDateUtils.formatRange(start, end)} • $duration day(s) of bleeding',
                    style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                          color: FloraColors.deepViolet,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<FlowIntensity>(
                    initialValue: flow,
                    decoration: const InputDecoration(
                      labelText: 'Typical Flow (optional)',
                    ),
                    items: FlowIntensity.values
                        .map(
                          (f) => DropdownMenuItem(
                            value: f,
                            child: Text(f.label),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setDialogState(() => flow = v),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Add Period'),
              ),
            ],
          );
        },
      ),
    );

    if (saved == true) {
      // Check against existing drafts to prevent overlapping entries in staging list.
      final newEnd = isOngoing ? start : end;
      final overlaps = _rangeDrafts.any((existing) {
        final eEnd = existing.end ?? existing.start;
        return FloraDateUtils.daysBetween(existing.start, newEnd) >= 0 &&
            FloraDateUtils.daysBetween(start, eEnd) >= 0;
      });
      if (overlaps) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'This date range overlaps one already in your import list.',
              ),
            ),
          );
        }
        return;
      }

      setState(() {
        _rangeDrafts.add(
          _ImportedRangeDraft(
            start: start,
            end: isOngoing ? null : end,
            isOngoing: isOngoing,
            flowIntensity: flow,
          ),
        );
        _rangeDrafts.sort((a, b) => b.start.compareTo(a.start));
      });
    }
  }

  Future<void> _completeOnboarding() async {
    setState(() => _saving = true);
    try {
      final profileRepo = ref.read(profileRepositoryProvider);
      final periodRepo = ref.read(periodRepositoryProvider);

      final cycleLen = int.tryParse(_cycleLengthController.text.trim());
      final bleedLen = int.tryParse(_bleedingDurationController.text.trim());

      await profileRepo.updateProfile(
        displayName: _nameController.text.trim().isEmpty
            ? null
            : _nameController.text.trim(),
        preferredCycleLength: cycleLen,
        preferredBleedingDuration: bleedLen,
        onboardingCompleted: true,
      );

      // Import Method B ranges first (chronological order).
      final sortedDrafts = List<_ImportedRangeDraft>.from(_rangeDrafts)
        ..sort((a, b) => a.start.compareTo(b.start));
      for (final draft in sortedDrafts) {
        try {
          await periodRepo.logDateRange(
            startDate: draft.start,
            endDate: draft.end,
            flowIntensity: draft.flowIntensity,
            isOngoing: draft.isOngoing,
          );
        } on FloraException {
          // Skip duplicates/overlaps safely without inventing or discarding user intent.
        }
      }

      // Import Method A individual days (chronological order so consecutive days group cleanly).
      final sortedIndividual = _selectedIndividualDates.toList()
        ..sort((a, b) => a.compareTo(b));
      for (final day in sortedIndividual) {
        try {
          await periodRepo.logIndividualDay(
            date: day,
            bleedingStatus: BleedingStatus.actualBleeding,
            keepSeparateOnGap: true,
          );
        } on DuplicateBleedingDayException {
          // Already covered by an imported date range; no duplicate created.
        }
      }

      await ref.read(predictionRepositoryProvider).recalculateAndSave();

      if (mounted) {
        context.go('/home');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountAsync = ref.watch(googleAccountProvider);
    final account = accountAsync.asData?.value;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: FloraColors.softLavenderGradient,
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (_step > 0)
                          TextButton.icon(
                            onPressed: _saving
                                ? null
                                : () => setState(() => _step -= 1),
                            icon: const Icon(Icons.arrow_back_rounded),
                            label: const Text('Back'),
                          )
                        else
                          const SizedBox(width: 80),
                        Row(
                          children: List.generate(3, (i) {
                            final active = i == _step;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: active ? 24 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: active
                                    ? FloraColors.deepViolet
                                    : FloraColors.lightLavender,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            );
                          }),
                        ),
                        TextButton(
                          onPressed: _saving ? null : _completeOnboarding,
                          child: const Text('Skip'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: switch (_step) {
                          0 => _buildWelcomeStep(account),
                          1 => _buildProfileStep(),
                          _ => _buildImportStep(),
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeStep(dynamic account) {
    return SingleChildScrollView(
      key: const ValueKey('welcome_step'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 12),
          const FloraBotanicalLogo(size: 86),
          const SizedBox(height: 20),
          Text(
            AppConstants.appName,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: FloraColors.deepViolet,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            AppConstants.tagline,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: FloraColors.royalPurple,
                ),
          ),
          const SizedBox(height: 24),
          FloraCard(
            gradient: FloraColors.heroGradient,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FeatureRow(
                  icon: Icons.water_drop_outlined,
                  title: 'Flexible Period Tracking',
                  subtitle:
                      'Log bleeding day by day or enter complete historical date ranges effortlessly.',
                ),
                const SizedBox(height: 14),
                _FeatureRow(
                  icon: Icons.auto_awesome_outlined,
                  title: 'Personalized Predictions',
                  subtitle:
                      'On-device Weighted Moving Average predictions rooted solely in your real history.',
                ),
                const SizedBox(height: 14),
                _FeatureRow(
                  icon: Icons.spa_outlined,
                  title: 'Symptoms & Daily Mood',
                  subtitle:
                      'Track cramps, energy, moods, and notes in one calming botanical space.',
                ),
                const SizedBox(height: 14),
                _FeatureRow(
                  icon: Icons.lock_outline_rounded,
                  title: 'Local-First & Encrypted Cloud Backup',
                  subtitle:
                      'Your data lives privately on your device. Optional Google Drive sync uses AES-256-GCM encryption.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => setState(() => _step = 1),
              child: const Text('Get Started'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: account == null ? _connectGoogle : null,
              icon: const Icon(Icons.cloud_outlined),
              label: Text(
                account != null
                    ? 'Connected: ${account.email}'
                    : 'Connect Google Account (Optional)',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileStep() {
    return SingleChildScrollView(
      key: const ValueKey('profile_step'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Make Flora yours',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Everything here is optional. Flora never fabricates cycle predictions from guesses—only from periods you log.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: FloraColors.secondaryText,
                ),
          ),
          const SizedBox(height: 20),
          FloraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name or nickname (optional)',
                    hintText: 'e.g., Maya',
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _cycleLengthController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Typical cycle length in days (optional)',
                    hintText: 'e.g., 28',
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _bleedingDurationController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Typical bleeding duration in days (optional)',
                    hintText: 'e.g., 5',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => setState(() => _step = 2),
              child: const Text('Continue to History Import'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImportStep() {
    final today = FloraDateUtils.today();
    return SingleChildScrollView(
      key: const ValueKey('import_step'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Add Past Periods (Optional)',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Enter multiple previous periods using Date Ranges or tap Individual Days on the calendar. Both produce identical prediction inputs.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: FloraColors.secondaryText,
                ),
          ),
          const SizedBox(height: 16),
          SegmentedButton<EntryMethod>(
            segments: const [
              ButtonSegment(
                value: EntryMethod.dateRange,
                label: Text('Date Range'),
                icon: Icon(Icons.date_range_outlined),
              ),
              ButtonSegment(
                value: EntryMethod.individual,
                label: Text('Individual Days'),
                icon: Icon(Icons.touch_app_outlined),
              ),
            ],
            selected: {_importMethod},
            onSelectionChanged: (s) =>
                setState(() => _importMethod = s.first),
          ),
          const SizedBox(height: 16),
          if (_importMethod == EntryMethod.dateRange) ...[
            FloraCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Imported Period Ranges (${_rangeDrafts.length})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      FilledButton.tonalIcon(
                        onPressed: _addDateRangeDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Range'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_rangeDrafts.isEmpty)
                    Text(
                      'Tap "Add Range" to import historical periods (for example: Jan 1–5, Jan 29–Feb 3, Feb 28–Mar 4).',
                      style: Theme.of(context).textTheme.bodySmall,
                    )
                  else
                    ..._rangeDrafts.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final draft = entry.value;
                      final daysCount = draft.end == null
                          ? null
                          : FloraDateUtils.daysBetween(
                                draft.start,
                                draft.end!,
                              ) +
                              1;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          backgroundColor: FloraColors.deepViolet,
                          foregroundColor: FloraColors.warmWhite,
                          child: Icon(Icons.water_drop, size: 18),
                        ),
                        title: Text(
                          FloraDateUtils.formatRange(draft.start, draft.end),
                        ),
                        subtitle: Text(
                          daysCount != null
                              ? '$daysCount days of bleeding'
                              : 'Ongoing period',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () =>
                              setState(() => _rangeDrafts.removeAt(idx)),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ] else ...[
            FloraCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LegacyMaterialBridge(
                    child: TableCalendar<void>(
                      firstDay: DateTime(2015, 1, 1),
                      lastDay: today,
                      focusedDay: _focusedDay,
                      availableCalendarFormats: const {
                        CalendarFormat.month: 'Month',
                      },
                      selectedDayPredicate: (day) => _selectedIndividualDates
                          .any((d) => FloraDateUtils.isSameDay(d, day)),
                      onDaySelected: (selected, focused) {
                        final normalized = FloraDateUtils.dateOnly(selected);
                        setState(() {
                          _focusedDay = focused;
                          if (_selectedIndividualDates.any(
                            (d) => FloraDateUtils.isSameDay(d, normalized),
                          )) {
                            _selectedIndividualDates.removeWhere(
                              (d) => FloraDateUtils.isSameDay(d, normalized),
                            );
                          } else {
                            _selectedIndividualDates.add(normalized);
                          }
                        });
                      },
                      calendarStyle: const CalendarStyle(
                        selectedDecoration: BoxDecoration(
                          color: FloraColors.deepViolet,
                          shape: BoxShape.circle,
                        ),
                        todayDecoration: BoxDecoration(
                          border: Border.fromBorderSide(
                            BorderSide(color: FloraColors.royalPurple, width: 1.5),
                          ),
                          shape: BoxShape.circle,
                        ),
                        todayTextStyle: TextStyle(color: FloraColors.darkText),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Selected ${_selectedIndividualDates.length} bleeding day(s). Consecutive days automatically group into one menstrual episode.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _saving ? null : _completeOnboarding,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: FloraColors.warmWhite,
                      ),
                    )
                  : const Text('Finish & Open Flora'),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: FloraColors.warmWhite,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: FloraColors.deepViolet, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
