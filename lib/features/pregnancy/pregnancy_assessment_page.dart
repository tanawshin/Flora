import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_utils.dart';
import '../../pregnancy/pregnancy_theme_config.dart';
import '../../shared/providers/app_providers.dart';
import 'intercourse_entry_page.dart';
import 'widgets/pregnancy_widgets.dart';

class PregnancyAssessmentPage extends ConsumerWidget {
  const PregnancyAssessmentPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(currentPregnancyAssessmentProvider);
    final events =
        ref.watch(intercourseEventsStreamProvider).asData?.value ?? const [];
    final ecRecords =
        ref.watch(emergencyContraceptionStreamProvider).asData?.value ??
            const [];
    final tests =
        ref.watch(pregnancyTestsStreamProvider).asData?.value ?? const [];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PregnancyModuleScaffold(
      title: 'Pregnancy Assessment',
      currentTabIndex: 0,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          SageCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const SageBotanicalIllustration(size: 58),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Virtual Pregnancy Assessment',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Evidence-based exposure assessment and hCG testing timeline guidance.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Log intercourse events, contraception usage or failures, emergency contraception, and pregnancy tests alongside your Flora cycle history to see recommended testing dates.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      if (events.isEmpty) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const IntercourseEntryPage(),
                          ),
                        );
                      } else {
                        context.go('/pregnancy/results');
                      }
                    },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(
                      events.isEmpty
                          ? 'Start Pregnancy Assessment'
                          : 'View Current Assessment Results',
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const IntercourseEntryPage(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Log Intercourse'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/pregnancy/tests'),
                      icon: const Icon(Icons.science_outlined),
                      label: Text('Testing History (${tests.length})'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (report.ecTimeSensitive && report.ecBannerText != null) ...[
            const SizedBox(height: 14),
            SageCard(
              backgroundColor: isDark
                  ? PregnancyColors.darkAlertBg
                  : PregnancyColors.lightAlertBg,
              borderColor: isDark
                  ? PregnancyColors.darkAlertBorder
                  : PregnancyColors.lightAlertBorder,
              onTap: () => context.go('/pregnancy/results'),
              child: Text(
                report.ecBannerText!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isDark
                          ? PregnancyColors.darkAlertText
                          : PregnancyColors.lightAlertText,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          SageCard(
            onTap: () => context.go('/pregnancy/results'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current Assessment Summary',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  report.overallExposure.label,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  report.finalRecommendedTestingDate != null
                      ? 'Next recommended testing date (21-day rule): ${FloraDateUtils.formatLong(report.finalRecommendedTestingDate!)}'
                      : (report.earliestRecommendedTestingDate != null
                          ? 'Next recommended testing date: ${FloraDateUtils.formatLong(report.earliestRecommendedTestingDate!)}'
                          : 'Testing schedule: ${report.testingStatus.label}'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  report.testingGuidance,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SageCard(
            onTap: () => context.go('/pregnancy/intercourse'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Recent Intercourse & Contraception',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
                const SizedBox(height: 6),
                if (events.isEmpty && ecRecords.isEmpty)
                  Text(
                    'No recent events recorded.',
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                else ...[
                  ...events.take(3).map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            '${FloraDateUtils.formatMedium(e.occurredDate)} • ${e.activityType.label} • ${e.contraceptionUsed ? e.contraceptiveMethod.label : "No contraception"}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ),
                  if (ecRecords.isNotEmpty)
                    Text(
                      'Latest Emergency Contraception: ${ecRecords.first.method.label} (${FloraDateUtils.formatMedium(ecRecords.first.takenDate)})',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          const SageSafetyNoticeBanner(),
          const SizedBox(height: 12),
          const SageDisclaimerBanner(),
        ],
      ),
    );
  }
}
