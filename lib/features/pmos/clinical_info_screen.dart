import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_utils.dart';
import '../../data/database/app_database.dart';
import '../../pmos/pmos_models.dart';
import '../../pmos/pmos_theme_config.dart';
import '../../shared/providers/app_providers.dart';
import 'widgets/pmos_widgets.dart';

/// Optional, editable section for users to voluntarily store clinical records
/// (such as prior PMOS or historically PCOS-labelled diagnoses, labs, or ultrasound notes).
/// Stored separately and never automatically overrides Virtual PMOS Screening results.
class ClinicalInfoScreen extends ConsumerStatefulWidget {
  const ClinicalInfoScreen({super.key});

  @override
  ConsumerState<ClinicalInfoScreen> createState() => _ClinicalInfoScreenState();
}

class _ClinicalInfoScreenState extends ConsumerState<ClinicalInfoScreen> {
  Future<void> _openEditor({ClinicalRecord? existing}) async {
    var priorDiagnosis = TriStateAnswer.fromKey(existing?.priorPmosDiagnosis);
    var sourceType = ClinicalSourceType.fromKey(existing?.sourceType);
    DateTime? diagnosisDate = existing?.diagnosisDate != null
        ? FloraDateUtils.tryParseIsoDate(existing!.diagnosisDate!)
        : null;

    final terminologyCtrl = TextEditingController(
      text: existing?.diagnosisTerminology ?? '',
    );
    final assessmentCtrl = TextEditingController(
      text: existing?.doctorAssessment ?? '',
    );
    final ultrasoundCtrl = TextEditingController(
      text: existing?.ultrasoundFindings ?? '',
    );
    final hormonalCtrl = TextEditingController(
      text: existing?.hormonalTestResults ?? '',
    );
    final metabolicCtrl = TextEditingController(
      text: existing?.metabolicTestResults ?? '',
    );
    final medicationCtrl = TextEditingController(
      text: existing?.medicationHistory ?? '',
    );
    final otherCtrl = TextEditingController(
      text: existing?.otherMedicalHistory ?? '',
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => PmosDialog(
          title: existing == null
              ? 'Add Clinical Information'
              : 'Edit Clinical Information',
          maxWidth: 520,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Record source / verification level',
                style: Theme.of(ctx).textTheme.titleSmall,
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ClinicalSourceType.values.map((s) {
                  return ChoiceChip(
                    label: Text(s.label),
                    selected: sourceType == s,
                    onSelected: (_) => setDialogState(() => sourceType = s),
                  );
                }).toList(),
              ),
              const SizedBox(height: 4),
              Text(
                sourceType.description,
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              Text(
                'Previous PMOS diagnosis (including historical PCOS records)',
                style: Theme.of(ctx).textTheme.titleSmall,
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: TriStateAnswer.values.map((ans) {
                  final selected = priorDiagnosis == ans;
                  return ChoiceChip(
                    label: Text(ans.label),
                    selected: selected,
                    onSelected: (_) => setDialogState(() {
                      priorDiagnosis = selected ? null : ans;
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: terminologyCtrl,
                decoration: const InputDecoration(
                  labelText: 'Recorded terminology (optional)',
                  hintText: 'e.g., PMOS, or historical record as PCOS',
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Date of diagnosis (if known)'),
                subtitle: Text(
                  diagnosisDate != null
                      ? FloraDateUtils.formatMedium(diagnosisDate!)
                      : 'Not specified',
                ),
                trailing: Wrap(
                  spacing: 4,
                  children: [
                    if (diagnosisDate != null)
                      IconButton(
                        tooltip: 'Clear date',
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () =>
                            setDialogState(() => diagnosisDate = null),
                      ),
                    IconButton(
                      tooltip: 'Pick date',
                      icon: const Icon(Icons.calendar_today_outlined),
                      onPressed: () async {
                        final picked = await showPmosDatePicker(
                          ctx,
                          initialDate: diagnosisDate ?? FloraDateUtils.today(),
                          firstDate: DateTime(1950),
                          lastDate: FloraDateUtils.today(),
                        );
                        if (picked != null) {
                          setDialogState(
                            () => diagnosisDate = FloraDateUtils.dateOnly(picked),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: assessmentCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Previous doctor\'s assessment (optional)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ultrasoundCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Ultrasound findings (if known)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: hormonalCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Hormonal test results (if available)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: metabolicCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Metabolic test results (if available)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: medicationCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Relevant medication history (optional)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: otherCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Other relevant medical history (optional)',
                ),
              ),
            ],
          ),
          actions: [
            PmosDialogAction(
              label: 'Cancel',
              style: PmosDialogActionStyle.text,
              onPressed: () => Navigator.of(ctx).pop(false),
            ),
            PmosDialogAction(
              label: existing == null ? 'Save Record' : 'Save Changes',
              style: PmosDialogActionStyle.primary,
              onPressed: () => Navigator.of(ctx).pop(true),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      await ref.read(pmosRepositoryProvider).saveClinicalRecord(
            id: existing?.id,
            priorPmosDiagnosis: priorDiagnosis,
            diagnosisTerminology: terminologyCtrl.text,
            diagnosisDate: diagnosisDate,
            doctorAssessment: assessmentCtrl.text,
            ultrasoundFindings: ultrasoundCtrl.text,
            hormonalTestResults: hormonalCtrl.text,
            metabolicTestResults: metabolicCtrl.text,
            medicationHistory: medicationCtrl.text,
            otherMedicalHistory: otherCtrl.text,
            sourceType: sourceType,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Clinical information saved locally.')),
        );
      }
    }

    Future<void>.delayed(const Duration(milliseconds: 400), () {
      terminologyCtrl.dispose();
      assessmentCtrl.dispose();
      ultrasoundCtrl.dispose();
      hormonalCtrl.dispose();
      metabolicCtrl.dispose();
      medicationCtrl.dispose();
      otherCtrl.dispose();
    });
  }

  Future<void> _confirmDelete(ClinicalRecord record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => PmosDialog(
        title: 'Delete Clinical Record?',
        content: const Text(
          'This removes this clinical note from your active records.',
        ),
        actions: [
          PmosDialogAction(
            label: 'Cancel',
            style: PmosDialogActionStyle.text,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          PmosDialogAction(
            label: 'Delete Record',
            style: PmosDialogActionStyle.destructive,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(pmosRepositoryProvider).softDeleteClinicalRecord(record.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final records =
        ref.watch(clinicalRecordsStreamProvider).asData?.value ?? const [];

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
                    context.go('/home');
                  }
                },
              ),
              title: const Text('My Clinical Information'),
            ),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                PmosCard(
                  softPink: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.medical_information_outlined,
                            color: isDark
                                ? PmosColors.darkPrimaryAccent
                                : PmosColors.lightAccessibleButtonPink,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Optional Clinical Records',
                              style: Theme.of(themedCtx).textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'This section is completely optional and is never required for Stage 1 Preliminary Symptom Assessment. Entries you add here are stored separately, display their source level clearly, and do not automatically establish PMOS or override assessment results.',
                        style: Theme.of(themedCtx).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => _openEditor(),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Add Clinical Record'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                if (records.isEmpty)
                  PmosCard(
                    child: Text(
                      'No clinical records added yet. You do not need lab results or medical reports to use Flora or PMOS Assessment.',
                      style: Theme.of(themedCtx).textTheme.bodyMedium,
                    ),
                  )
                else
                  ...records.map((rec) {
                    final source = ClinicalSourceType.fromKey(rec.sourceType);
                    final priorDiag =
                        TriStateAnswer.fromKey(rec.priorPmosDiagnosis);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: PmosCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                _SourceBadge(sourceType: source),
                                if (rec.diagnosisDate != null)
                                  Text(
                                    'Date: ${rec.diagnosisDate}',
                                    style:
                                        Theme.of(themedCtx).textTheme.bodySmall,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            if (priorDiag != null)
                              _DetailLine(
                                label:
                                    'Prior PMOS / historical PCOS diagnosis',
                                value: [
                                  priorDiag.label,
                                  if (rec.diagnosisTerminology != null)
                                    rec.diagnosisTerminology!,
                                ].join(' • '),
                              )
                            else if (rec.diagnosisTerminology != null)
                              _DetailLine(
                                label: 'Recorded diagnosis label',
                                value: rec.diagnosisTerminology!,
                              ),
                            if (rec.doctorAssessment != null)
                              _DetailLine(
                                label: 'Doctor\'s assessment',
                                value: rec.doctorAssessment!,
                              ),
                            if (rec.ultrasoundFindings != null)
                              _DetailLine(
                                label: 'Ultrasound findings',
                                value: rec.ultrasoundFindings!,
                              ),
                            if (rec.hormonalTestResults != null)
                              _DetailLine(
                                label: 'Hormonal test results',
                                value: rec.hormonalTestResults!,
                              ),
                            if (rec.metabolicTestResults != null)
                              _DetailLine(
                                label: 'Metabolic test results',
                                value: rec.metabolicTestResults!,
                              ),
                            if (rec.medicationHistory != null)
                              _DetailLine(
                                label: 'Medication history',
                                value: rec.medicationHistory!,
                              ),
                            if (rec.otherMedicalHistory != null)
                              _DetailLine(
                                label: 'Other medical history',
                                value: rec.otherMedicalHistory!,
                              ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () => _openEditor(existing: rec),
                                  icon:
                                      const Icon(Icons.edit_outlined, size: 18),
                                  label: const Text('Edit'),
                                ),
                                TextButton.icon(
                                  onPressed: () => _confirmDelete(rec),
                                  icon: const Icon(Icons.delete_outline,
                                      size: 18),
                                  label: const Text('Delete'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SourceBadge extends StatelessWidget {
  const _SourceBadge({required this.sourceType});

  final ClinicalSourceType sourceType;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bg;
    final Color fg;
    final IconData icon;

    switch (sourceType) {
      case ClinicalSourceType.clinicianConfirmed:
        bg = isDark
            ? PmosColors.darkPrimaryAccent
            : PmosColors.lightAccessibleButtonPink;
        fg = isDark ? PmosColors.darkBackground : Colors.white;
        icon = Icons.verified_outlined;
      case ClinicalSourceType.medicalReport:
        bg = isDark
            ? PmosColors.darkSoftPinkSurface
            : PmosColors.lightSoftPinkSurface;
        fg = isDark ? PmosColors.darkPrimaryText : PmosColors.lightPrimaryText;
        icon = Icons.description_outlined;
      case ClinicalSourceType.userEntered:
        bg = isDark
            ? PmosColors.darkUnselectedState
            : PmosColors.lightUnselectedState;
        fg = isDark ? PmosColors.darkPrimaryText : PmosColors.lightPrimaryText;
        icon = Icons.edit_note_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? PmosColors.darkBorder : PmosColors.lightBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: fg),
          const SizedBox(width: 6),
          Text(
            sourceType.label,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 2),
          Text(value, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
