import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_utils.dart';
import '../../pregnancy/pregnancy_models.dart';
import '../../pregnancy/pregnancy_theme_config.dart';
import '../../shared/providers/app_providers.dart';
import 'widgets/pregnancy_widgets.dart';

/// Returned by [ContraceptionEntryPage] when configuring contraception for an
/// [IntercourseEntryPage] event.
class ContraceptionConfigResult {
  const ContraceptionConfigResult({
    required this.contraceptionUsed,
    required this.method,
    required this.details,
    this.usedCorrectly,
    this.failureReported = false,
  });

  final bool contraceptionUsed;
  final ContraceptionMethod method;
  final ContraceptiveUsageDetails details;
  final bool? usedCorrectly;
  final bool failureReported;
}

class ContraceptionEntryPage extends ConsumerStatefulWidget {
  const ContraceptionEntryPage({
    super.key,
    this.initialConfig,
    this.initialEmergencyMode = false,
    this.existingEcRecord,
    this.linkedIntercourseEventId,
  });

  final ContraceptionConfigResult? initialConfig;
  final bool initialEmergencyMode;
  final EmergencyContraceptionModel? existingEcRecord;
  final String? linkedIntercourseEventId;

  @override
  ConsumerState<ContraceptionEntryPage> createState() =>
      _ContraceptionEntryPageState();
}

class _ContraceptionEntryPageState
    extends ConsumerState<ContraceptionEntryPage> {
  late bool _emergencyMode;

  // Regular contraception state
  ContraceptionCategory _category = ContraceptionCategory.barrier;
  ContraceptionMethod _method = ContraceptionMethod.externalCondom;
  bool? _usedCorrectly;
  bool _failureReported = false;

  // Barrier details
  bool? _condomUsedStartToEnd = true;
  bool _condomBroke = false;
  bool _condomSlipped = false;
  bool _condomIncorrect = false;
  bool _semenLeakage = false;

  // Hormonal details
  bool? _hormonalActive = true;
  bool? _hormonalAsInstructed = true;
  bool _missedOrDelayedDoses = false;
  final _missedPillsCtrl = TextEditingController();
  bool _recentlyInitiated = false;
  bool _interruptionInUse = false;

  // LARC / IUD details
  bool? _iudConfirmedInPlace = true;
  bool _suspectedExpulsion = false;
  bool _providerDeviceIssue = false;

  // Emergency contraception state
  EmergencyContraceptionMethod _ecMethod =
      EmergencyContraceptionMethod.levonorgestrel;
  late DateTime _ecDate;
  final _ecTimeCtrl = TextEditingController();
  final _ecHoursCtrl = TextEditingController();
  bool? _ecVomited;
  bool _ecAdditionalUnprotected = false;
  final _ecNotesCtrl = TextEditingController();
  bool _savingEc = false;

  @override
  void initState() {
    super.initState();
    _emergencyMode =
        widget.initialEmergencyMode || widget.existingEcRecord != null;

    final init = widget.initialConfig;
    if (init != null) {
      _method = init.contraceptionUsed
          ? init.method
          : ContraceptionMethod.noContraception;
      _category = _method.category;
      _usedCorrectly = init.usedCorrectly;
      _failureReported = init.failureReported;

      final d = init.details;
      _condomUsedStartToEnd = d.condomUsedStartToEnd ?? true;
      _condomBroke = d.condomBroke ?? false;
      _condomSlipped = d.condomSlipped ?? false;
      _condomIncorrect = d.condomRemovedOrIncorrect ?? false;
      _semenLeakage = d.semenLeakage ?? false;

      _hormonalActive = d.hormonalMethodActive ?? true;
      _hormonalAsInstructed = d.hormonalUsedAsInstructed ?? true;
      _missedOrDelayedDoses = d.missedOrDelayedDoses ?? false;
      if (d.missedPillsCount != null) {
        _missedPillsCtrl.text = d.missedPillsCount.toString();
      }
      _recentlyInitiated = d.recentlyInitiated ?? false;
      _interruptionInUse = d.interruptionInUse ?? false;

      _iudConfirmedInPlace = d.iudConfirmedInPlace ?? true;
      _suspectedExpulsion = d.suspectedExpulsionOrDisplacement ?? false;
      _providerDeviceIssue = d.clinicianReportedDeviceIssue ?? false;
    }

    final ec = widget.existingEcRecord;
    _ecDate = ec != null
        ? FloraDateUtils.dateOnly(ec.takenDate)
        : FloraDateUtils.today();
    if (ec != null) {
      _ecMethod = ec.method;
      _ecTimeCtrl.text = ec.approximateTime ?? '';
      _ecHoursCtrl.text = ec.hoursElapsedSinceIntercourse?.toString() ?? '';
      _ecVomited = ec.vomitedAfterTaking;
      _ecAdditionalUnprotected = ec.additionalUnprotectedIntercourseAfter;
      _ecNotesCtrl.text = ec.notes ?? '';
    }
  }

  @override
  void dispose() {
    _missedPillsCtrl.dispose();
    _ecTimeCtrl.dispose();
    _ecHoursCtrl.dispose();
    _ecNotesCtrl.dispose();
    super.dispose();
  }

  List<ContraceptionMethod> _methodsForCategory(ContraceptionCategory cat) {
    return ContraceptionMethod.values.where((m) => m.category == cat).toList();
  }

  void _applyRegularSelection() {
    final used = _method != ContraceptionMethod.noContraception &&
        _method != ContraceptionMethod.unsure;

    final details = ContraceptiveUsageDetails(
      condomUsedStartToEnd:
          _category == ContraceptionCategory.barrier ? _condomUsedStartToEnd : null,
      condomBroke:
          _category == ContraceptionCategory.barrier ? _condomBroke : null,
      condomSlipped:
          _category == ContraceptionCategory.barrier ? _condomSlipped : null,
      condomRemovedOrIncorrect:
          _category == ContraceptionCategory.barrier ? _condomIncorrect : null,
      semenLeakage:
          _category == ContraceptionCategory.barrier ? _semenLeakage : null,
      hormonalMethodActive:
          _category == ContraceptionCategory.hormonal ? _hormonalActive : null,
      hormonalUsedAsInstructed: _category == ContraceptionCategory.hormonal
          ? _hormonalAsInstructed
          : null,
      missedOrDelayedDoses: _category == ContraceptionCategory.hormonal
          ? _missedOrDelayedDoses
          : null,
      missedPillsCount: _category == ContraceptionCategory.hormonal
          ? int.tryParse(_missedPillsCtrl.text.trim())
          : null,
      recentlyInitiated:
          _category == ContraceptionCategory.hormonal ? _recentlyInitiated : null,
      interruptionInUse:
          _category == ContraceptionCategory.hormonal ? _interruptionInUse : null,
      iudConfirmedInPlace:
          _category == ContraceptionCategory.larc ? _iudConfirmedInPlace : null,
      suspectedExpulsionOrDisplacement:
          _category == ContraceptionCategory.larc ? _suspectedExpulsion : null,
      clinicianReportedDeviceIssue:
          _category == ContraceptionCategory.larc ? _providerDeviceIssue : null,
    );

    final inferredFailure = _failureReported ||
        (_category == ContraceptionCategory.barrier &&
            (_condomBroke ||
                _condomSlipped ||
                _condomIncorrect ||
                _semenLeakage ||
                _condomUsedStartToEnd == false)) ||
        (_category == ContraceptionCategory.hormonal &&
            (_hormonalActive == false ||
                _hormonalAsInstructed == false ||
                _missedOrDelayedDoses ||
                _recentlyInitiated ||
                _interruptionInUse)) ||
        (_category == ContraceptionCategory.larc &&
            (_suspectedExpulsion ||
                _providerDeviceIssue ||
                _iudConfirmedInPlace == false));

    final result = ContraceptionConfigResult(
      contraceptionUsed: used,
      method: _method,
      details: details,
      usedCorrectly: _usedCorrectly ?? !inferredFailure,
      failureReported: inferredFailure,
    );

    if (context.canPop()) {
      context.pop(result);
    } else {
      context.go('/pregnancy/intercourse');
    }
  }

  Future<void> _saveEmergencyContraception() async {
    setState(() => _savingEc = true);
    try {
      await ref.read(pregnancyRepositoryProvider).saveEmergencyContraception(
            id: widget.existingEcRecord?.id,
            intercourseEventId: widget.linkedIntercourseEventId,
            method: _ecMethod,
            takenDate: _ecDate,
            approximateTime: _ecTimeCtrl.text,
            hoursElapsedSinceIntercourse: int.tryParse(_ecHoursCtrl.text.trim()),
            vomitedAfterTaking: _ecVomited,
            additionalUnprotectedIntercourseAfter: _ecAdditionalUnprotected,
            notes: _ecNotesCtrl.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Emergency contraception record saved separately.'),
        ),
      );
      if (context.canPop()) {
        context.pop(true);
      } else {
        context.go('/pregnancy/intercourse');
      }
    } finally {
      if (mounted) setState(() => _savingEc = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PregnancyThemeScope(
      child: Builder(
        builder: (themedCtx) => Scaffold(
          appBar: AppBar(
            title: Text(
              _emergencyMode
                  ? 'Emergency Contraception'
                  : 'Contraceptive Method Details',
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              const SageDisclaimerBanner(),
              const SizedBox(height: 14),
              if (widget.initialConfig == null &&
                  widget.existingEcRecord == null) ...[
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Regular Contraception'),
                      selected: !_emergencyMode,
                      onSelected: (_) => setState(() => _emergencyMode = false),
                    ),
                    ChoiceChip(
                      label: const Text('Emergency Contraception'),
                      selected: _emergencyMode,
                      onSelected: (_) => setState(() => _emergencyMode = true),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
              ],
              if (_emergencyMode)
                _buildEmergencySection(themedCtx)
              else
                _buildRegularContraceptionSection(themedCtx),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRegularContraceptionSection(BuildContext context) {
    final categoryMethods = _methodsForCategory(_category);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SageCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Contraceptive Category',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ContraceptionCategory.values.map((cat) {
                  return ChoiceChip(
                    label: Text(cat.label),
                    selected: _category == cat,
                    onSelected: (_) {
                      setState(() {
                        _category = cat;
                        _method = _methodsForCategory(cat).first;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text(
                'Method',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: categoryMethods.map((m) {
                  return ChoiceChip(
                    label: Text(m.label),
                    selected: _method == m,
                    onSelected: (_) => setState(() => _method = m),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (_category == ContraceptionCategory.barrier)
          SageCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Barrier Usage Check',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Used from beginning to end of intercourse',
                  ),
                  value: _condomUsedStartToEnd ?? true,
                  onChanged: (v) => setState(() => _condomUsedStartToEnd = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Condom broke'),
                  value: _condomBroke,
                  onChanged: (v) => setState(() => _condomBroke = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Condom slipped off'),
                  value: _condomSlipped,
                  onChanged: (v) => setState(() => _condomSlipped = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Removed early or used incorrectly'),
                  value: _condomIncorrect,
                  onChanged: (v) => setState(() => _condomIncorrect = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Semen leakage reported'),
                  value: _semenLeakage,
                  onChanged: (v) => setState(() => _semenLeakage = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Used correctly throughout'),
                  value: _usedCorrectly ?? true,
                  onChanged: (v) => setState(() => _usedCorrectly = v),
                ),
              ],
            ),
          )
        else if (_category == ContraceptionCategory.hormonal)
          SageCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Method-Specific Hormonal Check',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  _method == ContraceptionMethod.progestinOnlyPill
                      ? 'Note: Traditional progestin-only pills have a narrow ~3-hour window; any missed or delayed pill compromises protection.'
                      : 'Assess adherence using your method\'s specific instructions.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Hormonal method currently active'),
                  value: _hormonalActive ?? true,
                  onChanged: (v) => setState(() => _hormonalActive = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Used according to method instructions'),
                  value: _hormonalAsInstructed ?? true,
                  onChanged: (v) => setState(() => _hormonalAsInstructed = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Missed or delayed dose(s)'),
                  value: _missedOrDelayedDoses,
                  onChanged: (v) => setState(() => _missedOrDelayedDoses = v),
                ),
                if (_missedOrDelayedDoses &&
                    (_method == ContraceptionMethod.combinedPill ||
                        _method == ContraceptionMethod.progestinOnlyPill)) ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: _missedPillsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Number of missed/delayed pills',
                      hintText: 'e.g., 1 or 2',
                    ),
                  ),
                ],
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Recently initiated (needs backup period)'),
                  value: _recentlyInitiated,
                  onChanged: (v) => setState(() => _recentlyInitiated = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Interruption in method use'),
                  value: _interruptionInUse,
                  onChanged: (v) => setState(() => _interruptionInUse = v),
                ),
              ],
            ),
          )
        else if (_category == ContraceptionCategory.larc)
          SageCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Long-Acting Device (IUD) Check',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Device confirmed in place'),
                  value: _iudConfirmedInPlace ?? true,
                  onChanged: (v) => setState(() => _iudConfirmedInPlace = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Suspected expulsion or displacement'),
                  value: _suspectedExpulsion,
                  onChanged: (v) => setState(() => _suspectedExpulsion = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Clinician identified a problem with the device',
                  ),
                  value: _providerDeviceIssue,
                  onChanged: (v) => setState(() => _providerDeviceIssue = v),
                ),
              ],
            ),
          )
        else
          SageCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Other / Behavioral Method Notes',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  _method == ContraceptionMethod.withdrawal
                      ? 'Withdrawal is treated as an imperfect method and is not equivalent to reliable barrier or hormonal contraception.'
                      : 'Calendar or behavioral tracking cannot guarantee pregnancy prevention.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Any contraceptive failure occurred'),
                  value: _failureReported,
                  onChanged: (v) => setState(() => _failureReported = v),
                ),
              ],
            ),
          ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _applyRegularSelection,
            icon: const Icon(Icons.check_rounded),
            label: const Text('Use This Contraception Selection'),
          ),
        ),
      ],
    );
  }

  Widget _buildEmergencySection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SageCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Emergency Contraception (Separate Record)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Emergency contraception is kept separate from regular contraceptive methods. This tool does not prescribe medication or confirm efficacy.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              Text('Method used', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: EmergencyContraceptionMethod.values.map((m) {
                  return ChoiceChip(
                    label: Text(m.label),
                    selected: _ecMethod == m,
                    onSelected: (_) => setState(() => _ecMethod = m),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Date taken or inserted'),
                subtitle: Text(FloraDateUtils.formatLong(_ecDate)),
                trailing: const Icon(Icons.calendar_today_outlined),
                onTap: () async {
                  final picked = await showPregnancyDatePicker(
                    context,
                    initialDate: _ecDate,
                    firstDate: DateTime(2020),
                    lastDate: FloraDateUtils.today(),
                  );
                  if (picked != null) {
                    setState(() => _ecDate = FloraDateUtils.dateOnly(picked));
                  }
                },
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _ecTimeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Approximate time (optional)',
                  hintText: 'e.g., 14:30',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _ecHoursCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Hours elapsed since intercourse (optional)',
                  hintText: 'e.g., 18 or 80',
                ),
              ),
              const SizedBox(height: 10),
              if (_ecMethod == EmergencyContraceptionMethod.levonorgestrel ||
                  _ecMethod == EmergencyContraceptionMethod.ulipristalAcetate ||
                  _ecMethod == EmergencyContraceptionMethod.otherOrUnsure)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Vomiting occurred shortly after taking the pill',
                  ),
                  value: _ecVomited ?? false,
                  onChanged: (v) => setState(() => _ecVomited = v),
                ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Additional unprotected intercourse occurred afterward',
                ),
                value: _ecAdditionalUnprotected,
                onChanged: (v) => setState(() => _ecAdditionalUnprotected = v),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _ecNotesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _savingEc ? null : _saveEmergencyContraception,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(
                    widget.existingEcRecord == null
                        ? 'Save Emergency Contraception'
                        : 'Update Emergency Contraception',
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
