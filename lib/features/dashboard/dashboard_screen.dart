import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/flora_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../data/database/app_database.dart';
import '../../data/models/period_with_days.dart';
import '../../fertility/fertility_models.dart';
import '../../fertility/fertility_theme_config.dart';
import '../../insights/personalized_insights_engine.dart';
import '../../pmos/pmos_theme_config.dart';
import '../../prediction/prediction_engine.dart';
import '../../prediction/prediction_models.dart';
import '../../pregnancy/pregnancy_theme_config.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/flora_botanical_art.dart';
import '../../shared/widgets/flora_card.dart';
import '../../shared/widgets/flora_dialogs.dart';
import 'widgets/menstrual_cycle_dial.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  String _greetingForHour(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Widget _buildFertilityAndSymptomsOverview(
    BuildContext context, {
    required FertilityEstimate fertility,
    required List<DailySymptom> recentSymptoms,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasEstimate = !fertility.insufficientData &&
        fertility.estimatedOvulationDate != null &&
        fertility.fertileWindowStart != null &&
        fertility.fertileWindowEnd != null;

    return FloraCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Ovulation & Fertility Snapshot',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isDark
                      ? FertilityColors.darkHighlightBackground
                      : FertilityColors.lightHighlightBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  hasEstimate ? 'Estimated' : 'Insufficient data',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isDark
                            ? FertilityColors.darkActiveSelection
                            : FertilityColors.lightActiveSelection,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (hasEstimate) ...[
            Text(
              'Est. Ovulation: ${FloraDateUtils.formatMedium(fertility.estimatedOvulationDate!)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              'Est. Fertile Window: ${FloraDateUtils.formatRange(fertility.fertileWindowStart!, fertility.fertileWindowEnd)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ] else
            Text(
              'Log period history to estimate ovulation and fertile windows. Estimates are never confirmed biological events.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Recently Recorded Symptoms',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              Text(
                'Confirmed',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: isDark
                          ? FloraColors.lightLavender
                          : FloraColors.royalPurple,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (recentSymptoms.isEmpty)
            Text(
              'No symptoms recorded yet. Tap any calendar date to log in seconds.',
              style: Theme.of(context).textTheme.bodySmall,
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: recentSymptoms.map((s) {
                final type = SymptomType.fromKey(s.symptomType);
                final dt = FloraDateUtils.tryParseIsoDate(s.date);
                final dateLabel =
                    dt != null ? ' • ${FloraDateUtils.formatShort(dt)}' : '';
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: isDark
                        ? FloraColors.eveningSurface
                        : FloraColors.warmWhite,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark
                          ? FloraColors.eveningBorder
                          : FloraColors.lightLavender,
                    ),
                  ),
                  child: Text(
                    '${type.label}$dateLabel',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildYourCycleInsightsSection(
    BuildContext context, {
    required PersonalizedInsightsReport report,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Your Cycle Insights',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            TextButton(
              onPressed: () => context.go('/insights'),
              child: const Text('View all'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (!report.hasSufficientData)
          FloraCard(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Keep logging your periods, symptoms, and moods. Flora generates personalised patterns once enough recorded cycles or observations are available.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          )
        else
          ...report.insights.take(3).map(
                (insight) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FloraCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          insight.observation,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${insight.timeframe} • ${insight.pattern}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        if (insight.explanation != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            insight.explanation!,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
      ],
    );
  }

  Future<void> _showQuickNoteDialog(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => FloraDialog(
        title: 'Add Daily Note',
        content: TextField(
          controller: controller,
          maxLines: 4,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'How are you feeling today?',
          ),
        ),
        actions: [
          FloraDialogAction(
            label: 'Cancel',
            style: FloraDialogActionStyle.text,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          FloraDialogAction(
            label: 'Save Note',
            style: FloraDialogActionStyle.primary,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (saved == true && controller.text.trim().isNotEmpty) {
      await ref.read(trackingRepositoryProvider).saveNote(
            date: FloraDateUtils.today(),
            content: controller.text,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Daily note saved.')),
        );
      }
    }
    controller.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileStreamProvider).asData?.value;
    final periods =
        ref.watch(periodsWithDaysProvider).asData?.value ?? const <PeriodWithDays>[];
    final prediction = ref.watch(currentPredictionProvider);
    final fertility = ref.watch(currentFertilityEstimateProvider);
    final allSymptoms = ref.watch(allSymptomsProvider).asData?.value ?? const [];
    final insightsReport = ref.watch(personalizedInsightsProvider);

    final now = DateTime.now();
    final today = FloraDateUtils.today();
    final name = profile?.displayName?.trim();
    final greeting = name != null && name.isNotEmpty
        ? '${_greetingForHour(now.hour)}, $name'
        : _greetingForHour(now.hour);

    final latestPeriod = periods.isNotEmpty ? periods.first : null;
    final cycleState = PredictionEngine.estimateCurrentCycleState(
      today: today,
      lastConfirmedPeriodStart: latestPeriod?.startDate,
      lastConfirmedPeriodEnd: latestPeriod?.endDate,
      predictedCycleLength: prediction.predictedCycleLength,
      predictedBleedingDuration: prediction.predictedBleedingDuration,
      isCurrentlyOngoing: latestPeriod?.isOngoing ?? false,
    );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        greeting,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        FloraDateUtils.formatWeekdayHeader(today),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? FloraColors.eveningSecondaryText
                                  : FloraColors.darkText
                                      .withValues(alpha: 0.76),
                            ),
                      ),
                    ],
                  ),
                ),
                const FloraBotanicalLogo(size: 40, showBadge: true),
              ],
            ),
            const SizedBox(height: 20),
            _buildHeroPredictionCard(
              context,
              periods: periods,
              prediction: prediction,
              fertility: fertility,
              cycleDay: cycleState.cycleDay,
              phase: cycleState.phase,
              today: today,
            ),
            const SizedBox(height: 20),
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 560;
                final buttons = [
                  _QuickActionTile(
                    icon: Icons.water_drop_outlined,
                    label: 'Log Period',
                    color: FloraColors.deepViolet,
                    onTap: () => context.go('/log'),
                  ),
                  _QuickActionTile(
                    icon: Icons.spa_outlined,
                    label: 'Log Symptoms',
                    color: FloraColors.royalPurple,
                    onTap: () => context.go('/track'),
                  ),
                  _QuickActionTile(
                    icon: Icons.edit_note_rounded,
                    label: 'Add Note',
                    color: FloraColors.dustyRose,
                    onTap: () => _showQuickNoteDialog(context, ref),
                  ),
                ];

                if (isWide) {
                  return Row(
                    children: [
                      Expanded(child: buttons[0]),
                      const SizedBox(width: 12),
                      Expanded(child: buttons[1]),
                      const SizedBox(width: 12),
                      Expanded(child: buttons[2]),
                    ],
                  );
                }

                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: buttons[0]),
                        const SizedBox(width: 12),
                        Expanded(child: buttons[1]),
                      ],
                    ),
                    const SizedBox(height: 12),
                    buttons[2],
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            Text(
              'Reproductive Health',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            FloraCard(
              onTap: () => context.push('/fertility'),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor:
                        Theme.of(context).brightness == Brightness.dark
                            ? FertilityColors.darkHighlightBackground
                            : FertilityColors.lightHighlightBackground,
                    foregroundColor:
                        Theme.of(context).brightness == Brightness.dark
                            ? FertilityColors.darkActiveSelection
                            : FertilityColors.lightActiveSelection,
                    child: const Icon(Icons.thermostat_outlined, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ovulation & Fertility',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Estimated fertile window, BBT, cervical mucus & cycle phase insights',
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
            FloraCard(
              onTap: () => context.push('/pmos'),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor:
                        Theme.of(context).brightness == Brightness.dark
                            ? PmosColors.darkUnselectedState
                            : PmosColors.lightBorder,
                    foregroundColor:
                        Theme.of(context).brightness == Brightness.dark
                            ? PmosColors.darkPrimaryAccent
                            : PmosColors.lightAccessibleButtonPink,
                    child: const Icon(Icons.spa_outlined, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PMOS Assessment',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Optional symptom overview, clinical assessment & medical records',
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
            FloraCard(
              onTap: () => context.push('/pregnancy'),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor:
                        Theme.of(context).brightness == Brightness.dark
                            ? PregnancyColors.darkBorder
                            : PregnancyColors.lightBorder,
                    foregroundColor:
                        Theme.of(context).brightness == Brightness.dark
                            ? PregnancyColors.darkPrimaryAccent
                            : PregnancyColors.lightDarkAccent,
                    child: const Icon(
                      Icons.health_and_safety_outlined,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pregnancy Assessment',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Private exposure review, contraception logs & hCG test timing guidance',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildFertilityAndSymptomsOverview(
              context,
              fertility: fertility,
              recentSymptoms: allSymptoms.take(4).toList(),
            ),
            const SizedBox(height: 20),
            _buildYourCycleInsightsSection(
              context,
              report: insightsReport,
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Cycle History Summary',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                TextButton(
                  onPressed: () => context.go('/insights'),
                  child: const Text('See Insights'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (periods.isEmpty)
              FloraCard(
                child: Text(
                  'No cycle history recorded yet. Entries added by Individual Days or Date Range will appear here.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              )
            else
              ...periods.take(4).map((p) {
                final duration = p.completedBleedingDurationDays;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FloraCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    onTap: () => context.go('/calendar'),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: FloraColors.deepViolet.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.local_florist_outlined,
                            color: FloraColors.deepViolet,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                FloraDateUtils.formatRange(
                                  p.startDate,
                                  p.endDate,
                                ),
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                duration != null
                                    ? '$duration days of bleeding • ${p.entryMethod.label}'
                                    : 'Ongoing period • ${p.entryMethod.label}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroPredictionCard(
    BuildContext context, {
    required List<PeriodWithDays> periods,
    required PredictionResult prediction,
    required FertilityEstimate fertility,
    required int? cycleDay,
    required CyclePhase? phase,
    required DateTime today,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Empty state: never fabricate a prediction.
    if (periods.isEmpty) {
      return FloraCard(
        gradient: isDark ? null : FloraColors.heroGradient,
        child: Stack(
          children: [
            const Positioned(
              right: -12,
              bottom: -18,
              child: FloraFloralWatermark(opacity: 0.18, size: 130),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Let's start tracking your cycle.",
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: isDark
                            ? FloraColors.eveningText
                            : FloraColors.deepViolet,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Flora builds personalized predictions solely from your confirmed period history—never from assumptions.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => context.go('/log'),
                  icon: const Icon(Icons.water_drop_outlined),
                  label: const Text('Log your first period'),
                ),
              ],
            ),
          ],
        ),
      );
    }

    // Has 1 period, 0 intervals yet.
    if (prediction.insufficientData ||
        prediction.predictedNextPeriodDate == null) {
      return FloraCard(
        gradient: isDark ? null : FloraColors.heroGradient,
        child: Stack(
          children: [
            const Positioned(
              right: -12,
              bottom: -18,
              child: FloraFloralWatermark(opacity: 0.16, size: 130),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (cycleDay != null)
                  _CycleDayHighlight(
                    cycleDay: cycleDay,
                    subtitle: phase?.title,
                  )
                else
                  Text(
                    'Cycle day unavailable — log a current period to track daily cycle progress.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                const SizedBox(height: 10),
                Text(
                  'Gathering your rhythm',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: isDark
                            ? FloraColors.eveningText
                            : FloraColors.deepViolet,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'One period does not determine cycle length on its own. Log your next period (or import past periods) to unlock predictions.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () => context.go('/log'),
                  icon: const Icon(Icons.date_range_outlined),
                  label: const Text('Add Historical Period'),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final nextDate = prediction.predictedNextPeriodDate!;
    final daysRemaining = FloraDateUtils.daysBetween(today, nextDate);
    final countdownText = switch (daysRemaining) {
      0 => 'Expected around today',
      1 => 'In 1 day',
      > 1 => 'In $daysRemaining days',
      -1 => '1 day past estimate',
      _ => '${daysRemaining.abs()} days past estimate',
    };

    final dialData = CycleDialCalculator.build(
      periods: periods,
      prediction: prediction,
      fertility: fertility,
      cycleDay: cycleDay,
      phase: phase,
    );

    return FloraCard(
      gradient: isDark ? null : FloraColors.heroGradient,
      borderColor: isDark
          ? FloraColors.eveningBorder
          : FloraColors.lavender.withValues(alpha: 0.7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      countdownText,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: isDark
                                ? FloraColors.eveningText
                                : FloraColors.deepViolet,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Next period: ${FloraDateUtils.formatLong(nextDate)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? FloraColors.eveningSurface
                        : FloraColors.warmWhite.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isDark
                          ? FloraColors.eveningBorder
                          : FloraColors.lightLavender,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome_outlined,
                        color: isDark
                            ? FloraColors.lightLavender
                            : FloraColors.royalPurple,
                        size: 13,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        prediction.isPreliminary
                            ? 'Early Estimate (${prediction.confidenceLevel.label})'
                            : '${prediction.confidenceLevel.label} Confidence',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (dialData != null)
            MenstrualCycleDial(data: dialData)
          else
            Text(
              'Cycle dial unavailable — log a current period to view daily cycle progress.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          if (prediction.earliestEstimatedDate != null &&
              prediction.latestEstimatedDate != null) ...[
            const SizedBox(height: 12),
            Center(
              child: Text(
                'Estimated window: ${FloraDateUtils.formatShort(prediction.earliestEstimatedDate!)} – ${FloraDateUtils.formatShort(prediction.latestEstimatedDate!)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isDark
                          ? FloraColors.eveningSecondaryText
                          : FloraColors.secondaryText,
                    ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CycleDayHighlight extends StatelessWidget {
  const _CycleDayHighlight({
    required this.cycleDay,
    this.subtitle,
  });

  final int cycleDay;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: FloraColors.deepViolet,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: FloraColors.lightLavender.withValues(alpha: 0.55),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: FloraColors.deepViolet.withValues(alpha: 0.28),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.local_florist_rounded,
            color: FloraColors.softPink,
            size: 18,
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Cycle Day $cycleDay',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  height: 1.15,
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(
                  subtitle!,
                  style: const TextStyle(
                    color: FloraColors.paleLilac,
                    fontWeight: FontWeight.w600,
                    fontSize: 11.5,
                    height: 1.2,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FloraCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      onTap: onTap,
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.14),
            foregroundColor: color,
            child: Icon(icon),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}
