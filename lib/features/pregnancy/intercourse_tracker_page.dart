import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_utils.dart';
import '../../pregnancy/pregnancy_models.dart';
import '../../pregnancy/pregnancy_theme_config.dart';
import '../../shared/providers/app_providers.dart';
import 'contraception_entry_page.dart';
import 'intercourse_entry_page.dart';
import 'widgets/pregnancy_widgets.dart';

class IntercourseTrackerPage extends ConsumerWidget {
  const IntercourseTrackerPage({super.key});

  Future<void> _deleteIntercourse(
    BuildContext context,
    WidgetRef ref,
    IntercourseEventModel event,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => PregnancyDialog(
        title: 'Delete Intercourse Record?',
        content: Text(
          'Remove the entry on ${FloraDateUtils.formatMedium(event.occurredDate)}? The testing schedule and assessment will update automatically.',
        ),
        actions: [
          PregnancyDialogAction(
            label: 'Cancel',
            style: PregnancyDialogActionStyle.text,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          PregnancyDialogAction(
            label: 'Delete Record',
            style: PregnancyDialogActionStyle.destructive,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(pregnancyRepositoryProvider)
          .softDeleteIntercourseEvent(event.id);
    }
  }

  Future<void> _deleteEc(
    BuildContext context,
    WidgetRef ref,
    EmergencyContraceptionModel ec,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => PregnancyDialog(
        title: 'Delete Emergency Contraception Record?',
        content: Text(
          'Remove the ${ec.method.label} entry on ${FloraDateUtils.formatMedium(ec.takenDate)}?',
        ),
        actions: [
          PregnancyDialogAction(
            label: 'Cancel',
            style: PregnancyDialogActionStyle.text,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          PregnancyDialogAction(
            label: 'Delete',
            style: PregnancyDialogActionStyle.destructive,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(pregnancyRepositoryProvider)
          .softDeleteEmergencyContraception(ec.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events =
        ref.watch(intercourseEventsStreamProvider).asData?.value ?? const [];
    final ecRecords =
        ref.watch(emergencyContraceptionStreamProvider).asData?.value ??
            const [];

    return PregnancyModuleScaffold(
      title: 'Intercourse & Contraception',
      currentTabIndex: 1,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          const SageDisclaimerBanner(),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const IntercourseEntryPage(),
                    ),
                  );
                },
                icon: const Icon(Icons.add_rounded),
                label: const Text('Log Intercourse Event'),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ContraceptionEntryPage(
                        initialEmergencyMode: true,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.medication_outlined),
                label: const Text('Log Emergency Contraception'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Intercourse Records (${events.length})',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          if (events.isEmpty)
            SageCard(
              child: Text(
                'No intercourse events logged yet. Each event can store date, sexual activity type, ejaculation details, contraception method, and any failures.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          else
            ...events.map((ev) {
              final isDark = Theme.of(context).brightness == Brightness.dark;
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
                              [
                                FloraDateUtils.formatMedium(ev.occurredDate),
                                if (ev.approximateTime != null)
                                  ev.approximateTime!,
                              ].join(' • '),
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                          if (ev.contraceptiveFailureReported)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? PregnancyColors.darkAlertBg
                                    : PregnancyColors.lightAlertBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isDark
                                      ? PregnancyColors.darkAlertBorder
                                      : PregnancyColors.lightAlertBorder,
                                ),
                              ),
                              child: Text(
                                'Failure reported',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? PregnancyColors.darkAlertText
                                      : PregnancyColors.lightAlertText,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${ev.activityType.label} • ${ev.ejaculationStatus.label}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        ev.contraceptionUsed
                            ? 'Contraception: ${ev.contraceptiveMethod.label}'
                            : 'Contraception: None used',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (ev.notes != null) ...[
                        const SizedBox(height: 4),
                        Text(ev.notes!,
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      IntercourseEntryPage(existingEvent: ev),
                                ),
                              );
                            },
                            icon: const Icon(Icons.edit_outlined, size: 17),
                            label: const Text('Edit'),
                          ),
                          TextButton.icon(
                            onPressed: () =>
                                _deleteIntercourse(context, ref, ev),
                            icon: const Icon(Icons.delete_outline, size: 17),
                            label: const Text('Delete'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 20),
          Text(
            'Emergency Contraception Records (${ecRecords.length})',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          if (ecRecords.isEmpty)
            SageCard(
              child: Text(
                'No emergency contraception records logged. Use "Log Emergency Contraception" if you took Levonorgestrel, Ulipristal acetate, or had a Copper IUD placed.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          else
            ...ecRecords.map((ec) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SageCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${ec.method.label} • ${FloraDateUtils.formatMedium(ec.takenDate)}',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        [
                          if (ec.hoursElapsedSinceIntercourse != null)
                            '${ec.hoursElapsedSinceIntercourse}h after intercourse',
                          if (ec.vomitedAfterTaking == true)
                            'Vomiting reported after pill',
                          if (ec.additionalUnprotectedIntercourseAfter)
                            'Additional unprotected intercourse afterward',
                        ].join(' • '),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (ec.notes != null) ...[
                        const SizedBox(height: 4),
                        Text(ec.notes!,
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ContraceptionEntryPage(
                                    initialEmergencyMode: true,
                                    existingEcRecord: ec,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.edit_outlined, size: 17),
                            label: const Text('Edit'),
                          ),
                          TextButton.icon(
                            onPressed: () => _deleteEc(context, ref, ec),
                            icon: const Icon(Icons.delete_outline, size: 17),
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
  }
}
