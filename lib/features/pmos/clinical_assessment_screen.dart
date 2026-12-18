import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_utils.dart';
import '../../pmos/pmos_models.dart';
import '../../pmos/pmos_theme_config.dart';
import '../../shared/providers/app_providers.dart';
import 'widgets/pmos_widgets.dart';

/// Stage 2: Clinical Assessment and Medical Evidence.
/// Helps users organize clinician-evaluated findings, hormonal/laboratory records,
/// ultrasound findings, and AMH results alongside evidence-based framework safeguards.
class ClinicalAssessmentScreen extends ConsumerStatefulWidget {
  const ClinicalAssessmentScreen({super.key});

  @override
  ConsumerState<ClinicalAssessmentScreen> createState() =>
      _ClinicalAssessmentScreenState();
}

class _ClinicalAssessmentScreenState
    extends ConsumerState<ClinicalAssessmentScreen> {
  bool _hydrated = false;

  // 12A: Clinician physical assessment
  PmosPhysicalAssessmentData _physical = const PmosPhysicalAssessmentData();
  final _clinicianNotesCtrl = TextEditingController();

  // 12C: Ultrasound & AMH
  String? _usExamDate;
  bool? _usMorphologyAssessed;
  final _usFindingsCtrl = TextEditingController();
  final _usMeasurementsCtrl = TextEditingController();

  String? _amhTestDate;
  final _amhResultCtrl = TextEditingController();
  final _amhUnitCtrl = TextEditingController();
  final _amhRefCtrl = TextEditingController();

  bool _saving = false;

  @override
  void dispose() {
    _clinicianNotesCtrl.dispose();
    _usFindingsCtrl.dispose();
    _usMeasurementsCtrl.dispose();
    _amhResultCtrl.dispose();
    _amhUnitCtrl.dispose();
    _amhRefCtrl.dispose();
    super.dispose();
  }

  void _hydrateFromModel(PmosClinicalAssessmentModel m) {
    if (_hydrated) return;
    _hydrated = true;
    _physical = m.physical;
    _clinicianNotesCtrl.text = m.physical.clinicianNotes ?? '';
    _usExamDate = m.ultrasoundExamDate;
    _usMorphologyAssessed = m.ultrasoundMorphologyAssessed;
    _usFindingsCtrl.text = m.ultrasoundFindings ?? '';
    _usMeasurementsCtrl.text = m.ultrasoundMeasurements ?? '';
    _amhTestDate = m.amhTestDate;
    _amhResultCtrl.text = m.amhResultValue ?? '';
    _amhUnitCtrl.text = m.amhUnit ?? '';
    _amhRefCtrl.text = m.amhReferenceInfo ?? '';
  }

  Future<void> _saveAll() async {
    setState(() => _saving = true);
    try {
      await ref.read(pmosRepositoryProvider).saveClinicalAssessment(
            physical: _physical.copyWith(
              clinicianNotes: _clinicianNotesCtrl.text,
            ),
            ultrasoundExamDate: _usExamDate,
            clearUltrasoundExamDate: _usExamDate == null,
            ultrasoundMorphologyAssessed: _usMorphologyAssessed,
            ultrasoundFindings: _usFindingsCtrl.text,
            ultrasoundMeasurements: _usMeasurementsCtrl.text,
            amhTestDate: _amhTestDate,
            clearAmhTestDate: _amhTestDate == null,
            amhResultValue: _amhResultCtrl.text,
            amhUnit: _amhUnitCtrl.text,
            amhReferenceInfo: _amhRefCtrl.text,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Clinical assessment records saved locally.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _openLabEditor(
    BuildContext dialogContext, {
    PmosLabTestRecord? existing,
  }) async {
    final result = await showDialog<
        ({
          String testName,
          String resultValue,
          String unit,
          String referenceRange,
          String? testDate,
          String laboratoryName,
          LabEntrySource entrySource,
        })>(
      context: dialogContext,
      builder: (_) => _LabTestEditorDialog(existing: existing),
    );

    if (result != null) {
      await ref.read(pmosRepositoryProvider).upsertLabTest(
            id: existing?.id,
            testName: result.testName,
            resultValue: result.resultValue,
            unit: result.unit,
            referenceRange: result.referenceRange,
            testDate: result.testDate,
            laboratoryName: result.laboratoryName,
            entrySource: result.entrySource,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final modelAsync = ref.watch(clinicalAssessmentStreamProvider);
    final model = modelAsync.asData?.value ??
        const PmosClinicalAssessmentModel(id: 'primary_clinical_assessment');
    _hydrateFromModel(model);
    final status = ref.watch(pmosClinicalStatusProvider);

    return PmosThemeScope(
      child: Builder(
        builder: (themedCtx) {
          final isDark = Theme.of(themedCtx).brightness == Brightness.dark;
          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                tooltip: 'Back',
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/pmos');
                  }
                },
              ),
              title: const Text('Clinical Assessment'),
            ),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
              children: [
                PmosCard(
                  softPink: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Stage 2: Clinical Assessment & Medical Evidence',
                        style: Theme.of(themedCtx).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'A qualified healthcare professional may need to evaluate symptoms, medical history, physical findings, laboratory investigations, and, where appropriate, ovarian imaging. Everything recorded here reflects user-entered or report-derived notes—never independently verified clinical proof.',
                        style: Theme.of(themedCtx).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (status.symptomsReported)
                            const _StatusChip(label: 'Symptoms Reported'),
                          if (status.testsRecorded)
                            const _StatusChip(label: 'Tests Recorded'),
                          if (status.clinicalEvaluationRecorded)
                            const _StatusChip(
                              label: 'Clinical Evaluation Recorded',
                            ),
                          if (status.previousDiagnosisRecorded)
                            const _StatusChip(
                              label: 'Previous Diagnosis Recorded',
                            ),
                          const _StatusChip(
                            label:
                                PmosClinicalStatusSummary.alwaysNotEstablishedLabel,
                            highlight: true,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // A. Clinical and Physical Assessment
                PmosCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'A. Clinical & Physical Assessment',
                        style: Theme.of(themedCtx).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Record what a healthcare professional has clinically evaluated (separate from self-reported symptoms). Flora never performs a physical examination.',
                        style: Theme.of(themedCtx).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 6),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Clinician evaluated signs of androgen excess (e.g., hirsutism)',
                        ),
                        value: _physical.assessedAndrogenExcess,
                        onChanged: (v) => setState(
                          () => _physical = _physical.copyWith(
                            assessedAndrogenExcess: v,
                          ),
                        ),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Clinician assessed acne and scalp hair thinning',
                        ),
                        value: _physical.assessedAcneAndHair,
                        onChanged: (v) => setState(
                          () =>
                              _physical = _physical.copyWith(assessedAcneAndHair: v),
                        ),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Clinician assessed menstrual or ovulatory dysfunction',
                        ),
                        value: _physical.assessedOvulatoryDysfunction,
                        onChanged: (v) => setState(
                          () => _physical = _physical.copyWith(
                            assessedOvulatoryDysfunction: v,
                          ),
                        ),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Clinician assessed physical or metabolic findings',
                        ),
                        value: _physical.assessedMetabolicPhysical,
                        onChanged: (v) => setState(
                          () => _physical = _physical.copyWith(
                            assessedMetabolicPhysical: v,
                          ),
                        ),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Clinical evaluation date (optional)'),
                        subtitle: Text(
                          _physical.assessmentDate ?? 'Not recorded',
                        ),
                        trailing: IconButton(
                          tooltip: 'Pick date',
                          icon: const Icon(Icons.calendar_today_outlined),
                          onPressed: () async {
                            final picked = await showPmosDatePicker(
                              themedCtx,
                              initialDate: _physical.assessmentDate != null
                                  ? (FloraDateUtils.tryParseIsoDate(
                                          _physical.assessmentDate!) ??
                                      FloraDateUtils.today())
                                  : FloraDateUtils.today(),
                              firstDate: DateTime(1990),
                              lastDate: FloraDateUtils.today(),
                            );
                            if (picked != null) {
                              setState(
                                () => _physical = _physical.copyWith(
                                  assessmentDate: FloraDateUtils.toIsoDate(picked),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _clinicianNotesCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Healthcare professional evaluation notes',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // B. Hormonal and Laboratory Test Records
                PmosCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hormonal and Laboratory Test Records',
                        style: Theme.of(themedCtx).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Optional records of clinician-ordered tests (e.g., Total/Free testosterone, SHBG, FAI, TSH, Prolactin, 17-OHP, FSH). Flora does not impose universal reference ranges or interpret any lab value as confirming or excluding PMOS.',
                        style: Theme.of(themedCtx).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _openLabEditor(themedCtx),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Add Lab Test Record'),
                        ),
                      ),
                      if (model.labTests.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        ...model.labTests.map((t) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? PmosColors.darkSoftPinkSurface
                                  : PmosColors.lightSoftPinkSurface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isDark
                                    ? PmosColors.darkBorder
                                    : PmosColors.lightBorder,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${t.testName}: ${t.resultValue}${t.unit != null ? ' ${t.unit}' : ''}',
                                        style: Theme.of(themedCtx)
                                            .textTheme
                                            .titleSmall,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        [
                                          t.entrySource.label,
                                          if (t.testDate != null) t.testDate!,
                                          if (t.referenceRange != null)
                                            'Ref: ${t.referenceRange}',
                                          if (t.laboratoryName != null)
                                            t.laboratoryName!,
                                        ].join(' • '),
                                        style: Theme.of(themedCtx)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Edit lab record',
                                  icon: const Icon(Icons.edit_outlined, size: 18),
                                  onPressed: () =>
                                      _openLabEditor(themedCtx, existing: t),
                                ),
                                IconButton(
                                  tooltip: 'Delete lab record',
                                  icon:
                                      const Icon(Icons.delete_outline, size: 18),
                                  onPressed: () => ref
                                      .read(pmosRepositoryProvider)
                                      .deleteLabTest(t.id),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // C. Ultrasound and AMH Information
                PmosCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ultrasound & AMH Records (Optional)',
                        style: Theme.of(themedCtx).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Safeguards: AMH is never a standalone diagnostic test; in adults, appropriately interpreted AMH may serve as an alternative to ultrasound for polycystic ovarian morphology, and both are not routinely required. Neither ultrasound nor AMH criteria apply to adolescents. Mention of cysts on an ultrasound does not automatically confirm PMOS.',
                        style: Theme.of(themedCtx).textTheme.bodySmall,
                      ),
                      const Divider(height: 22),
                      Text(
                        'Ultrasound',
                        style: Theme.of(themedCtx).textTheme.titleSmall,
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Examination date'),
                        subtitle: Text(_usExamDate ?? 'Not specified'),
                        trailing: IconButton(
                          tooltip: 'Pick ultrasound date',
                          icon: const Icon(Icons.calendar_today_outlined),
                          onPressed: () async {
                            final picked = await showPmosDatePicker(
                              themedCtx,
                              initialDate: _usExamDate != null
                                  ? (FloraDateUtils.tryParseIsoDate(
                                          _usExamDate!) ??
                                      FloraDateUtils.today())
                                  : FloraDateUtils.today(),
                              firstDate: DateTime(1990),
                              lastDate: FloraDateUtils.today(),
                            );
                            if (picked != null) {
                              setState(
                                () =>
                                    _usExamDate = FloraDateUtils.toIsoDate(picked),
                              );
                            }
                          },
                        ),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Ovarian morphology was assessed'),
                        value: _usMorphologyAssessed ?? false,
                        onChanged: (v) =>
                            setState(() => _usMorphologyAssessed = v),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _usFindingsCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText:
                              'Findings reported by radiologist or clinician',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _usMeasurementsCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Measurements or observations (optional)',
                        ),
                      ),
                      const Divider(height: 26),
                      Text(
                        'AMH',
                        style: Theme.of(themedCtx).textTheme.titleSmall,
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('AMH test date'),
                        subtitle: Text(_amhTestDate ?? 'Not specified'),
                        trailing: IconButton(
                          tooltip: 'Pick AMH date',
                          icon: const Icon(Icons.calendar_today_outlined),
                          onPressed: () async {
                            final picked = await showPmosDatePicker(
                              themedCtx,
                              initialDate: _amhTestDate != null
                                  ? (FloraDateUtils.tryParseIsoDate(
                                          _amhTestDate!) ??
                                      FloraDateUtils.today())
                                  : FloraDateUtils.today(),
                              firstDate: DateTime(1990),
                              lastDate: FloraDateUtils.today(),
                            );
                            if (picked != null) {
                              setState(
                                () =>
                                    _amhTestDate = FloraDateUtils.toIsoDate(picked),
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _amhResultCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Reported AMH result',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _amhUnitCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Unit (optional, e.g., ng/mL or pmol/L)',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _amhRefCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Laboratory reference information',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _saving ? null : _saveAll,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Save Clinical Assessment Records'),
                  ),
                ),
                const SizedBox(height: 18),

                // D. Clinical Diagnostic Framework & Alternative Conditions
                PmosCard(
                  softPink: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Clinical Diagnostic Framework & Alternative Causes',
                        style: Theme.of(themedCtx).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '• Adults: Clinical diagnosis typically considers two of three features after excluding other causes: (1) clinical or biochemical hyperandrogenism, (2) ovulatory dysfunction, and (3) polycystic ovarian morphology on ultrasound or appropriately interpreted AMH.\n'
                        '• Adolescents: Both ovulatory dysfunction and hyperandrogenism are required under adolescent diagnostic criteria; ultrasound and AMH are NOT used in adolescents due to limited specificity.\n'
                        '• Alternative conditions clinicians investigate include thyroid disorders, hyperprolactinemia, non-classic congenital adrenal hyperplasia, and other endocrine disorders.\n'
                        '• No single feature, lab, or questionnaire establishes PMOS in Flora.',
                        style: Theme.of(themedCtx).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LabTestEditorDialog extends StatefulWidget {
  const _LabTestEditorDialog({this.existing});
  final PmosLabTestRecord? existing;

  @override
  State<_LabTestEditorDialog> createState() => _LabTestEditorDialogState();
}

class _LabTestEditorDialogState extends State<_LabTestEditorDialog> {
  late String _selectedPreset;
  late final TextEditingController _customNameCtrl;
  late final TextEditingController _resultCtrl;
  late final TextEditingController _unitCtrl;
  late final TextEditingController _refRangeCtrl;
  late final TextEditingController _labNameCtrl;
  String? _testDate;
  late LabEntrySource _entrySource;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _selectedPreset = existing != null &&
            PmosLabTestRecord.commonTestNames.contains(existing.testName)
        ? existing.testName
        : (existing == null
            ? PmosLabTestRecord.commonTestNames.first
            : 'Other test');
    _customNameCtrl = TextEditingController(
      text: _selectedPreset == 'Other test' ? (existing?.testName ?? '') : '',
    );
    _resultCtrl = TextEditingController(text: existing?.resultValue ?? '');
    _unitCtrl = TextEditingController(text: existing?.unit ?? '');
    _refRangeCtrl = TextEditingController(text: existing?.referenceRange ?? '');
    _labNameCtrl = TextEditingController(text: existing?.laboratoryName ?? '');
    _testDate = existing?.testDate;
    _entrySource = existing?.entrySource ?? LabEntrySource.fromReport;
  }

  @override
  void dispose() {
    _customNameCtrl.dispose();
    _resultCtrl.dispose();
    _unitCtrl.dispose();
    _refRangeCtrl.dispose();
    _labNameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PmosDialog(
      title: widget.existing == null
          ? 'Add Laboratory Test Record'
          : 'Edit Laboratory Test Record',
      maxWidth: 500,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Information source',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: LabEntrySource.values.map((s) {
              return ChoiceChip(
                label: Text(s.label),
                selected: _entrySource == s,
                onSelected: (_) => setState(() => _entrySource = s),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Text('Test name', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: PmosLabTestRecord.commonTestNames.map((name) {
              return ChoiceChip(
                label: Text(name),
                selected: _selectedPreset == name,
                onSelected: (_) => setState(() => _selectedPreset = name),
              );
            }).toList(),
          ),
          if (_selectedPreset == 'Other test') ...[
            const SizedBox(height: 10),
            TextField(
              controller: _customNameCtrl,
              decoration: const InputDecoration(
                labelText: 'Specify test name',
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _resultCtrl,
            decoration: const InputDecoration(
              labelText: 'Result value',
              hintText: 'Exact reported value',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _unitCtrl,
            decoration: const InputDecoration(
              labelText: 'Unit (optional)',
              hintText: 'e.g., ng/dL, nmol/L, mIU/L',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _refRangeCtrl,
            decoration: const InputDecoration(
              labelText: 'Laboratory reference range (if provided)',
            ),
          ),
          const SizedBox(height: 10),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Test date (optional)'),
            subtitle: Text(_testDate ?? 'Not specified'),
            trailing: IconButton(
              tooltip: 'Pick test date',
              icon: const Icon(Icons.calendar_today_outlined),
              onPressed: () async {
                final picked = await showPmosDatePicker(
                  context,
                  initialDate: _testDate != null
                      ? (FloraDateUtils.tryParseIsoDate(_testDate!) ??
                          FloraDateUtils.today())
                      : FloraDateUtils.today(),
                  firstDate: DateTime(1990),
                  lastDate: FloraDateUtils.today(),
                );
                if (picked != null) {
                  setState(() => _testDate = FloraDateUtils.toIsoDate(picked));
                }
              },
            ),
          ),
          TextField(
            controller: _labNameCtrl,
            decoration: const InputDecoration(
              labelText: 'Laboratory name (if known)',
            ),
          ),
        ],
      ),
      actions: [
        PmosDialogAction(
          label: 'Cancel',
          style: PmosDialogActionStyle.text,
          onPressed: () => Navigator.of(context).pop(),
        ),
        PmosDialogAction(
          label: 'Save Test Record',
          style: PmosDialogActionStyle.primary,
          onPressed: () {
            if (_resultCtrl.text.trim().isEmpty) return;
            final finalName = _selectedPreset == 'Other test' &&
                    _customNameCtrl.text.trim().isNotEmpty
                ? _customNameCtrl.text.trim()
                : _selectedPreset;
            Navigator.of(context).pop((
              testName: finalName,
              resultValue: _resultCtrl.text,
              unit: _unitCtrl.text,
              referenceRange: _refRangeCtrl.text,
              testDate: _testDate,
              laboratoryName: _labNameCtrl.text,
              entrySource: _entrySource,
            ));
          },
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, this.highlight = false});
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = highlight
        ? (isDark
            ? PmosColors.darkPrimaryAccent
            : PmosColors.lightAccessibleButtonPink)
        : (isDark
            ? PmosColors.darkCardBackground
            : PmosColors.lightCardBackground);
    final fg = highlight
        ? (isDark ? PmosColors.darkBackground : Colors.white)
        : (isDark ? PmosColors.darkPrimaryText : PmosColors.lightPrimaryText);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? PmosColors.darkBorder : PmosColors.lightBorder,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
