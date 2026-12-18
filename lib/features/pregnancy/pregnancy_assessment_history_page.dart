import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_utils.dart';
import '../../pregnancy/pregnancy_models.dart';
import '../../shared/providers/app_providers.dart';
import 'widgets/pregnancy_widgets.dart';

class PregnancyAssessmentHistoryPage extends ConsumerWidget {
  const PregnancyAssessmentHistoryPage({super.key});

  Future<void> _confirmClearAll(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => PregnancyDialog(
        title: 'Clear All Pregnancy Assessment History?',
        content: const Text(
          'This removes all locally stored intercourse records, emergency contraception records, pregnancy tests, and saved assessment snapshots. Your Flora menstrual cycles and PMOS records will remain untouched.',
        ),
        actions: [
          PregnancyDialogAction(
            label: 'Cancel',
            style: PregnancyDialogActionStyle.text,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          PregnancyDialogAction(
            label: 'Clear Pregnancy History',
            style: PregnancyDialogActionStyle.destructive,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(pregnancyRepositoryProvider).deleteAllPregnancyHistory();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pregnancy assessment history cleared.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshots =
        ref.watch(pregnancySnapshotsStreamProvider).asData?.value ?? const [];
    final events =
        ref.watch(intercourseEventsStreamProvider).asData?.value ?? const [];
    final ecRecords =
        ref.watch(emergencyContraceptionStreamProvider).asData?.value ??
            const [];
    final tests =
        ref.watch(pregnancyTestsStreamProvider).asData?.value ?? const [];
    final pregnancyConsent =
        ref.watch(pregnancyConsentStreamProvider).asData?.value;

    return PregnancyModuleScaffold(
      title: 'Assessment History & Privacy',
      currentTabIndex: 4,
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
                  'Private Pregnancy History Summary',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  '${events.length} intercourse event(s) • ${ecRecords.length} emergency contraception record(s) • ${tests.length} pregnancy test(s) • ${snapshots.length} saved assessment(s)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                Text(
                  'Research Data Separation: ${pregnancyConsent?.isConsented == true ? "Pregnancy research consent is Active (${pregnancyConsent!.consentVersion})" : "OFF — Pregnancy & intercourse data is excluded from all research use (PMOS consent never authorizes this data)."}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => context.go('/settings'),
                      icon: const Icon(Icons.privacy_tip_outlined),
                      label: const Text('Manage Consent in Settings'),
                    ),
                    if (events.isNotEmpty ||
                        ecRecords.isNotEmpty ||
                        tests.isNotEmpty ||
                        snapshots.isNotEmpty)
                      TextButton.icon(
                        onPressed: () => _confirmClearAll(context, ref),
                        icon: const Icon(Icons.delete_sweep_outlined),
                        label: const Text('Delete All Pregnancy History'),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Saved Assessment Snapshots (${snapshots.length})',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          if (snapshots.isEmpty)
            SageCard(
              child: Text(
                'No saved assessment snapshots yet. Open the Results tab and tap "Save Snapshot" to store an assessment milestone here.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          else
            ...snapshots.map((snap) {
              final exposure =
                  ExposureClassification.fromKey(snap.exposureClassification);
              final status =
                  PregnancyTestingStatus.fromKey(snap.testingStatus);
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
                              FloraDateUtils.formatMedium(
                                snap.assessedAt.toLocal(),
                              ),
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Delete snapshot',
                            icon: const Icon(Icons.delete_outline, size: 19),
                            onPressed: () => ref
                                .read(pregnancyRepositoryProvider)
                                .softDeleteSnapshot(snap.id),
                          ),
                        ],
                      ),
                      Text(
                        exposure.label,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          status.label,
                          if (snap.recommendedTestingDate != null)
                            'Recommended test date: ${snap.recommendedTestingDate}',
                        ].join(' • '),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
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
