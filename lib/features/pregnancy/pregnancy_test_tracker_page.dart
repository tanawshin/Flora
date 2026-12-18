import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_utils.dart';
import '../../pregnancy/pregnancy_models.dart';
import '../../pregnancy/pregnancy_theme_config.dart';
import '../../shared/providers/app_providers.dart';
import 'widgets/pregnancy_widgets.dart';

class PregnancyTestTrackerPage extends ConsumerStatefulWidget {
  const PregnancyTestTrackerPage({super.key});

  @override
  ConsumerState<PregnancyTestTrackerPage> createState() =>
      _PregnancyTestTrackerPageState();
}

class _PregnancyTestTrackerPageState
    extends ConsumerState<PregnancyTestTrackerPage> {
  DateTime _testDate = FloraDateUtils.today();
  PregnancyTestType _testType = PregnancyTestType.homeUrine;
  PregnancyTestResult _result = PregnancyTestResult.negative;
  bool _followedInstructions = true;
  final _notesCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveTest() async {
    setState(() => _saving = true);
    try {
      await ref.read(pregnancyRepositoryProvider).savePregnancyTest(
            testDate: _testDate,
            testType: _testType,
            result: _result,
            performedAccordingToInstructions: _followedInstructions,
            notes: _notesCtrl.text,
          );
      if (!mounted) return;
      _notesCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pregnancy test recorded.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteTest(PregnancyTestModel test) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => PregnancyDialog(
        title: 'Delete Pregnancy Test Record?',
        content: Text(
          'Remove the ${test.result.label.toLowerCase()} test on ${FloraDateUtils.formatMedium(test.testDate)}?',
        ),
        actions: [
          PregnancyDialogAction(
            label: 'Cancel',
            style: PregnancyDialogActionStyle.text,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          PregnancyDialogAction(
            label: 'Delete Test',
            style: PregnancyDialogActionStyle.destructive,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(pregnancyRepositoryProvider)
          .softDeletePregnancyTest(test.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = ref.watch(currentPregnancyAssessmentProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PregnancyModuleScaffold(
      title: 'Pregnancy Test Tracker',
      currentTabIndex: 3,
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
                  'Record Pregnancy Test',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Test date'),
                  subtitle: Text(FloraDateUtils.formatLong(_testDate)),
                  trailing: const Icon(Icons.calendar_today_outlined),
                  onTap: () async {
                    final picked = await showPregnancyDatePicker(
                      context,
                      initialDate: _testDate,
                      firstDate: DateTime(2020),
                      lastDate: FloraDateUtils.today(),
                    );
                    if (picked != null) {
                      setState(
                        () => _testDate = FloraDateUtils.dateOnly(picked),
                      );
                    }
                  },
                ),
                const SizedBox(height: 8),
                Text('Test type', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: PregnancyTestType.values.map((t) {
                    return ChoiceChip(
                      label: Text(t.label),
                      selected: _testType == t,
                      onSelected: (_) => setState(() => _testType = t),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Text('Result', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: PregnancyTestResult.values.map((r) {
                    return ChoiceChip(
                      label: Text(r.label),
                      selected: _result == r,
                      onSelected: (_) => setState(() => _result = r),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Performed according to manufacturer instructions',
                  ),
                  value: _followedInstructions,
                  onChanged: (v) => setState(() => _followedInstructions = v),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _notesCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _saving ? null : _saveTest,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Save Pregnancy Test'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Testing History (${report.evaluatedTests.length})',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          if (report.evaluatedTests.isEmpty)
            SageCard(
              child: Text(
                'No pregnancy tests recorded yet. Flora uses your logged tests along with the 21-day rule to interpret early or timely results.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          else
            ...report.evaluatedTests.map((entry) {
              final t = entry.test;
              final timingLabel = entry.performedOnOrAfterRecommendedDate
                  ? 'On or after recommended testing date'
                  : 'Before recommended testing date';
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SageCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${t.testType.label} — ${t.result.label}',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Delete test',
                            icon: const Icon(Icons.delete_outline, size: 19),
                            onPressed: () => _deleteTest(t),
                          ),
                        ],
                      ),
                      Text(
                        FloraDateUtils.formatLong(t.testDate),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: entry.performedOnOrAfterRecommendedDate
                              ? (isDark
                                  ? PregnancyColors.darkSecondaryBackground
                                  : PregnancyColors.lightSecondaryBackground)
                              : (isDark
                                  ? PregnancyColors.darkAlertBg
                                  : PregnancyColors.lightAlertBg),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark
                                ? PregnancyColors.darkBorder
                                : PregnancyColors.lightBorder,
                          ),
                        ),
                        child: Text(
                          timingLabel,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        entry.interpretation,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      if (t.notes != null) ...[
                        const SizedBox(height: 4),
                        Text('Note: ${t.notes}',
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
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
