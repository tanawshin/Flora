import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_utils.dart';
import '../../data/database/app_database.dart';
import '../../data/models/period_with_days.dart';
import '../../pmos/pmos_models.dart';
import '../../pmos/pmos_screening_engine.dart';
import '../../pmos/pmos_theme_config.dart';
import '../../prediction/cycle_calculator.dart';
import '../../prediction/prediction_models.dart';
import '../../shared/providers/app_providers.dart';
import 'widgets/pmos_widgets.dart';

enum _PmosViewMode { hub, questionnaire, result }

class PmosScreeningScreen extends ConsumerStatefulWidget {
  const PmosScreeningScreen({super.key});

  @override
  ConsumerState<PmosScreeningScreen> createState() =>
      _PmosScreeningScreenState();
}

class _PmosScreeningScreenState extends ConsumerState<PmosScreeningScreen> {
  _PmosViewMode _viewMode = _PmosViewMode.hub;
  String? _activeScreeningId;
  PmosScreeningAnswers _answers = const PmosScreeningAnswers();
  PmosScreeningResult? _viewedResult;
  bool _busy = false;
  bool _showMfgGuide = false;

  // Text controllers synchronized with active questionnaire fields
  final _ageCtrl = TextEditingController();
  final _menarcheCtrl = TextEditingController();
  final _avgCycleCtrl = TextEditingController();
  final _longestGapCtrl = TextEditingController();
  final _periodDurationCtrl = TextEditingController();
  final _irregularOnsetCtrl = TextEditingController();
  final _hairOnsetCtrl = TextEditingController();
  final _acneOnsetCtrl = TextEditingController();
  final _skinOnsetCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _waistCtrl = TextEditingController();
  final _weightTimeframeCtrl = TextEditingController();
  final _sleepHoursCtrl = TextEditingController();
  final _medsNoteCtrl = TextEditingController();

  String? _ageError;
  String? _menarcheError;
  String? _cycleLenError;
  String? _longestGapError;
  String? _durationError;
  String? _weightError;
  String? _heightError;
  String? _waistError;
  String? _sleepError;

  static const List<String> _stepTitles = [
    'Menstrual & Reproductive History',
    'Hormonal & Dermatological Symptoms',
    'Metabolic Health',
    'Hereditary & Family History',
    'Lifestyle & General Well-being',
    'Medical History & Safety Checks',
  ];

  static const List<String> _hairAreas = [
    'Chin',
    'Upper lip',
    'Chest',
    'Abdomen',
    'Back',
    'Other body areas',
  ];

  static const List<String> _acneRegions = [
    'Face',
    'Jawline',
    'Chest',
    'Back',
  ];

  static const List<String> _scalpPatterns = [
    'Hair thinning',
    'Widening hair part',
    'Loss around crown',
    'Increased hair shedding',
  ];

  static const List<String> _relatives = [
    'Mother',
    'Sister',
    'Aunt',
    'Grandmother',
    'Other close relative',
  ];

  @override
  void dispose() {
    _ageCtrl.dispose();
    _menarcheCtrl.dispose();
    _avgCycleCtrl.dispose();
    _longestGapCtrl.dispose();
    _periodDurationCtrl.dispose();
    _irregularOnsetCtrl.dispose();
    _hairOnsetCtrl.dispose();
    _acneOnsetCtrl.dispose();
    _skinOnsetCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _waistCtrl.dispose();
    _weightTimeframeCtrl.dispose();
    _sleepHoursCtrl.dispose();
    _medsNoteCtrl.dispose();
    super.dispose();
  }

  void _populateControllersFromAnswers(PmosScreeningAnswers a) {
    _ageCtrl.text = a.currentAge?.toString() ?? '';
    _menarcheCtrl.text = a.menarcheAge?.toString() ?? '';
    _avgCycleCtrl.text = a.averageCycleLengthDays?.toString() ?? '';
    _longestGapCtrl.text = a.longestIntervalDays?.toString() ?? '';
    _periodDurationCtrl.text = a.typicalPeriodDurationDays?.toString() ?? '';
    _irregularOnsetCtrl.text = a.irregularityOnsetDescription ?? '';
    _hairOnsetCtrl.text = a.unwantedHairOnset ?? '';
    _acneOnsetCtrl.text = a.acneOnset ?? '';
    _skinOnsetCtrl.text = a.skinChangesOnset ?? '';
    _weightCtrl.text = a.weightKg?.toString() ?? '';
    _heightCtrl.text = a.heightCm?.toString() ?? '';
    _waistCtrl.text = a.waistCm?.toString() ?? '';
    _weightTimeframeCtrl.text = a.weightChangeTimeframe ?? '';
    _sleepHoursCtrl.text = a.averageSleepHours?.toString() ?? '';
    _medsNoteCtrl.text = a.affectingMedicationsNote ?? '';
    _ageError = null;
    _menarcheError = null;
    _cycleLenError = null;
    _longestGapError = null;
    _durationError = null;
    _weightError = null;
    _heightError = null;
    _waistError = null;
    _sleepError = null;
  }

  Future<void> _startNewScreening() async {
    setState(() => _busy = true);
    try {
      final repo = ref.read(pmosRepositoryProvider);
      final draft = await repo.createDraftScreening();
      if (!mounted) return;
      _answers = const PmosScreeningAnswers();
      _populateControllersFromAnswers(_answers);
      setState(() {
        _activeScreeningId = draft.id;
        _viewedResult = null;
        _viewMode = _PmosViewMode.questionnaire;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _resumeScreening(PmosScreening draft) {
    final parsed = PmosScreeningAnswers.fromJsonString(draft.answersJson);
    _answers = parsed;
    _populateControllersFromAnswers(parsed);
    setState(() {
      _activeScreeningId = draft.id;
      _viewedResult = null;
      _viewMode = _PmosViewMode.questionnaire;
    });
  }

  void _updateAnswers(PmosScreeningAnswers next) {
    setState(() => _answers = next);
    final id = _activeScreeningId;
    if (id != null) {
      ref.read(pmosRepositoryProvider).autosaveDraftScreening(id, next);
    }
  }

  Future<void> _completeScreening() async {
    final id = _activeScreeningId;
    if (id == null) return;
    setState(() => _busy = true);
    try {
      final result = await ref
          .read(pmosRepositoryProvider)
          .completeScreening(id, _answers);
      if (!mounted) return;
      setState(() {
        _viewedResult = result;
        _viewMode = _PmosViewMode.result;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showLearnMoreDialog(BuildContext dialogContext) async {
    await showDialog<void>(
      context: dialogContext,
      builder: (ctx) => PmosDialog(
        title: 'About PMOS Assessment',
        icon: Icons.info_outline_rounded,
        content: const Text(
          'Flora\'s PMOS Assessment Support uses a two-stage informational workflow:\n\n'
          '• Stage 1 (Preliminary Symptom Assessment): an adaptive, five-category questionnaire covering menstrual history, hormonal/dermatological signs, metabolic context, family history, and general well-being, with separate adult and adolescent pathways.\n'
          '• Stage 2 (Clinical Assessment & Medical Evidence): optional space for healthcare-recorded physical examinations, blood hormone/metabolic lab tests, pelvic ultrasound findings, and AMH records.\n'
          '• Skipped questions remain recorded as missing information rather than negative answers.\n'
          '• Neither Stage 1 nor Stage 2 diagnoses PMOS or replaces clinical evaluation, and neither alters Flora\'s cycle prediction engine.',
        ),
        actions: [
          PmosDialogAction(
            label: 'Got it',
            style: PmosDialogActionStyle.primary,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inProgressDraft =
        ref.watch(inProgressPmosScreeningProvider).asData?.value;
    final completedScreenings =
        ref.watch(completedPmosScreeningsProvider).asData?.value ?? const [];
    final periods =
        ref.watch(periodsWithDaysProvider).asData?.value ?? const [];
    final profile = ref.watch(userProfileStreamProvider).asData?.value;
    final clinicalStatus = ref.watch(pmosClinicalStatusProvider);

    return PmosThemeScope(
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(
            leading: IconButton(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () {
                if (_viewMode != _PmosViewMode.hub) {
                  setState(() => _viewMode = _PmosViewMode.hub);
                } else if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/home');
                }
              },
            ),
            title: const Text('PMOS Assessment'),
            actions: [
              if (_viewMode == _PmosViewMode.questionnaire)
                TextButton(
                  onPressed: () => setState(() => _viewMode = _PmosViewMode.hub),
                  child: const Text('Save & Exit'),
                ),
            ],
          ),
          body: switch (_viewMode) {
            _PmosViewMode.hub => _buildHubView(
                context,
                inProgressDraft: inProgressDraft,
                completed: completedScreenings,
                clinicalStatus: clinicalStatus,
              ),
            _PmosViewMode.questionnaire => _buildQuestionnaireView(
                context,
                periods: periods,
                profile: profile,
              ),
            _PmosViewMode.result => _buildResultView(context, _viewedResult!),
          },
        ),
      ),
    );
  }

  Widget _buildHubView(
    BuildContext context, {
    required PmosScreening? inProgressDraft,
    required List<PmosScreening> completed,
    required PmosClinicalStatusSummary clinicalStatus,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        PmosCard(
          softPink: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark
                          ? PmosColors.darkCardBackground
                          : PmosColors.lightCardBackground,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.spa_outlined,
                      color: isDark
                          ? PmosColors.darkPrimaryAccent
                          : PmosColors.lightAccessibleButtonPink,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Stage 1: Preliminary Symptom Assessment',
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: isDark
                                        ? PmosColors.darkPrimaryAccent
                                        : PmosColors.lightAccessibleButtonPink,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'PMOS Assessment',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                PmosScreeningEngine.introDescription,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 18),
              if (inProgressDraft != null) ...[
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed:
                        _busy ? null : () => _resumeScreening(inProgressDraft),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Resume Assessment'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : _startNewScreening,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Start Assessment'),
                  ),
                ),
              ] else ...[
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _busy ? null : _startNewScreening,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Start Assessment'),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _showLearnMoreDialog(context),
                      child: const Text('Learn More'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/home');
                        }
                      },
                      child: const Text('Not Now'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        PmosCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Clinical Information Status',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Flora separates user-reported symptoms, lab or imaging tests, clinical evaluation, and prior diagnoses.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _PmosStatusTag(
                    label: 'Symptoms Reported',
                    active: clinicalStatus.symptomsReported,
                  ),
                  _PmosStatusTag(
                    label: 'Tests Recorded',
                    active: clinicalStatus.testsRecorded,
                  ),
                  _PmosStatusTag(
                    label: 'Clinical Evaluation Recorded',
                    active: clinicalStatus.clinicalEvaluationRecorded,
                  ),
                  _PmosStatusTag(
                    label: 'Previous Diagnosis Recorded',
                    active: clinicalStatus.previousDiagnosisRecorded,
                  ),
                  const _PmosStatusTag(
                    label: PmosClinicalStatusSummary.alwaysNotEstablishedLabel,
                    active: false,
                    highlightInformational: true,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        PmosCard(
          onTap: () => context.push('/pmos/clinical-assessment'),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: (isDark
                        ? PmosColors.darkPrimaryAccent
                        : PmosColors.lightPrimaryAccent)
                    .withValues(alpha: 0.16),
                foregroundColor: isDark
                    ? PmosColors.darkPrimaryAccent
                    : PmosColors.lightAccessibleButtonPink,
                child: const Icon(Icons.biotech_outlined),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Stage 2: Clinical Assessment',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Record hormone blood tests, physical evaluation, ultrasound & AMH observations separately from symptom screening.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
        const SizedBox(height: 12),
        PmosCard(
          onTap: () => context.push('/pmos/clinical'),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: (isDark
                        ? PmosColors.darkPrimaryAccent
                        : PmosColors.lightPrimaryAccent)
                    .withValues(alpha: 0.16),
                foregroundColor: isDark
                    ? PmosColors.darkPrimaryAccent
                    : PmosColors.lightAccessibleButtonPink,
                child: const Icon(Icons.medical_information_outlined),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Clinical Information (Optional)',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Voluntarily store prior diagnoses, medications, and clinician summary notes.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Assessment History (${completed.length})',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 10),
        if (completed.isEmpty)
          PmosCard(
            child: Text(
              'No completed PMOS assessments yet. You can start whenever you wish—or skip this module completely.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          )
        else
          ...completed.map((entry) {
            final res = entry.resultSummaryJson != null
                ? PmosScreeningResult.fromJsonString(entry.resultSummaryJson!)
                : null;
            final outcome = PmosScreeningOutcome.fromKey(entry.resultCategory);
            final when = (entry.completedAt ?? entry.updatedAt).toLocal();
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PmosCard(
                onTap: res == null
                    ? null
                    : () => setState(() {
                          _viewedResult = res;
                          _viewMode = _PmosViewMode.result;
                        }),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: isDark
                          ? PmosColors.darkPrimaryAccent
                          : PmosColors.lightAccessibleButtonPink,
                      foregroundColor: isDark
                          ? PmosColors.darkBackground
                          : Colors.white,
                      child: const Icon(Icons.assignment_turned_in_outlined,
                          size: 18),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            outcome.label,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            [
                              FloraDateUtils.formatMedium(when),
                              if (res != null) res.pathway.label,
                            ].join(' • '),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Delete assessment',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => PmosDialog(
                            title: 'Delete Assessment Entry?',
                            content: const Text(
                              'Remove this completed assessment from your history?',
                            ),
                            actions: [
                              PmosDialogAction(
                                label: 'Cancel',
                                style: PmosDialogActionStyle.text,
                                onPressed: () => Navigator.of(ctx).pop(false),
                              ),
                              PmosDialogAction(
                                label: 'Delete',
                                style: PmosDialogActionStyle.destructive,
                                onPressed: () => Navigator.of(ctx).pop(true),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          await ref
                              .read(pmosRepositoryProvider)
                              .softDeleteScreening(entry.id);
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildQuestionnaireView(
    BuildContext context, {
    required List<PeriodWithDays> periods,
    required UserProfile? profile,
  }) {
    final step = _answers.currentStep.clamp(0, 5);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Step ${step + 1} of 6',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  Flexible(
                    child: Text(
                      _stepTitles[step],
                      textAlign: TextAlign.end,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (step + 1) / 6.0,
                  minHeight: 7,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              if (step == 0)
                _buildStep1MenstrualHistory(context, periods, profile),
              if (step == 1) _buildStep2HormonalDermatological(context),
              if (step == 2) _buildStep3MetabolicHealth(context),
              if (step == 3) _buildStep4FamilyHistory(context),
              if (step == 4) _buildStep5LifestyleWellbeing(context),
              if (step == 5) _buildStep6MedicalAndSafety(context),
              const SizedBox(height: 20),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  if (step > 0)
                    OutlinedButton.icon(
                      onPressed: () => _updateAnswers(
                        _answers.copyWith(currentStep: step - 1),
                      ),
                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      label: const Text('Back'),
                    ),
                  if (step < 5) ...[
                    TextButton(
                      onPressed: () => _updateAnswers(
                        _answers.copyWith(currentStep: step + 1),
                      ),
                      child: const Text('Skip Step'),
                    ),
                    FilledButton.icon(
                      onPressed: () => _updateAnswers(
                        _answers.copyWith(currentStep: step + 1),
                      ),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      label: const Text('Next'),
                    ),
                  ] else
                    FilledButton.icon(
                      onPressed: _busy ? null : _completeScreening,
                      icon: const Icon(Icons.check_circle_outline_rounded,
                          size: 18),
                      label: const Text('View Assessment Summary'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep1MenstrualHistory(
    BuildContext context,
    List<PeriodWithDays> periods,
    UserProfile? profile,
  ) {
    final historySummary = CycleCalculator.processHistory(
      periods
          .map(
            (p) => MenstrualRecordInput(
              id: p.period.id,
              startDate: p.startDate,
              endDate: p.endDate,
              isOngoing: p.isOngoing,
            ),
          )
          .toList(),
    );
    final completedIntervals =
        historySummary.allIntervals.map((e) => e.lengthDays).toList();
    final avgCycleObserved = completedIntervals.isNotEmpty
        ? (completedIntervals.reduce((a, b) => a + b) /
                completedIntervals.length)
            .round()
        : profile?.preferredCycleLength;
    final longestObserved = completedIntervals.isNotEmpty
        ? completedIntervals.reduce((a, b) => a > b ? a : b)
        : null;
    final bleedingDurations = periods
        .map((p) => p.completedBleedingDurationDays)
        .whereType<int>()
        .toList();
    final avgBleedObserved = bleedingDurations.isNotEmpty
        ? (bleedingDurations.reduce((a, b) => a + b) / bleedingDurations.length)
            .round()
        : profile?.preferredBleedingDuration;

    final showIrregularFollowUp =
        _answers.periodRegularity == PeriodRegularityAnswer.irregular ||
            _answers.missedPeriods == TriStateAnswer.yes ||
            (_answers.averageCycleLengthDays != null &&
                (_answers.averageCycleLengthDays! < 21 ||
                    _answers.averageCycleLengthDays! > 35));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (periods.isNotEmpty ||
            avgCycleObserved != null ||
            avgBleedObserved != null) ...[
          PmosCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Existing Flora Cycle Data',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    if (avgCycleObserved != null)
                      'Average cycle: ~$avgCycleObserved days',
                    if (longestObserved != null)
                      'Longest recorded interval: $longestObserved days',
                    if (avgBleedObserved != null)
                      'Typical period duration: ~$avgBleedObserved days',
                  ].join(' • '),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () {
                    final next = _answers.copyWith(
                      averageCycleLengthDays: avgCycleObserved,
                      longestIntervalDays: longestObserved,
                      typicalPeriodDurationDays: avgBleedObserved,
                    );
                    _avgCycleCtrl.text =
                        next.averageCycleLengthDays?.toString() ?? '';
                    _longestGapCtrl.text =
                        next.longestIntervalDays?.toString() ?? '';
                    _periodDurationCtrl.text =
                        next.typicalPeriodDurationDays?.toString() ?? '';
                    _updateAnswers(next);
                  },
                  icon: const Icon(Icons.sync_alt_rounded, size: 18),
                  label: const Text('Pre-fill for Review'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        PmosCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'You can skip any question. Unanswered questions stay recorded as missing information.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _ageCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Current age (years, optional)',
                  errorText: _ageError,
                ),
                onChanged: (raw) {
                  final val = raw.trim().isEmpty ? null : int.tryParse(raw.trim());
                  setState(() {
                    _ageError = raw.trim().isNotEmpty &&
                            (val == null || val < 9 || val > 85)
                        ? 'Enter an age between 9 and 85'
                        : null;
                  });
                  if (_ageError == null) {
                    _updateAnswers(
                      _answers.copyWith(
                        currentAge: val,
                        clearCurrentAge: val == null,
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _menarcheCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Age at first period / menarche (optional)',
                  errorText: _menarcheError,
                ),
                onChanged: (raw) {
                  final val = raw.trim().isEmpty ? null : int.tryParse(raw.trim());
                  setState(() {
                    _menarcheError = raw.trim().isNotEmpty &&
                            (val == null || val < 7 || val > 25)
                        ? 'Enter an age between 7 and 25'
                        : null;
                  });
                  if (_menarcheError == null) {
                    _updateAnswers(
                      _answers.copyWith(
                        menarcheAge: val,
                        clearMenarcheAge: val == null,
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 16),
              Text(
                'How regular are your periods typically?',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: PeriodRegularityAnswer.values.map((opt) {
                  final selected = _answers.periodRegularity == opt;
                  return ChoiceChip(
                    label: Text(opt.label),
                    selected: selected,
                    onSelected: (_) => _updateAnswers(
                      _answers.copyWith(
                        periodRegularity: selected ? null : opt,
                        clearPeriodRegularity: selected,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _avgCycleCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Average cycle length in days (if known)',
                  errorText: _cycleLenError,
                ),
                onChanged: (raw) {
                  final val = raw.trim().isEmpty ? null : int.tryParse(raw.trim());
                  setState(() {
                    _cycleLenError = raw.trim().isNotEmpty &&
                            (val == null || val < 10 || val > 365)
                        ? 'Enter a cycle length between 10 and 365 days'
                        : null;
                  });
                  if (_cycleLenError == null) {
                    _updateAnswers(
                      _answers.copyWith(
                        averageCycleLengthDays: val,
                        clearAverageCycleLengthDays: val == null,
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _periodDurationCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Typical bleeding duration in days (optional)',
                  errorText: _durationError,
                ),
                onChanged: (raw) {
                  final val = raw.trim().isEmpty ? null : int.tryParse(raw.trim());
                  setState(() {
                    _durationError = raw.trim().isNotEmpty &&
                            (val == null || val < 1 || val > 30)
                        ? 'Enter a duration between 1 and 30 days'
                        : null;
                  });
                  if (_durationError == null) {
                    _updateAnswers(
                      _answers.copyWith(
                        typicalPeriodDurationDays: val,
                        clearTypicalPeriodDurationDays: val == null,
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 14),
              _TriStateQuestion(
                title: 'Have you missed periods (outside pregnancy)?',
                value: _answers.missedPeriods,
                onChanged: (v) => _updateAnswers(
                  _answers.copyWith(
                    missedPeriods: v,
                    clearMissedPeriods: v == null,
                  ),
                ),
              ),
              if (showIrregularFollowUp) ...[
                const SizedBox(height: 14),
                TextField(
                  controller: _longestGapCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Longest interval between periods (days)',
                    errorText: _longestGapError,
                  ),
                  onChanged: (raw) {
                    final val =
                        raw.trim().isEmpty ? null : int.tryParse(raw.trim());
                    setState(() {
                      _longestGapError = raw.trim().isNotEmpty &&
                              (val == null || val < 14 || val > 730)
                          ? 'Enter an interval between 14 and 730 days'
                          : null;
                    });
                    if (_longestGapError == null) {
                      _updateAnswers(
                        _answers.copyWith(
                          longestIntervalDays: val,
                          clearLongestIntervalDays: val == null,
                        ),
                      );
                    }
                  },
                ),
                const SizedBox(height: 14),
                _TriStateQuestion(
                  title: 'Has menstrual irregularity been persistent over time?',
                  value: _answers.irregularityPersistent,
                  onChanged: (v) => _updateAnswers(
                    _answers.copyWith(
                      irregularityPersistent: v,
                      clearIrregularityPersistent: v == null,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _irregularOnsetCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Approximate age/time irregularity began',
                    hintText: 'e.g., since age 16, or past 2 years',
                  ),
                  onChanged: (v) => _updateAnswers(
                    _answers.copyWith(irregularityOnsetDescription: v),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              _TriStateQuestion(
                title: 'Have your menstrual patterns changed noticeably over time?',
                value: _answers.patternsChangedOverTime,
                onChanged: (v) => _updateAnswers(
                  _answers.copyWith(
                    patternsChangedOverTime: v,
                    clearPatternsChangedOverTime: v == null,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _TriStateQuestion(
                title: 'Do you currently use hormonal contraception?',
                value: _answers.hormonalContraception,
                onChanged: (v) => _updateAnswers(
                  _answers.copyWith(
                    hormonalContraception: v,
                    clearHormonalContraception: v == null,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Pregnancy or breastfeeding context',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: PregnancyContext.values.map((ctxOpt) {
                  final selected = _answers.pregnancyContext == ctxOpt;
                  return ChoiceChip(
                    label: Text(ctxOpt.label),
                    selected: selected,
                    onSelected: (_) => _updateAnswers(
                      _answers.copyWith(
                        pregnancyContext: selected ? null : ctxOpt,
                        clearPregnancyContext: selected,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep2HormonalDermatological(BuildContext context) {
    final skinPositive =
        _answers.skinDarkeningOrThickening == TriStateAnswer.yes ||
            _answers.skinTags == TriStateAnswer.yes;

    return PmosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TriStateQuestion(
            title: 'Have you noticed unwanted facial or body hair growth?',
            value: _answers.unwantedHair,
            onChanged: (v) => _updateAnswers(
              _answers.copyWith(
                unwantedHair: v,
                clearUnwantedHair: v == null,
              ),
            ),
          ),
          if (_answers.unwantedHair == TriStateAnswer.yes) ...[
            const SizedBox(height: 12),
            Text('Affected areas', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            _MultiStringChips(
              options: _hairAreas,
              selected: _answers.unwantedHairAreas,
              onChanged: (list) =>
                  _updateAnswers(_answers.copyWith(unwantedHairAreas: list)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _hairOnsetCtrl,
              decoration: const InputDecoration(
                labelText: 'When did this hair growth begin?',
              ),
              onChanged: (v) =>
                  _updateAnswers(_answers.copyWith(unwantedHairOnset: v)),
            ),
            const SizedBox(height: 12),
            _TriStateQuestion(
              title: 'Has it become more noticeable over time?',
              value: _answers.unwantedHairProgressive,
              onChanged: (v) => _updateAnswers(
                _answers.copyWith(
                  unwantedHairProgressive: v,
                  clearUnwantedHairProgressive: v == null,
                ),
              ),
            ),
            const SizedBox(height: 12),
            _TriStateQuestion(
              title: 'Is this unwanted hair growth persistent?',
              value: _answers.unwantedHairPersistent,
              onChanged: (v) => _updateAnswers(
                _answers.copyWith(
                  unwantedHairPersistent: v,
                  clearUnwantedHairPersistent: v == null,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Frequency of hair removal',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: HairRemovalFrequency.values.map((freq) {
                final selected = _answers.hairRemovalFrequency == freq;
                return ChoiceChip(
                  label: Text(freq.label),
                  selected: selected,
                  onSelected: (_) => _updateAnswers(
                    _answers.copyWith(
                      hairRemovalFrequency: selected ? null : freq,
                      clearHairRemovalFrequency: selected,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => setState(() => _showMfgGuide = !_showMfgGuide),
              icon: Icon(
                _showMfgGuide
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
              ),
              label: const Text(
                'Optional: 9-Area Self-Assessment (mFG Guide)',
              ),
            ),
            if (_showMfgGuide) ...[
              const SizedBox(height: 10),
              Text(
                'Optional self-reported guide (0 = minimal/none, 4 = extensive). This never independently determines a screening result.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              ...MfgBodyAreas.labels.entries.map((entry) {
                final score = _answers.mfgSelfRatings[entry.key];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.value,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        children: [0, 1, 2, 3, 4].map((val) {
                          final sel = score == val;
                          return ChoiceChip(
                            label: Text('$val'),
                            selected: sel,
                            onSelected: (_) {
                              final updated = Map<String, int>.from(
                                _answers.mfgSelfRatings,
                              );
                              if (sel) {
                                updated.remove(entry.key);
                              } else {
                                updated[entry.key] = val;
                              }
                              _updateAnswers(
                                _answers.copyWith(mfgSelfRatings: updated),
                              );
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
          const Divider(height: 28),
          _TriStateQuestion(
            title: 'Do you experience acne?',
            value: _answers.hasAcne,
            onChanged: (v) => _updateAnswers(
              _answers.copyWith(hasAcne: v, clearHasAcne: v == null),
            ),
          ),
          if (_answers.hasAcne == TriStateAnswer.yes) ...[
            const SizedBox(height: 10),
            Text('Severity', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AcneSeverity.values.map((sev) {
                final selected = _answers.acneSeverity == sev;
                return ChoiceChip(
                  label: Text(sev.label),
                  selected: selected,
                  onSelected: (_) => _updateAnswers(
                    _answers.copyWith(
                      acneSeverity: selected ? null : sev,
                      clearAcneSeverity: selected,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            Text('Location', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            _MultiStringChips(
              options: _acneRegions,
              selected: _answers.acneLocations,
              onChanged: (list) =>
                  _updateAnswers(_answers.copyWith(acneLocations: list)),
            ),
            const SizedBox(height: 10),
            _TriStateQuestion(
              title: 'Is the acne persistent or recurring?',
              value: _answers.acnePersistent,
              onChanged: (v) => _updateAnswers(
                _answers.copyWith(
                  acnePersistent: v,
                  clearAcnePersistent: v == null,
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _acneOnsetCtrl,
              decoration: const InputDecoration(
                labelText: 'Approximate acne onset (optional)',
              ),
              onChanged: (v) =>
                  _updateAnswers(_answers.copyWith(acneOnset: v)),
            ),
          ],
          const Divider(height: 28),
          _TriStateQuestion(
            title: 'Have you noticed scalp hair thinning or increased shedding?',
            value: _answers.scalpHairChanges,
            onChanged: (v) => _updateAnswers(
              _answers.copyWith(
                scalpHairChanges: v,
                clearScalpHairChanges: v == null,
              ),
            ),
          ),
          if (_answers.scalpHairChanges == TriStateAnswer.yes) ...[
            const SizedBox(height: 10),
            _MultiStringChips(
              options: _scalpPatterns,
              selected: _answers.scalpHairPatterns,
              onChanged: (list) =>
                  _updateAnswers(_answers.copyWith(scalpHairPatterns: list)),
            ),
            const SizedBox(height: 10),
            _TriStateQuestion(
              title: 'Has it progressed over time?',
              value: _answers.scalpHairProgressive,
              onChanged: (v) => _updateAnswers(
                _answers.copyWith(
                  scalpHairProgressive: v,
                  clearScalpHairProgressive: v == null,
                ),
              ),
            ),
          ],
          const Divider(height: 28),
          _TriStateQuestion(
            title:
                'Darkened or thickened skin patches around neck, armpits, or groin?',
            value: _answers.skinDarkeningOrThickening,
            onChanged: (v) => _updateAnswers(
              _answers.copyWith(
                skinDarkeningOrThickening: v,
                clearSkinDarkeningOrThickening: v == null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _TriStateQuestion(
            title: 'Have you noticed skin tags?',
            value: _answers.skinTags,
            onChanged: (v) => _updateAnswers(
              _answers.copyWith(skinTags: v, clearSkinTags: v == null),
            ),
          ),
          if (skinPositive) ...[
            const SizedBox(height: 10),
            TextField(
              controller: _skinOnsetCtrl,
              decoration: const InputDecoration(
                labelText: 'When did those skin changes first appear?',
              ),
              onChanged: (v) =>
                  _updateAnswers(_answers.copyWith(skinChangesOnset: v)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStep3MetabolicHealth(BuildContext context) {
    final bmi = _answers.computedBmi;
    return PmosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Optional metabolic health context. These factors never independently determine a PMOS screening outcome.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _weightCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Current weight in kg (optional)',
              errorText: _weightError,
            ),
            onChanged: (raw) {
              final val =
                  raw.trim().isEmpty ? null : double.tryParse(raw.trim());
              setState(() {
                _weightError = raw.trim().isNotEmpty &&
                        (val == null || val < 20 || val > 350)
                    ? 'Enter a weight between 20 and 350 kg'
                    : null;
              });
              if (_weightError == null) {
                _updateAnswers(
                  _answers.copyWith(
                    weightKg: val,
                    clearWeightKg: val == null,
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _heightCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Height in cm (optional)',
              errorText: _heightError,
            ),
            onChanged: (raw) {
              final val =
                  raw.trim().isEmpty ? null : double.tryParse(raw.trim());
              setState(() {
                _heightError = raw.trim().isNotEmpty &&
                        (val == null || val < 90 || val > 250)
                    ? 'Enter a height between 90 and 250 cm'
                    : null;
              });
              if (_heightError == null) {
                _updateAnswers(
                  _answers.copyWith(
                    heightCm: val,
                    clearHeightCm: val == null,
                  ),
                );
              }
            },
          ),
          if (bmi != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? PmosColors.darkSoftPinkSurface
                    : PmosColors.lightSoftPinkSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? PmosColors.darkBorder
                      : PmosColors.lightBorder,
                ),
              ),
              child: Text(
                'Calculated BMI: ${bmi.toStringAsFixed(1)} kg/m² (supporting context only)',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _waistCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Waist circumference in cm (optional)',
              errorText: _waistError,
            ),
            onChanged: (raw) {
              final val =
                  raw.trim().isEmpty ? null : double.tryParse(raw.trim());
              setState(() {
                _waistError = raw.trim().isNotEmpty &&
                        (val == null || val < 40 || val > 220)
                    ? 'Enter a waist size between 40 and 220 cm'
                    : null;
              });
              if (_waistError == null) {
                _updateAnswers(
                  _answers.copyWith(waistCm: val, clearWaistCm: val == null),
                );
              }
            },
          ),
          const SizedBox(height: 14),
          _TriStateQuestion(
            title: 'Have you experienced noticeable weight changes?',
            value: _answers.weightChanges,
            onChanged: (v) => _updateAnswers(
              _answers.copyWith(
                weightChanges: v,
                clearWeightChanges: v == null,
              ),
            ),
          ),
          if (_answers.weightChanges == TriStateAnswer.yes) ...[
            const SizedBox(height: 10),
            _TriStateQuestion(
              title: 'Were those weight changes unexplained?',
              value: _answers.unexplainedWeightChanges,
              onChanged: (v) => _updateAnswers(
                _answers.copyWith(
                  unexplainedWeightChanges: v,
                  clearUnexplainedWeightChanges: v == null,
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _weightTimeframeCtrl,
              decoration: const InputDecoration(
                labelText: 'Approximate timeframe (e.g., past 6 months)',
              ),
              onChanged: (v) =>
                  _updateAnswers(_answers.copyWith(weightChangeTimeframe: v)),
            ),
          ],
          const SizedBox(height: 14),
          _TriStateQuestion(
            title: 'Difficulty managing weight despite typical habits?',
            value: _answers.difficultyManagingWeight,
            onChanged: (v) => _updateAnswers(
              _answers.copyWith(
                difficultyManagingWeight: v,
                clearDifficultyManagingWeight: v == null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _TriStateQuestion(
            title: 'Previous history of prediabetes or type 2 diabetes?',
            value: _answers.historyPrediabetesOrDiabetes,
            onChanged: (v) => _updateAnswers(
              _answers.copyWith(
                historyPrediabetesOrDiabetes: v,
                clearHistoryPrediabetesOrDiabetes: v == null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _TriStateQuestion(
            title: 'Known insulin resistance?',
            value: _answers.knownInsulinResistance,
            onChanged: (v) => _updateAnswers(
              _answers.copyWith(
                knownInsulinResistance: v,
                clearKnownInsulinResistance: v == null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _TriStateQuestion(
            title: 'History of hypertension (high blood pressure)?',
            value: _answers.historyHypertension,
            onChanged: (v) => _updateAnswers(
              _answers.copyWith(
                historyHypertension: v,
                clearHistoryHypertension: v == null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _TriStateQuestion(
            title: 'Abnormal cholesterol or lipid levels (if known)?',
            value: _answers.abnormalCholesterol,
            onChanged: (v) => _updateAnswers(
              _answers.copyWith(
                abnormalCholesterol: v,
                clearAbnormalCholesterol: v == null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep4FamilyHistory(BuildContext context) {
    return PmosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Family history provides supporting context only and is not treated as a diagnostic indicator.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          _FamilyHistoryBlock(
            question:
                'Close family member with PMOS (or previous diagnosis recorded as PCOS)?',
            answer: _answers.familyHistoryPmosOrPcos,
            selectedRelatives: _answers.familyPmosRelatives,
            relativeOptions: _relatives,
            onAnswerChanged: (v) => _updateAnswers(
              _answers.copyWith(
                familyHistoryPmosOrPcos: v,
                clearFamilyHistoryPmosOrPcos: v == null,
              ),
            ),
            onRelativesChanged: (list) =>
                _updateAnswers(_answers.copyWith(familyPmosRelatives: list)),
          ),
          const Divider(height: 24),
          _FamilyHistoryBlock(
            question: 'Close family member with irregular menstrual cycles?',
            answer: _answers.familyHistoryIrregularCycles,
            selectedRelatives: _answers.familyIrregularRelatives,
            relativeOptions: _relatives,
            onAnswerChanged: (v) => _updateAnswers(
              _answers.copyWith(
                familyHistoryIrregularCycles: v,
                clearFamilyHistoryIrregularCycles: v == null,
              ),
            ),
            onRelativesChanged: (list) => _updateAnswers(
              _answers.copyWith(familyIrregularRelatives: list),
            ),
          ),
          const Divider(height: 24),
          _FamilyHistoryBlock(
            question: 'Close family member with type 2 diabetes?',
            answer: _answers.familyHistoryDiabetes,
            selectedRelatives: _answers.familyDiabetesRelatives,
            relativeOptions: _relatives,
            onAnswerChanged: (v) => _updateAnswers(
              _answers.copyWith(
                familyHistoryDiabetes: v,
                clearFamilyHistoryDiabetes: v == null,
              ),
            ),
            onRelativesChanged: (list) => _updateAnswers(
              _answers.copyWith(familyDiabetesRelatives: list),
            ),
          ),
          const Divider(height: 24),
          _FamilyHistoryBlock(
            question: 'Close family member with hypertension?',
            answer: _answers.familyHistoryHypertension,
            selectedRelatives: _answers.familyHypertensionRelatives,
            relativeOptions: _relatives,
            onAnswerChanged: (v) => _updateAnswers(
              _answers.copyWith(
                familyHistoryHypertension: v,
                clearFamilyHistoryHypertension: v == null,
              ),
            ),
            onRelativesChanged: (list) => _updateAnswers(
              _answers.copyWith(familyHypertensionRelatives: list),
            ),
          ),
          const Divider(height: 24),
          _FamilyHistoryBlock(
            question:
                'Close family member with dyslipidemia or abnormal cholesterol?',
            answer: _answers.familyHistoryDyslipidemia,
            selectedRelatives: _answers.familyDyslipidemiaRelatives,
            relativeOptions: _relatives,
            onAnswerChanged: (v) => _updateAnswers(
              _answers.copyWith(
                familyHistoryDyslipidemia: v,
                clearFamilyHistoryDyslipidemia: v == null,
              ),
            ),
            onRelativesChanged: (list) => _updateAnswers(
              _answers.copyWith(familyDyslipidemiaRelatives: list),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep5LifestyleWellbeing(BuildContext context) {
    final showSleepFollowUp =
        _answers.sleepQuality == SleepQualityAnswer.fair ||
            _answers.sleepQuality == SleepQualityAnswer.poor ||
            (_answers.averageSleepHours != null &&
                _answers.averageSleepHours! < 7);

    return PmosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Optional lifestyle and well-being observations. These remain separate from core PMOS screening calculations.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _sleepHoursCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Average sleep per night in hours (optional)',
              errorText: _sleepError,
            ),
            onChanged: (raw) {
              final val =
                  raw.trim().isEmpty ? null : double.tryParse(raw.trim());
              setState(() {
                _sleepError = raw.trim().isNotEmpty &&
                        (val == null || val < 1 || val > 20)
                    ? 'Enter hours between 1 and 20'
                    : null;
              });
              if (_sleepError == null) {
                _updateAnswers(
                  _answers.copyWith(
                    averageSleepHours: val,
                    clearAverageSleepHours: val == null,
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 12),
          Text('Overall sleep quality',
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: SleepQualityAnswer.values.map((q) {
              final sel = _answers.sleepQuality == q;
              return ChoiceChip(
                label: Text(q.label),
                selected: sel,
                onSelected: (_) => _updateAnswers(
                  _answers.copyWith(
                    sleepQuality: sel ? null : q,
                    clearSleepQuality: sel,
                  ),
                ),
              );
            }).toList(),
          ),
          if (showSleepFollowUp) ...[
            const SizedBox(height: 12),
            _TriStateQuestion(
              title: 'Frequent waking during the night?',
              value: _answers.frequentNightWaking,
              onChanged: (v) => _updateAnswers(
                _answers.copyWith(
                  frequentNightWaking: v,
                  clearFrequentNightWaking: v == null,
                ),
              ),
            ),
            const SizedBox(height: 10),
            _TriStateQuestion(
              title: 'Snoring during sleep?',
              value: _answers.snoring,
              onChanged: (v) => _updateAnswers(
                _answers.copyWith(snoring: v, clearSnoring: v == null),
              ),
            ),
            const SizedBox(height: 10),
            _TriStateQuestion(
              title: 'Waking up feeling unrefreshed?',
              value: _answers.wakingUnrefreshed,
              onChanged: (v) => _updateAnswers(
                _answers.copyWith(
                  wakingUnrefreshed: v,
                  clearWakingUnrefreshed: v == null,
                ),
              ),
            ),
            const SizedBox(height: 10),
            _TriStateQuestion(
              title: 'Noticeable daytime sleepiness?',
              value: _answers.daytimeSleepiness,
              onChanged: (v) => _updateAnswers(
                _answers.copyWith(
                  daytimeSleepiness: v,
                  clearDaytimeSleepiness: v == null,
                ),
              ),
            ),
          ],
          const Divider(height: 24),
          Text('Exercise frequency',
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ExerciseFrequencyAnswer.values.map((opt) {
              final sel = _answers.exerciseFrequency == opt;
              return ChoiceChip(
                label: Text(opt.label),
                selected: sel,
                onSelected: (_) => _updateAnswers(
                  _answers.copyWith(
                    exerciseFrequency: sel ? null : opt,
                    clearExerciseFrequency: sel,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Text('General activity level',
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ActivityLevelAnswer.values.map((opt) {
              final sel = _answers.activityLevel == opt;
              return ChoiceChip(
                label: Text(opt.label),
                selected: sel,
                onSelected: (_) => _updateAnswers(
                  _answers.copyWith(
                    activityLevel: sel ? null : opt,
                    clearActivityLevel: sel,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          _TriStateQuestion(
            title: 'Mostly sedentary daily routine?',
            value: _answers.sedentaryLifestyle,
            onChanged: (v) => _updateAnswers(
              _answers.copyWith(
                sedentaryLifestyle: v,
                clearSedentaryLifestyle: v == null,
              ),
            ),
          ),
          const Divider(height: 24),
          _TriStateQuestion(
            title: 'Persistent fatigue?',
            value: _answers.persistentFatigue,
            onChanged: (v) => _updateAnswers(
              _answers.copyWith(
                persistentFatigue: v,
                clearPersistentFatigue: v == null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('Recent stress levels',
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: DailyImpactLevel.values.map((lvl) {
              final sel = _answers.stressLevel == lvl;
              return ChoiceChip(
                label: Text(lvl.label),
                selected: sel,
                onSelected: (_) => _updateAnswers(
                  _answers.copyWith(
                    stressLevel: sel ? null : lvl,
                    clearStressLevel: sel,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          _TriStateQuestion(
            title: 'Anxiety or low mood?',
            value: _answers.anxietyOrLowMood,
            onChanged: (v) => _updateAnswers(
              _answers.copyWith(
                anxietyOrLowMood: v,
                clearAnxietyOrLowMood: v == null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _TriStateQuestion(
            title: 'Body-image concerns?',
            value: _answers.bodyImageConcerns,
            onChanged: (v) => _updateAnswers(
              _answers.copyWith(
                bodyImageConcerns: v,
                clearBodyImageConcerns: v == null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Impact of symptoms on everyday activities',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: DailyImpactLevel.values.map((lvl) {
              final sel = _answers.dailyActivitiesImpact == lvl;
              return ChoiceChip(
                label: Text(lvl.label),
                selected: sel,
                onSelected: (_) => _updateAnswers(
                  _answers.copyWith(
                    dailyActivitiesImpact: sel ? null : lvl,
                    clearDailyActivitiesImpact: sel,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStep6MedicalAndSafety(BuildContext context) {
    final showVirilizationNote =
        _answers.suddenRapidHairGrowth == TriStateAnswer.yes ||
            _answers.voiceDeepeningOrVirilization == TriStateAnswer.yes;

    return PmosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Other conditions or medications can produce similar menstrual or hormonal patterns. Flora does not diagnose alternative conditions.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 14),
          _TriStateQuestion(
            title: 'Known thyroid disorder?',
            value: _answers.thyroidDisorder,
            onChanged: (v) => _updateAnswers(
              _answers.copyWith(
                thyroidDisorder: v,
                clearThyroidDisorder: v == null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _TriStateQuestion(
            title: 'Elevated prolactin (hyperprolactinemia)?',
            value: _answers.elevatedProlactin,
            onChanged: (v) => _updateAnswers(
              _answers.copyWith(
                elevatedProlactin: v,
                clearElevatedProlactin: v == null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _TriStateQuestion(
            title: 'Other known hormonal disorders?',
            value: _answers.otherHormonalDisorder,
            onChanged: (v) => _updateAnswers(
              _answers.copyWith(
                otherHormonalDisorder: v,
                clearOtherHormonalDisorder: v == null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _TriStateQuestion(
            title:
                'Breast milk discharge when not pregnant or breastfeeding?',
            value: _answers.nonPregnancyGalactorrhea,
            onChanged: (v) => _updateAnswers(
              _answers.copyWith(
                nonPregnancyGalactorrhea: v,
                clearNonPregnancyGalactorrhea: v == null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _TriStateQuestion(
            title:
                'Any medications that may affect menstrual cycles or hormones?',
            value: _answers.affectingMedications,
            onChanged: (v) => _updateAnswers(
              _answers.copyWith(
                affectingMedications: v,
                clearAffectingMedications: v == null,
              ),
            ),
          ),
          if (_answers.affectingMedications == TriStateAnswer.yes) ...[
            const SizedBox(height: 10),
            TextField(
              controller: _medsNoteCtrl,
              decoration: const InputDecoration(
                labelText: 'Medication notes (optional)',
              ),
              onChanged: (v) => _updateAnswers(
                _answers.copyWith(affectingMedicationsNote: v),
              ),
            ),
          ],
          const Divider(height: 26),
          _TriStateQuestion(
            title:
                'Have you experienced sudden or rapidly progressing unwanted hair growth?',
            value: _answers.suddenRapidHairGrowth,
            onChanged: (v) => _updateAnswers(
              _answers.copyWith(
                suddenRapidHairGrowth: v,
                clearSuddenRapidHairGrowth: v == null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _TriStateQuestion(
            title:
                'Have you noticed significant voice deepening or other rapid virilization changes?',
            value: _answers.voiceDeepeningOrVirilization,
            onChanged: (v) => _updateAnswers(
              _answers.copyWith(
                voiceDeepeningOrVirilization: v,
                clearVoiceDeepeningOrVirilization: v == null,
              ),
            ),
          ),
          if (showVirilizationNote) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF4B2B39)
                    : PmosColors.lightSoftPinkSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? PmosColors.darkSecondaryAccent
                      : PmosColors.lightPrimaryAccent,
                ),
              ),
              child: Text(
                PmosScreeningEngine.virilizationEvaluationMessage,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResultView(BuildContext context, PmosScreeningResult result) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        PmosCard(
          backgroundColor: isDark
              ? PmosColors.darkSoftPinkSurface
              : PmosColors.lightCardBackground,
          borderColor: isDark
              ? PmosColors.darkPrimaryAccent
              : PmosColors.lightAccessibleButtonPink,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: isDark
                    ? PmosColors.darkPrimaryAccent
                    : PmosColors.lightAccessibleButtonPink,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  result.disclaimer,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
        ),
        if (result.hasVirilizationNotice &&
            result.virilizationMessage != null) ...[
          const SizedBox(height: 14),
          PmosCard(
            backgroundColor: isDark
                ? const Color(0xFF4B2B39)
                : PmosColors.lightSoftPinkSurface,
            borderColor: isDark
                ? PmosColors.darkSecondaryAccent
                : PmosColors.lightPrimaryAccent,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.health_and_safety_outlined,
                  color: isDark
                      ? PmosColors.darkPrimaryAccent
                      : PmosColors.lightAccessibleButtonPink,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    result.virilizationMessage!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        PmosCard(
          softPink: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isDark
                      ? PmosColors.darkCardBackground
                      : PmosColors.lightCardBackground,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  result.pathway.label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: isDark
                            ? PmosColors.darkPrimaryAccent
                            : PmosColors.lightAccessibleButtonPink,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                result.outcome.label,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: isDark
                          ? PmosColors.darkPrimaryText
                          : PmosColors.lightPrimaryText,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                result.guidanceMessage,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        if (result.contributingPatterns.isNotEmpty) ...[
          const SizedBox(height: 14),
          _ResultBulletCard(
            title: 'Reported Patterns Considered',
            items: result.contributingPatterns,
          ),
        ],
        if (result.missingInformation.isNotEmpty) ...[
          const SizedBox(height: 14),
          _ResultBulletCard(
            title: 'Missing or Skipped Information',
            subtitle:
                'Skipped or unsure items are recorded as missing information—never assumed negative.',
            items: result.missingInformation,
          ),
        ],
        if (result.supportingContext.isNotEmpty) ...[
          const SizedBox(height: 14),
          _ResultBulletCard(
            title: 'Supporting Health Context (Non-Determining)',
            items: result.supportingContext,
          ),
        ],
        if (result.alternativeContextNotes.isNotEmpty) ...[
          const SizedBox(height: 14),
          _ResultBulletCard(
            title: 'Medical Context & Alternative Considerations',
            items: result.alternativeContextNotes,
          ),
        ],
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => context.push('/pmos/clinical-assessment'),
            icon: const Icon(Icons.biotech_outlined),
            label: const Text('Stage 2: Clinical Assessment'),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => context.push('/pmos/clinical'),
            child: const Text('My Clinical Information (Optional)'),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: () => setState(() => _viewMode = _PmosViewMode.hub),
            child: const Text('Back to PMOS Overview'),
          ),
        ),
      ],
    );
  }
}

class _TriStateQuestion extends StatelessWidget {
  const _TriStateQuestion({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final TriStateAnswer? value;
  final ValueChanged<TriStateAnswer?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: TriStateAnswer.values.map((ans) {
            final selected = value == ans;
            return ChoiceChip(
              label: Text(ans.label),
              selected: selected,
              onSelected: (_) => onChanged(selected ? null : ans),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _MultiStringChips extends StatelessWidget {
  const _MultiStringChips({
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final List<String> options;
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((opt) {
        final isSelected = selected.contains(opt);
        return FilterChip(
          label: Text(opt),
          selected: isSelected,
          onSelected: (_) {
            final next = List<String>.from(selected);
            if (isSelected) {
              next.remove(opt);
            } else {
              next.add(opt);
            }
            onChanged(next);
          },
        );
      }).toList(),
    );
  }
}

class _FamilyHistoryBlock extends StatelessWidget {
  const _FamilyHistoryBlock({
    required this.question,
    required this.answer,
    required this.selectedRelatives,
    required this.relativeOptions,
    required this.onAnswerChanged,
    required this.onRelativesChanged,
  });

  final String question;
  final TriStateAnswer? answer;
  final List<String> selectedRelatives;
  final List<String> relativeOptions;
  final ValueChanged<TriStateAnswer?> onAnswerChanged;
  final ValueChanged<List<String>> onRelativesChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TriStateQuestion(
          title: question,
          value: answer,
          onChanged: onAnswerChanged,
        ),
        if (answer == TriStateAnswer.yes) ...[
          const SizedBox(height: 8),
          Text(
            'Which relative(s)?',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 6),
          _MultiStringChips(
            options: relativeOptions,
            selected: selectedRelatives,
            onChanged: onRelativesChanged,
          ),
        ],
      ],
    );
  }
}

class _PmosStatusTag extends StatelessWidget {
  const _PmosStatusTag({
    required this.label,
    required this.active,
    this.highlightInformational = false,
  });

  final String label;
  final bool active;
  final bool highlightInformational;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = highlightInformational
        ? (isDark
            ? PmosColors.darkSoftPinkSurface
            : PmosColors.lightSoftPinkSurface)
        : active
            ? (isDark
                ? PmosColors.darkPrimaryAccent
                : PmosColors.lightAccessibleButtonPink)
            : (isDark
                ? PmosColors.darkUnselectedState
                : PmosColors.lightUnselectedState);
    final fg = highlightInformational
        ? (isDark ? PmosColors.darkPrimaryText : PmosColors.lightPrimaryText)
        : active
            ? (isDark ? PmosColors.darkBackground : Colors.white)
            : (isDark
                ? PmosColors.darkSecondaryText
                : PmosColors.lightSecondaryText);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
          Icon(
            highlightInformational
                ? Icons.info_outline_rounded
                : active
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
            size: 14,
            color: fg,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultBulletCard extends StatelessWidget {
  const _ResultBulletCard({
    required this.title,
    this.subtitle,
    required this.items,
  });

  final String title;
  final String? subtitle;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return PmosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
          ],
          const SizedBox(height: 8),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•  '),
                  Expanded(
                    child: Text(
                      item,
                      style: Theme.of(context).textTheme.bodyMedium,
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
