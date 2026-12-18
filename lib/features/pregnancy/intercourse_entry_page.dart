import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_utils.dart';
import '../../pregnancy/pregnancy_models.dart';
import '../../pregnancy/pregnancy_theme_config.dart';
import '../../shared/providers/app_providers.dart';
import 'contraception_entry_page.dart';
import 'widgets/pregnancy_widgets.dart';

class IntercourseEntryPage extends ConsumerStatefulWidget {
  const IntercourseEntryPage({super.key, this.existingEvent});

  final IntercourseEventModel? existingEvent;

  @override
  ConsumerState<IntercourseEntryPage> createState() =>
      _IntercourseEntryPageState();
}

class _IntercourseEntryPageState extends ConsumerState<IntercourseEntryPage> {
  late DateTime _occurredDate;
  final _timeCtrl = TextEditingController();
  SexualActivityType _activityType = SexualActivityType.vaginal;
  EjaculationStatus _ejaculationStatus = EjaculationStatus.insideVagina;

  bool _contraceptionUsed = false;
  ContraceptionMethod _method = ContraceptionMethod.noContraception;
  ContraceptiveUsageDetails _details = const ContraceptiveUsageDetails();
  bool? _usedCorrectly;
  bool _failureReported = false;
  final _notesCtrl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingEvent;
    _occurredDate = existing != null
        ? FloraDateUtils.dateOnly(existing.occurredDate)
        : FloraDateUtils.today();
    if (existing != null) {
      _timeCtrl.text = existing.approximateTime ?? '';
      _activityType = existing.activityType;
      _ejaculationStatus = existing.ejaculationStatus;
      _contraceptionUsed = existing.contraceptionUsed;
      _method = existing.contraceptiveMethod;
      _details = existing.details;
      _usedCorrectly = existing.usedCorrectly;
      _failureReported = existing.contraceptiveFailureReported;
      _notesCtrl.text = existing.notes ?? '';
    }
  }

  @override
  void dispose() {
    _timeCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _openContraceptionDetails() async {
    final result = await Navigator.of(context).push<ContraceptionConfigResult>(
      MaterialPageRoute(
        builder: (_) => ContraceptionEntryPage(
          initialConfig: ContraceptionConfigResult(
            contraceptionUsed: _contraceptionUsed,
            method: _contraceptionUsed
                ? _method
                : ContraceptionMethod.externalCondom,
            details: _details,
            usedCorrectly: _usedCorrectly,
            failureReported: _failureReported,
          ),
        ),
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _contraceptionUsed = result.contraceptionUsed;
        _method = result.method;
        _details = result.details;
        _usedCorrectly = result.usedCorrectly;
        _failureReported = result.failureReported;
      });
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(pregnancyRepositoryProvider).saveIntercourseEvent(
            id: widget.existingEvent?.id,
            occurredDate: _occurredDate,
            approximateTime: _timeCtrl.text,
            activityType: _activityType,
            ejaculationStatus: _ejaculationStatus,
            contraceptionUsed: _contraceptionUsed,
            contraceptiveMethod: _contraceptionUsed
                ? _method
                : ContraceptionMethod.noContraception,
            details: _details,
            usedCorrectly: _usedCorrectly,
            contraceptiveFailureReported: _failureReported,
            notes: _notesCtrl.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Intercourse record saved privately.')),
      );
      if (context.canPop()) {
        context.pop(true);
      } else {
        context.go('/pregnancy/intercourse');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = FloraDateUtils.today();
    return PregnancyThemeScope(
      child: Builder(
        builder: (themedCtx) => Scaffold(
          appBar: AppBar(
            title: Text(
              widget.existingEvent == null
                  ? 'Log Intercourse Event'
                  : 'Edit Intercourse Event',
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              const SageDisclaimerBanner(),
              const SizedBox(height: 14),
              SageCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'A. Basic Information',
                      style: Theme.of(themedCtx).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Date of intercourse'),
                      subtitle: Text(FloraDateUtils.formatLong(_occurredDate)),
                      trailing: const Icon(Icons.calendar_today_outlined),
                      onTap: () async {
                        final picked = await showPregnancyDatePicker(
                          themedCtx,
                          initialDate: _occurredDate,
                          firstDate: DateTime(2020),
                          lastDate: today,
                        );
                        if (picked != null) {
                          setState(
                            () => _occurredDate = FloraDateUtils.dateOnly(picked),
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _timeCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Approximate time (optional)',
                        hintText: 'e.g., evening, or 22:00',
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Type of sexual activity',
                      style: Theme.of(themedCtx).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: SexualActivityType.values.map((t) {
                        return ChoiceChip(
                          label: Text(t.label),
                          selected: _activityType == t,
                          onSelected: (_) => setState(() => _activityType = t),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SageCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'B. Ejaculation Information',
                      style: Theme.of(themedCtx).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: EjaculationStatus.values.map((e) {
                        return ChoiceChip(
                          label: Text(e.label),
                          selected: _ejaculationStatus == e,
                          onSelected: (_) =>
                              setState(() => _ejaculationStatus = e),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SageCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'C. Contraception Information',
                      style: Theme.of(themedCtx).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Contraception was used'),
                      value: _contraceptionUsed,
                      onChanged: (v) {
                        setState(() {
                          _contraceptionUsed = v;
                          if (!v) {
                            _method = ContraceptionMethod.noContraception;
                            _details = const ContraceptiveUsageDetails();
                            _usedCorrectly = null;
                          } else if (_method ==
                              ContraceptionMethod.noContraception) {
                            _method = ContraceptionMethod.externalCondom;
                          }
                        });
                      },
                    ),
                    if (_contraceptionUsed) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Selected method: ${_method.label}',
                        style: Theme.of(themedCtx).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _failureReported
                            ? 'Contraceptive failure or missed protection noted.'
                            : 'Tap below to enter method-specific usage details (condom breakage/slippage, missed pills, or IUD placement).',
                        style: Theme.of(themedCtx).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _openContraceptionDetails,
                          icon: const Icon(Icons.tune_rounded),
                          label: const Text('Configure Method & Usage Details'),
                        ),
                      ),
                      const SizedBox(height: 6),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Contraceptive failure occurred'),
                        value: _failureReported,
                        onChanged: (v) => setState(() => _failureReported = v),
                      ),
                    ],
                    const SizedBox(height: 8),
                    TextField(
                      controller: _notesCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Additional notes (optional)',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(
                    widget.existingEvent == null
                        ? 'Save Intercourse Record'
                        : 'Save Changes',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
