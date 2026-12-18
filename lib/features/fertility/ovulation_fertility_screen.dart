import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_utils.dart';
import '../../fertility/fertility_models.dart';
import '../../fertility/fertility_theme_config.dart';
import '../../shared/providers/app_providers.dart';
import 'widgets/fertility_widgets.dart';

/// Dedicated Reproductive Health module for optional Ovulation & Fertility
/// tracking, styled strictly in the independent Peach & Terracotta theme.
class OvulationFertilityScreen extends ConsumerStatefulWidget {
  const OvulationFertilityScreen({super.key, this.initialDate});

  final DateTime? initialDate;

  @override
  ConsumerState<OvulationFertilityScreen> createState() =>
      _OvulationFertilityScreenState();
}

class _OvulationFertilityScreenState
    extends ConsumerState<OvulationFertilityScreen> {
  late int _tabIndex;
  late DateTime _selectedDate;
  String? _editingObservationId;

  final _bbtCtrl = TextEditingController();
  BbtUnit _bbtUnit = BbtUnit.celsius;
  String? _measurementTime;

  CervicalMucusType? _cervicalMucus;
  final _customMucusCtrl = TextEditingController();

  OvulationTestResult? _ovulationTest;
  final Set<OvulationSymptomType> _selectedSymptoms = {};
  final _notesCtrl = TextEditingController();

  String? _bbtError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialDate != null ? 1 : 0;
    _selectedDate = FloraDateUtils.dateOnly(
      widget.initialDate ?? FloraDateUtils.today(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDateIntoForm(_selectedDate);
    });
  }

  @override
  void dispose() {
    _bbtCtrl.dispose();
    _customMucusCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadDateIntoForm(DateTime date) async {
    final existing =
        await ref.read(fertilityRepositoryProvider).getObservationForDate(date);
    if (!mounted) return;
    setState(() {
      _selectedDate = FloraDateUtils.dateOnly(date);
      _bbtError = null;
      if (existing != null) {
        _populateFromModel(existing);
      } else {
        _editingObservationId = null;
        _bbtCtrl.clear();
        _measurementTime = null;
        _cervicalMucus = null;
        _customMucusCtrl.clear();
        _ovulationTest = null;
        _selectedSymptoms.clear();
        _notesCtrl.clear();
      }
    });
  }

  void _populateFromModel(FertilityObservationModel obs) {
    _editingObservationId = obs.id;
    _selectedDate = obs.date;
    _bbtUnit = obs.bbtUnit;
    _bbtCtrl.text =
        obs.bbtValue != null ? obs.bbtValue!.toStringAsFixed(2) : '';
    _measurementTime = obs.bbtMeasurementTime;
    _cervicalMucus = obs.cervicalMucus;
    _customMucusCtrl.text = obs.cervicalMucusCustom ?? '';
    _ovulationTest = obs.ovulationTestResult;
    _selectedSymptoms
      ..clear()
      ..addAll(obs.ovulationSymptoms);
    _notesCtrl.text = obs.notes ?? '';
    _bbtError = null;
  }

  void _switchUnit(BbtUnit nextUnit) {
    if (_bbtUnit == nextUnit) return;
    final raw = double.tryParse(_bbtCtrl.text.trim());
    setState(() {
      if (raw != null && _bbtUnit.isPlausible(raw)) {
        final celsius = _bbtUnit.toCelsius(raw);
        final converted = nextUnit.fromCelsius(celsius);
        _bbtCtrl.text = converted.toStringAsFixed(2);
      }
      _bbtUnit = nextUnit;
      _bbtError = null;
    });
  }

  Future<void> _pickDate(BuildContext themedCtx) async {
    final picked = await showFertilityDatePicker(
      themedCtx,
      initialDate: _selectedDate,
      firstDate: DateTime(2015, 1, 1),
      lastDate: FloraDateUtils.today().add(const Duration(days: 30)),
    );
    if (picked != null) {
      await _loadDateIntoForm(picked);
    }
  }

  Future<void> _pickTime(BuildContext themedCtx) async {
    TimeOfDay initial = const TimeOfDay(hour: 7, minute: 0);
    if (_measurementTime != null && _measurementTime!.contains(':')) {
      final parts = _measurementTime!.split(':');
      final h = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      if (h != null && m != null) {
        initial = TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
      }
    }
    final picked = await showFertilityTimePicker(
      themedCtx,
      initialTime: initial,
    );
    if (picked != null && mounted) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      setState(() => _measurementTime = '$hh:$mm');
    }
  }

  Future<void> _saveObservation(BuildContext themedCtx) async {
    final rawBbt = _bbtCtrl.text.trim();
    double? parsedBbt;
    if (rawBbt.isNotEmpty) {
      parsedBbt = double.tryParse(rawBbt);
      if (parsedBbt == null || !_bbtUnit.isPlausible(parsedBbt)) {
        setState(() {
          _bbtError = _bbtUnit == BbtUnit.celsius
              ? 'Enter a valid temperature (34.5–40.5 °C).'
              : 'Enter a valid temperature (94.1–104.9 °F).';
        });
        return;
      }
    }

    if (parsedBbt == null &&
        _cervicalMucus == null &&
        _ovulationTest == null &&
        _selectedSymptoms.isEmpty &&
        _notesCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(themedCtx).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter at least one BBT, cervical mucus, ovulation test, symptom, or note.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _saving = true;
      _bbtError = null;
    });
    try {
      await ref.read(fertilityRepositoryProvider).saveObservation(
            id: _editingObservationId,
            date: _selectedDate,
            bbtValue: parsedBbt,
            bbtUnit: _bbtUnit,
            bbtMeasurementTime: _measurementTime,
            cervicalMucus: _cervicalMucus,
            cervicalMucusCustom: _customMucusCtrl.text,
            ovulationTestResult: _ovulationTest,
            ovulationSymptoms: _selectedSymptoms.toList(),
            notes: _notesCtrl.text,
          );
      if (mounted && themedCtx.mounted) {
        ScaffoldMessenger.of(themedCtx).showSnackBar(
          SnackBar(
            content: Text(
              'Fertility observation saved for ${FloraDateUtils.formatMedium(_selectedDate)}.',
            ),
          ),
        );
        await _loadDateIntoForm(_selectedDate);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmDelete(
    BuildContext themedCtx,
    FertilityObservationModel obs,
  ) async {
    final confirmed = await showDialog<bool>(
      context: themedCtx,
      builder: (ctx) => FertilityDialog(
        title: 'Delete Fertility Observation?',
        icon: Icons.delete_outline,
        content: Text(
          'Remove your fertility log for ${FloraDateUtils.formatMedium(obs.date)}?',
        ),
        actions: [
          FertilityDialogAction(
            label: 'Cancel',
            style: FertilityDialogActionStyle.text,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          FertilityDialogAction(
            label: 'Delete',
            style: FertilityDialogActionStyle.destructive,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(fertilityRepositoryProvider).deleteObservation(obs.id);
      if (mounted) {
        if (_editingObservationId == obs.id) {
          await _loadDateIntoForm(_selectedDate);
        }
        if (mounted && themedCtx.mounted) {
          ScaffoldMessenger.of(themedCtx).showSnackBar(
            const SnackBar(content: Text('Fertility observation removed.')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final estimate = ref.watch(currentFertilityEstimateProvider);
    final observations =
        ref.watch(fertilityObservationsProvider).asData?.value ?? const [];

    return FertilityThemeScope(
      child: Builder(
        builder: (themedCtx) => Scaffold(
          appBar: AppBar(
            leading: IconButton(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () {
                if (themedCtx.canPop()) {
                  themedCtx.pop();
                } else {
                  themedCtx.go('/home');
                }
              },
            ),
            title: const Text('Ovulation & Fertility'),
          ),
          bottomNavigationBar: FertilityBottomNavBar(
            selectedIndex: _tabIndex,
            onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
          ),
          body: IndexedStack(
            index: _tabIndex,
            children: [
              _buildOverviewTab(themedCtx, estimate, observations),
              _buildLogTab(themedCtx),
              _buildPhasesTab(themedCtx, estimate),
              _buildHistoryTab(themedCtx, observations),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewTab(
    BuildContext context,
    FertilityEstimate estimate,
    List<FertilityObservationModel> observations,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final badgeBg = isDark
        ? FertilityColors.darkHighlightBackground
        : FertilityColors.lightHighlightBackground;
    final badgeIconColor = isDark
        ? FertilityColors.darkActiveSelection
        : FertilityColors.lightActiveSelection;
    final primaryAccent = isDark
        ? FertilityColors.darkPrimaryAccent
        : FertilityColors.lightActiveSelection;
    final secondaryAccent = isDark
        ? FertilityColors.darkSecondaryAccent
        : FertilityColors.lightPrimaryAccent;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        FertilityCard(
          softPeach: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.wb_twilight_rounded,
                      color: badgeIconColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Current Phase Estimate',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          estimate.currentPhase.title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                estimate.currentPhase.explanation,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 14),
              if (estimate.insufficientData) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark
                        ? FertilityColors.darkBackground
                        : FertilityColors.lightCardBackground,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark
                          ? FertilityColors.darkBorder
                          : FertilityColors.lightBorder,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        estimate.emptyStateReason ??
                            'Not enough cycle history yet.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => context.go('/log'),
                            icon:
                                const Icon(Icons.water_drop_outlined, size: 18),
                            label: const Text('Log Period History'),
                          ),
                          FilledButton.icon(
                            onPressed: () => setState(() => _tabIndex = 1),
                            icon:
                                const Icon(Icons.thermostat_outlined, size: 18),
                            label: const Text('Record BBT / Mucus'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ] else ...[
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _MetricTile(
                      label: 'Estimated Ovulation Date',
                      value: FloraDateUtils.formatMedium(
                        estimate.estimatedOvulationDate!,
                      ),
                      icon: Icons.auto_awesome_outlined,
                      accentColor: primaryAccent,
                    ),
                    _MetricTile(
                      label: 'Estimated Fertile Window',
                      value:
                          '${FloraDateUtils.formatMedium(estimate.fertileWindowStart!)} – ${FloraDateUtils.formatMedium(estimate.fertileWindowEnd!)}',
                      icon: Icons.date_range_outlined,
                      accentColor: primaryAccent,
                    ),
                    _MetricTile(
                      label: 'Follicular Phase (Est.)',
                      value:
                          '${FloraDateUtils.formatMedium(estimate.follicularPhaseStart!)} – ${FloraDateUtils.formatMedium(estimate.follicularPhaseEnd!)}',
                      icon: Icons.trending_up_rounded,
                      accentColor: secondaryAccent,
                    ),
                    _MetricTile(
                      label: 'Luteal Phase (Est.)',
                      value:
                          '${FloraDateUtils.formatMedium(estimate.lutealPhaseStart!)} – ${FloraDateUtils.formatMedium(estimate.lutealPhaseEnd!)}',
                      icon: Icons.thermostat_outlined,
                      accentColor: secondaryAccent,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  estimate.guidanceSummary,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark
                          ? FertilityColors.darkBorder
                          : FertilityColors.lightBorder,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Uncertainty: ${estimate.uncertaintyLevel.label}',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: primaryAccent,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        estimate.uncertaintyExplanation,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                estimate.scientificLimitationNotice,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => setState(() => _tabIndex = 1),
                  icon: const Icon(Icons.thermostat_outlined),
                  label: const Text('Log BBT, Cervical Mucus or LH Test'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        FertilityCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Retrospective Biological Patterns',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Kept distinct from calendar-predicted ovulation. Retrospective signs reflect observations you recorded.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              if (estimate.retrospectivePossibleOvulationDate != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: primaryAccent),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Retrospective Possible Ovulation: ${FloraDateUtils.formatMedium(estimate.retrospectivePossibleOvulationDate!)}',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: primaryAccent,
                            ),
                      ),
                      if (estimate.retrospectiveBasis != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          estimate.retrospectiveBasis!,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Text(
                estimate.bbtShiftSummary?.explanation ??
                    'No BBT readings recorded yet.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (estimate.recentPositiveLhDate != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Latest positive ovulation (LH) test: ${FloraDateUtils.formatMedium(estimate.recentPositiveLhDate!)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              if (estimate.recentPeakMucusDate != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Latest fertile cervical mucus observation: ${FloraDateUtils.formatMedium(estimate.recentPeakMucusDate!)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              _buildBbtTrendChart(context, observations),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLogTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        FertilityCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _editingObservationId != null
                          ? 'Update Fertility Observation'
                          : 'Log Fertility Observation',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _pickDate(context),
                    icon: const Icon(Icons.calendar_today_outlined, size: 16),
                    label: Text(FloraDateUtils.formatMedium(_selectedDate)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Basal Body Temperature (BBT)',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('°C (Celsius)'),
                    selected: _bbtUnit == BbtUnit.celsius,
                    onSelected: (_) => _switchUnit(BbtUnit.celsius),
                  ),
                  ChoiceChip(
                    label: const Text('°F (Fahrenheit)'),
                    selected: _bbtUnit == BbtUnit.fahrenheit,
                    onSelected: (_) => _switchUnit(BbtUnit.fahrenheit),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _bbtCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'BBT Reading (${_bbtUnit.symbol})',
                        hintText: _bbtUnit == BbtUnit.celsius
                            ? 'e.g., 36.45'
                            : 'e.g., 97.60',
                        errorText: _bbtError,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _pickTime(context),
                        icon: const Icon(Icons.schedule_outlined, size: 18),
                        label: Text(_measurementTime ?? 'Time'),
                      ),
                      if (_measurementTime != null)
                        TextButton(
                          onPressed: () =>
                              setState(() => _measurementTime = null),
                          child: const Text('Clear time'),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Cervical Mucus Observation',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: CervicalMucusType.values.map((m) {
                  final selected = _cervicalMucus == m;
                  return ChoiceChip(
                    label: Text(m.label),
                    selected: selected,
                    onSelected: (_) => setState(
                      () => _cervicalMucus = selected ? null : m,
                    ),
                  );
                }).toList(),
              ),
              if (_cervicalMucus != null) ...[
                const SizedBox(height: 6),
                Text(
                  _cervicalMucus!.description,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              if (_cervicalMucus == CervicalMucusType.custom) ...[
                const SizedBox(height: 8),
                TextField(
                  controller: _customMucusCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Describe cervical mucus observation',
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                'Ovulation Test (LH) Result (Optional)',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: OvulationTestResult.values.map((t) {
                  final selected = _ovulationTest == t;
                  return ChoiceChip(
                    label: Text(t.label),
                    selected: selected,
                    onSelected: (_) => setState(
                      () => _ovulationTest = selected ? null : t,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text(
                'Ovulation-Related Symptoms (Optional)',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: OvulationSymptomType.values.map((s) {
                  final selected = _selectedSymptoms.contains(s);
                  return FilterChip(
                    label: Text(s.label),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        if (selected) {
                          _selectedSymptoms.remove(s);
                        } else {
                          _selectedSymptoms.add(s);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _notesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Personal Notes (Optional)',
                  hintText: 'Sleep disruption, illness, stress, or extra context',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : () => _saveObservation(context),
                  icon: const Icon(Icons.check_rounded),
                  label: Text(
                    _editingObservationId != null
                        ? 'Update Observation'
                        : 'Save Fertility Observation',
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPhasesTab(BuildContext context, FertilityEstimate estimate) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final phases = [
      (
        ReproductivePhase.menstrual,
        Icons.water_drop_outlined,
        isDark
            ? FertilityColors.darkSecondaryAccent
            : FertilityColors.lightPrimaryAccent,
        null,
      ),
      (
        ReproductivePhase.follicular,
        Icons.trending_up_rounded,
        isDark
            ? FertilityColors.darkSecondaryAccent
            : FertilityColors.lightSecondaryAccent,
        estimate.follicularPhaseStart != null &&
                estimate.follicularPhaseEnd != null
            ? '${FloraDateUtils.formatMedium(estimate.follicularPhaseStart!)} – ${FloraDateUtils.formatMedium(estimate.follicularPhaseEnd!)}'
            : null,
      ),
      (
        ReproductivePhase.ovulatoryWindow,
        Icons.auto_awesome_outlined,
        isDark
            ? FertilityColors.darkActiveSelection
            : FertilityColors.lightActiveSelection,
        estimate.fertileWindowStart != null && estimate.fertileWindowEnd != null
            ? '${FloraDateUtils.formatMedium(estimate.fertileWindowStart!)} – ${FloraDateUtils.formatMedium(estimate.fertileWindowEnd!)}'
            : null,
      ),
      (
        ReproductivePhase.luteal,
        Icons.thermostat_outlined,
        isDark
            ? FertilityColors.darkPrimaryAccent
            : FertilityColors.lightPrimaryAccent,
        estimate.lutealPhaseStart != null && estimate.lutealPhaseEnd != null
            ? '${FloraDateUtils.formatMedium(estimate.lutealPhaseStart!)} – ${FloraDateUtils.formatMedium(estimate.lutealPhaseEnd!)}'
            : null,
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        FertilityCard(
          highlighted: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Understanding Cycle Phases',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                estimate.scientificLimitationNotice,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final entry in phases) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: FertilityCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundColor: entry.$3.withValues(alpha: 0.18),
                    foregroundColor: entry.$3,
                    child: Icon(entry.$2, size: 19),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.$1.title,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        if (entry.$4 != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Estimated: ${entry.$4!}',
                            style:
                                Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: entry.$3,
                                      fontWeight: FontWeight.w700,
                                    ),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Text(
                          entry.$1.explanation,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildHistoryTab(
    BuildContext context,
    List<FertilityObservationModel> observations,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text(
          'Observation History (${observations.length})',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 10),
        if (observations.isEmpty)
          FertilityCard(
            softPeach: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No BBT, cervical mucus, or ovulation test observations recorded yet. Tracking is completely optional.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => setState(() => _tabIndex = 1),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add First Observation'),
                ),
              ],
            ),
          )
        else
          ...observations.map((obs) {
            final details = <String>[
              if (obs.formattedBbt != null)
                'BBT: ${obs.formattedBbt!}${obs.bbtMeasurementTime != null ? ' @ ${obs.bbtMeasurementTime}' : ''}',
              if (obs.cervicalMucusDisplay != null)
                'Mucus: ${obs.cervicalMucusDisplay!}',
              if (obs.ovulationTestResult != null)
                'LH Test: ${obs.ovulationTestResult!.label}',
              if (obs.ovulationSymptoms.isNotEmpty)
                'Symptoms: ${obs.ovulationSymptoms.map((e) => e.label).join(', ')}',
              if (obs.notes != null) 'Notes: ${obs.notes!}',
            ];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FertilityCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      backgroundColor: isDark
                          ? FertilityColors.darkHighlightBackground
                          : FertilityColors.lightHighlightBackground,
                      foregroundColor: isDark
                          ? FertilityColors.darkActiveSelection
                          : FertilityColors.lightActiveSelection,
                      child: const Icon(Icons.thermostat_outlined, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            FloraDateUtils.formatMedium(obs.date),
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            details.join('\n'),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Edit observation',
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      onPressed: () {
                        setState(() {
                          _populateFromModel(obs);
                          _tabIndex = 1;
                        });
                      },
                    ),
                    IconButton(
                      tooltip: 'Delete observation',
                      icon: const Icon(Icons.delete_outline, size: 20),
                      onPressed: () => _confirmDelete(context, obs),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildBbtTrendChart(
    BuildContext context,
    List<FertilityObservationModel> observations,
  ) {
    final bbtPoints = observations
        .where((o) => o.bbtCelsius != null)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    if (bbtPoints.length < 2) return const SizedBox.shrink();

    final recent = bbtPoints.length > 14
        ? bbtPoints.sublist(bbtPoints.length - 14)
        : bbtPoints;
    final spots = <FlSpot>[];
    var minY = 999.0;
    var maxY = 0.0;
    for (var i = 0; i < recent.length; i++) {
      final temp = recent[i].bbtCelsius!;
      minY = math.min(minY, temp);
      maxY = math.max(maxY, temp);
      spots.add(FlSpot(i.toDouble(), temp));
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lineColor = isDark
        ? FertilityColors.darkActiveSelection
        : FertilityColors.lightActiveSelection;
    final gridColor = (isDark
            ? FertilityColors.darkBorder
            : FertilityColors.lightBorder)
        .withValues(alpha: 0.75);

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent BBT Trend (°C)',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 150,
            child: LineChart(
              LineChartData(
                minY: (minY - 0.2).clamp(34.0, 40.0),
                maxY: (maxY + 0.2).clamp(35.0, 41.0),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 0.2,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: gridColor,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 42,
                      interval: 0.3,
                      getTitlesWidget: (v, _) => Text(
                        v.toStringAsFixed(1),
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: math.max(1, (recent.length / 4).ceil()).toDouble(),
                      getTitlesWidget: (v, _) {
                        final idx = v.round();
                        if (idx < 0 || idx >= recent.length) {
                          return const SizedBox.shrink();
                        }
                        final d = recent[idx].date;
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '${d.month}/${d.day}',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: lineColor,
                    barWidth: 2.8,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: lineColor.withValues(alpha: 0.16),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark
            ? FertilityColors.darkBackground
            : FertilityColors.lightCardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color:
              isDark ? FertilityColors.darkBorder : FertilityColors.lightBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: accentColor),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.labelSmall),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
