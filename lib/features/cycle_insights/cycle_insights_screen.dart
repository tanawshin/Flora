import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/flora_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/cycle_summary.dart';
import '../../data/models/period_with_days.dart';
import '../../prediction/cycle_calculator.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/flora_card.dart';

class CycleInsightsScreen extends ConsumerWidget {
  const CycleInsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final periods =
        ref.watch(periodsWithDaysProvider).asData?.value ?? const <PeriodWithDays>[];
    final prediction = ref.watch(currentPredictionProvider);
    final history =
        ref.watch(predictionHistoryProvider).asData?.value ?? const [];

    final processed = CycleCalculator.processHistory(
      periods.map((p) => p.toPredictionInput()).toList(),
    );

    // Match historical prediction snapshots against subsequent actual period starts.
    final comparisons = <PredictionComparison>[];
    final confirmedAsc = processed.confirmedPeriods;
    for (final snap in history) {
      if (snap.predictedNextPeriodDate == null) continue;
      final predDate = FloraDateUtils.parseIsoDate(snap.predictedNextPeriodDate!);
      for (final actual in confirmedAsc) {
        final diff = FloraDateUtils.daysBetween(predDate, actual.startDate);
        if (diff.abs() <= 14 &&
            actual.startDate.isAfter(
              FloraDateUtils.dateOnly(snap.generatedAt.toLocal()),
            )) {
          comparisons.add(
            PredictionComparison(
              predictedDate: predDate,
              actualStartDate: actual.startDate,
              differenceDays: diff,
              confidenceLevel: snap.confidenceLevel,
            ),
          );
          break;
        }
      }
    }

    final stats = prediction.stats;
    final avgCycle = stats.arithmeticMean != null
        ? '${stats.arithmeticMean!.toStringAsFixed(1)} days'
        : '—';
    final avgBleed = prediction.predictedBleedingDuration != null
        ? '${prediction.predictedBleedingDuration} days'
        : '—';
    final shortest = stats.minCycleLength != null
        ? '${stats.minCycleLength} days'
        : '—';
    final longest = stats.maxCycleLength != null
        ? '${stats.maxCycleLength} days'
        : '—';

    return Scaffold(
      appBar: AppBar(title: const Text('Cycle Insights')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          if (processed.warnings.isNotEmpty) ...[
            FloraCard(
              backgroundColor: FloraColors.blush,
              borderColor: FloraColors.softPink,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: FloraColors.deepViolet,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Data Notes',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ...processed.warnings.map(
                    (w) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text('• $w',
                          style: Theme.of(context).textTheme.bodySmall),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Summary metrics grid
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _MetricCard(
                label: 'Average Cycle',
                value: avgCycle,
                icon: Icons.loop_rounded,
              ),
              _MetricCard(
                label: 'Average Bleeding',
                value: avgBleed,
                icon: Icons.water_drop_outlined,
              ),
              _MetricCard(
                label: 'Shortest Cycle',
                value: shortest,
                icon: Icons.arrow_downward_rounded,
              ),
              _MetricCard(
                label: 'Longest Cycle',
                value: longest,
                icon: Icons.arrow_upward_rounded,
              ),
            ],
          ),
          const SizedBox(height: 16),

          FloraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cycle Variability',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  prediction.cycleVariability.description,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: FloraColors.deepViolet,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                if (stats.sampleStandardDeviation != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Sample SD: ${stats.sampleStandardDeviation!.toStringAsFixed(2)} days • Median: ${stats.median?.toStringAsFixed(1)} days',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  'Descriptive tracking statistics only—not a medical diagnosis.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Cycle History Chart
          FloraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cycle Length History',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                if (processed.validIntervals.isEmpty)
                  Text(
                    'Log at least two confirmed periods to view cycle length trends.',
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                else
                  SizedBox(
                    height: 200,
                    child: LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: true),
                        titlesData: FlTitlesData(
                          rightTitles: const AxisTitles(),
                          topTitles: const AxisTitles(),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              interval: 1,
                              getTitlesWidget: (value, meta) {
                                final idx = value.toInt();
                                if (idx < 0 ||
                                    idx >= processed.validIntervals.length) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    FloraDateUtils.formatShort(
                                      processed.validIntervals[idx].currentStart,
                                    ),
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            isCurved: true,
                            color: FloraColors.deepViolet,
                            barWidth: 3,
                            dotData: const FlDotData(show: true),
                            belowBarData: BarAreaData(
                              show: true,
                              color:
                                  FloraColors.lavender.withValues(alpha: 0.25),
                            ),
                            spots: processed.validIntervals
                                .asMap()
                                .entries
                                .map(
                                  (e) => FlSpot(
                                    e.key.toDouble(),
                                    e.value.lengthDays.toDouble(),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Bleeding Duration Chart
          FloraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bleeding Duration History',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                if (processed.completedDurations.isEmpty)
                  Text(
                    'Completed period bleeding durations will appear here.',
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                else
                  SizedBox(
                    height: 180,
                    child: BarChart(
                      BarChartData(
                        borderData: FlBorderData(show: false),
                        gridData: const FlGridData(show: true),
                        titlesData: const FlTitlesData(
                          rightTitles: AxisTitles(),
                          topTitles: AxisTitles(),
                        ),
                        barGroups: processed.completedDurations
                            .asMap()
                            .entries
                            .map(
                              (e) => BarChartGroupData(
                                x: e.key,
                                barRods: [
                                  BarChartRodData(
                                    toY: e.value.toDouble(),
                                    color: FloraColors.orchidPurple,
                                    width: 18,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ],
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Prediction vs Actual Comparison
          FloraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Prediction vs Actual Comparison',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (comparisons.isEmpty)
                  Text(
                    'As new periods arrive after Flora generates predictions, accuracy comparisons will appear here.',
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                else
                  ...comparisons.map(
                    (c) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Predicted ${FloraDateUtils.formatMedium(c.predictedDate)} → Actual ${FloraDateUtils.formatMedium(c.actualStartDate)}',
                      ),
                      subtitle: Text(
                        c.differenceDays == 0
                            ? 'Exact match (${c.confidenceLevel} confidence)'
                            : 'Offset: ${c.differenceDays > 0 ? '+' : ''}${c.differenceDays} day(s) (${c.confidenceLevel} confidence)',
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Unified Period History (Method A & Method B)
          FloraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'All Historical Period Entries (${periods.length})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (periods.isEmpty)
                  Text(
                    'No periods recorded yet.',
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                else
                  ...periods.map((p) {
                    final dur = p.completedBleedingDurationDays;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.local_florist_outlined,
                        color: FloraColors.deepViolet,
                      ),
                      title: Text(
                        FloraDateUtils.formatRange(p.startDate, p.endDate),
                      ),
                      subtitle: Text(
                        '${dur != null ? '$dur days' : 'Ongoing'} • Entered via ${p.entryMethod.label}',
                      ),
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 175,
      child: FloraCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: FloraColors.deepViolet, size: 22),
            const SizedBox(height: 10),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: FloraColors.deepViolet,
                  ),
            ),
            const SizedBox(height: 2),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
