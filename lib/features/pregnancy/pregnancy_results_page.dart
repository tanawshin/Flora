import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_utils.dart';
import '../../pregnancy/pregnancy_models.dart';
import '../../pregnancy/pregnancy_theme_config.dart';
import '../../shared/providers/app_providers.dart';
import 'widgets/pregnancy_widgets.dart';

class PregnancyResultsPage extends ConsumerWidget {
  const PregnancyResultsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(currentPregnancyAssessmentProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PregnancyModuleScaffold(
      title: 'Pregnancy Results',
      currentTabIndex: 2,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          if (report.ecTimeSensitive && report.ecBannerText != null) ...[
            SageCard(
              backgroundColor: isDark
                  ? PregnancyColors.darkAlertBg
                  : PregnancyColors.lightAlertBg,
              borderColor: isDark
                  ? PregnancyColors.darkAlertBorder
                  : PregnancyColors.lightAlertBorder,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        color: isDark
                            ? PregnancyColors.darkAlertText
                            : PregnancyColors.lightAlertText,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Emergency Contraception Time-Sensitive Guidance',
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    color: isDark
                                        ? PregnancyColors.darkAlertText
                                        : PregnancyColors.lightAlertText,
                                  ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    report.ecBannerText!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  if (report.ecGuidanceNotes.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    ...report.ecGuidanceNotes.map(
                      (n) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('• $n',
                            style: Theme.of(context).textTheme.bodySmall),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // A. Exposure Assessment
          SageCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'A. Exposure Assessment',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                _SummaryRow(
                  label: 'Overall Exposure Assessment',
                  value: report.overallExposure.label,
                ),
                _SummaryRow(
                  label: 'Relevant Intercourse Events',
                  value: '${report.relevantExposureCount}',
                ),
                _SummaryRow(
                  label: 'Recorded Contraceptive Methods',
                  value: report.recordedMethods.isEmpty
                      ? 'None recorded'
                      : report.recordedMethods.map((m) => m.label).join(', '),
                ),
                _SummaryRow(
                  label: 'Reported Contraceptive Failures',
                  value: '${report.contraceptiveFailureCount}',
                ),
                _SummaryRow(
                  label: 'Cycle-Based Timing Confidence',
                  value: report.cycleSummary.timingConfidence.label,
                ),
                _SummaryRow(
                  label: 'Emergency Contraception Time Sensitivity',
                  value: report.ecTimeSensitive
                      ? 'Time-sensitive (recent exposure within 120 hours)'
                      : 'Not within 120-hour EC window',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // B. Recommended Next Steps
          SageCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'B. Recommended Next Steps',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: report.recommendedNextStepLabels.map((label) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? PregnancyColors.darkSecondaryBackground
                            : PregnancyColors.lightSecondaryBackground,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark
                              ? PregnancyColors.darkBorder
                              : PregnancyColors.lightBorder,
                        ),
                      ),
                      child: Text(
                        label,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? PregnancyColors.darkPrimaryText
                                  : PregnancyColors.lightPrimaryText,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Text(
                  report.testingGuidance,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => context.go('/pregnancy/tests'),
                      icon: const Icon(Icons.science_outlined),
                      label: const Text('Log Pregnancy Test'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await ref
                            .read(pregnancyRepositoryProvider)
                            .saveAssessmentSnapshot(report);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Assessment saved to history.'),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.bookmark_add_outlined),
                      label: const Text('Save Snapshot'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // C. Testing Timeline
          SageCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'C. Testing Timeline',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'Updates automatically whenever intercourse records, contraception details, tests, or cycles change.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                if (report.timeline.isEmpty)
                  Text(
                    'Log intercourse events or cycle history to generate your personalized testing timeline.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  )
                else
                  ...report.timeline.asMap().entries.map((entry) {
                    final item = entry.value;
                    final isLast = entry.key == report.timeline.length - 1;
                    return _TimelineRow(item: item, isLast: isLast);
                  }),
              ],
            ),
          ),
          if (report.explanations.isNotEmpty) ...[
            const SizedBox(height: 14),
            SageCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Clinical Reasoning & Cycle Context',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  ...report.explanations.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('•  '),
                          Expanded(
                            child: Text(
                              e,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          const SageSafetyNoticeBanner(),
          const SizedBox(height: 12),
          const SageDisclaimerBanner(),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});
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
          const SizedBox(height: 1),
          Text(
            value,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.item, required this.isLast});
  final TimelineEventItem item;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color dotColor = switch (item.kind) {
      TimelineEventKind.contraceptiveFailure => isDark
          ? PregnancyColors.darkAlertBorder
          : PregnancyColors.lightAlertBorder,
      TimelineEventKind.finalRecommendedTest => isDark
          ? PregnancyColors.darkPrimaryAccent
          : PregnancyColors.lightDarkAccent,
      TimelineEventKind.emergencyContraception => isDark
          ? PregnancyColors.darkSecondaryAccent
          : PregnancyColors.lightSecondaryAccent,
      _ => isDark
          ? PregnancyColors.darkPrimaryAccent.withValues(alpha: 0.75)
          : PregnancyColors.lightPrimaryAccent,
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 44,
                color: isDark
                    ? PregnancyColors.darkBorder
                    : PregnancyColors.lightBorder,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  FloraDateUtils.formatMedium(item.date),
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  item.title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  item.subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
