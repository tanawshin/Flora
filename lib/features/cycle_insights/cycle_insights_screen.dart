import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/flora_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/cycle_summary.dart';
import '../../data/models/period_with_days.dart';
import '../../prediction/cycle_calculator.dart';
import '../../prediction/prediction_models.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/blood_color_picker.dart';
import '../../shared/widgets/flora_card.dart';

class CycleInsightsScreen extends ConsumerStatefulWidget {
  const CycleInsightsScreen({super.key});

  @override
  ConsumerState<CycleInsightsScreen> createState() => _CycleInsightsScreenState();
}

class _CycleInsightsScreenState extends ConsumerState<CycleInsightsScreen> {
  static const int _initialVisibleCycles = 5;
  static const int _initialVisiblePeriods = 5;

  bool _cycleHistoryExpanded = false;
  bool _periodEntriesExpanded = false;
  String? _selectedColorPeriodId;
  final ScrollController _cycleChartScrollController = ScrollController();

  @override
  void dispose() {
    _cycleChartScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
            Builder(
              builder: (ctx) {
                final isDark = Theme.of(ctx).brightness == Brightness.dark;
                return FloraCard(
                  backgroundColor:
                      isDark ? const Color(0xFF4B2B44) : FloraColors.blush,
                  borderColor:
                      isDark ? const Color(0xFFF08AA4) : FloraColors.softPink,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: isDark
                                ? FloraColors.blush
                                : FloraColors.deepViolet,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Data Notes',
                            style: Theme.of(ctx).textTheme.titleSmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ...processed.warnings.map(
                        (w) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            '• $w',
                            style: Theme.of(ctx).textTheme.bodySmall,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
          ],

          // Summary metrics grid
          LayoutBuilder(
            builder: (context, constraints) {
              final metrics = [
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
              ];

              if (constraints.maxWidth >= 680) {
                return Row(
                  children: [
                    for (var i = 0; i < metrics.length; i++) ...[
                      if (i > 0) const SizedBox(width: 12),
                      Expanded(child: metrics[i]),
                    ],
                  ],
                );
              }

              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: metrics[0]),
                      const SizedBox(width: 10),
                      Expanded(child: metrics[1]),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: metrics[2]),
                      const SizedBox(width: 10),
                      Expanded(child: metrics[3]),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 14),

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
          _buildCycleHistoryCard(context, processed.validIntervals),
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

          // Blood Colour History
          _buildBloodColorHistoryCard(context, periods),
          const SizedBox(height: 16),

          // Unified Period History (Method A & Method B)
          FloraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'All Historical Period Entries (${periods.length})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (periods.length > _initialVisiblePeriods)
                      TextButton(
                        onPressed: () => setState(
                          () => _periodEntriesExpanded = !_periodEntriesExpanded,
                        ),
                        child: Text(
                          _periodEntriesExpanded
                              ? 'Show less'
                              : 'Show all (${periods.length})',
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (periods.isEmpty)
                  Text(
                    'No periods recorded yet.',
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                else
                  ...(_periodEntriesExpanded
                          ? periods
                          : periods.take(_initialVisiblePeriods))
                      .map((p) {
                    final dur = p.completedBleedingDurationDays;
                    final recordedColors = p.distinctBloodColors.toList();
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      onTap: () =>
                          setState(() => _selectedColorPeriodId = p.period.id),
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
                      trailing: recordedColors.isEmpty
                          ? null
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: recordedColors
                                  .take(4)
                                  .map(
                                    (c) => Padding(
                                      padding: const EdgeInsets.only(left: 4),
                                      child: BloodColorSwatch(
                                        bloodColor: c,
                                        size: 12,
                                      ),
                                    ),
                                  )
                                  .toList(),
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

  Widget _buildBloodColorHistoryCard(
    BuildContext context,
    List<PeriodWithDays> periods,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    PeriodWithDays? selected;
    if (periods.isNotEmpty) {
      selected = periods
              .where((p) => p.period.id == _selectedColorPeriodId)
              .firstOrNull ??
          periods
              .where((p) => p.distinctBloodColors.isNotEmpty)
              .firstOrNull ??
          periods.first;
    }

    final days = selected?.activeDaysSorted ?? const [];
    final colorCounts = <BloodColor, int>{};
    for (final day in days) {
      final c = BloodColor.fromKey(day.bloodColor);
      if (c != null) {
        colorCounts[c] = (colorCounts[c] ?? 0) + 1;
      }
    }
    final recordedDayTotal = colorCounts.values.fold<int>(0, (a, b) => a + b);

    return FloraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Blood Colour History',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Blood colour information',
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.info_outline_rounded,
                  size: 20,
                  color: isDark ? FloraColors.lavender : FloraColors.royalPurple,
                ),
                onPressed: () => showBloodColorInfoDialog(context),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Observations across logged bleeding days (does not diagnose conditions or alter predictions).',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          if (selected == null)
            Text(
              'Log a period to review recorded blood colours across your cycle days.',
              style: Theme.of(context).textTheme.bodySmall,
            )
          else ...[
            if (periods.length > 1) ...[
              DropdownButtonFormField<String>(
                initialValue: selected.period.id,
                isExpanded: true,
                dropdownColor:
                    isDark ? FloraColors.eveningCard : FloraColors.warmWhite,
                decoration: const InputDecoration(
                  labelText: 'Select Period',
                ),
                items: periods
                    .map(
                      (p) => DropdownMenuItem<String>(
                        value: p.period.id,
                        child: Text(
                          FloraDateUtils.formatRange(p.startDate, p.endDate),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedColorPeriodId = value);
                  }
                },
              ),
              const SizedBox(height: 12),
            ],
            if (recordedDayTotal == 0)
              Text(
                'No blood colours recorded for this period yet.',
                style: Theme.of(context).textTheme.bodySmall,
              )
            else ...[
              Text(
                '$recordedDayTotal recorded ${recordedDayTotal == 1 ? 'day' : 'days'} in ${FloraDateUtils.formatRange(selected.startDate, selected.endDate)}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: colorCounts.entries.map((entry) {
                  return Chip(
                    avatar: BloodColorSwatch(bloodColor: entry.key, size: 14),
                    label: Text('${entry.key.label} (${entry.value})'),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Text(
                'Daily Colour Timeline',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 6),
              ...days.asMap().entries.map((entry) {
                final idx = entry.key;
                final rec = entry.value;
                final c = BloodColor.fromKey(rec.bloodColor);
                final flow = FlowIntensity.fromKey(rec.flowIntensity);
                final date = FloraDateUtils.parseIsoDate(rec.date);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 96,
                        child: Text(
                          'Day ${idx + 1} (${FloraDateUtils.formatShort(date)})',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      if (c != null) ...[
                        BloodColorSwatch(bloodColor: c, size: 14),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            flow != null
                                ? '${c.label} • ${flow.label} flow'
                                : c.label,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ] else ...[
                        Icon(
                          Icons.remove_circle_outline_rounded,
                          size: 14,
                          color: isDark
                              ? FloraColors.eveningSecondaryText
                              : FloraColors.secondaryText,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            flow != null
                                ? 'Not recorded • ${flow.label} flow'
                                : 'Not recorded',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildCycleHistoryCard(
    BuildContext context,
    List<CycleInterval> intervals,
  ) {
    final hasHidden = intervals.length > _initialVisibleCycles;
    final displayed = (_cycleHistoryExpanded || !hasHidden)
        ? intervals
        : intervals.sublist(intervals.length - _initialVisibleCycles);

    final subtitle = intervals.isEmpty
        ? null
        : _cycleHistoryExpanded
            ? 'Showing all ${intervals.length} cycles'
            : hasHidden
                ? 'Showing latest $_initialVisibleCycles of ${intervals.length} cycles'
                : '${intervals.length} recorded ${intervals.length == 1 ? 'cycle' : 'cycles'}';

    return FloraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cycle Length History',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              if (intervals.isNotEmpty)
                TextButton.icon(
                  onPressed: () => setState(
                    () => _cycleHistoryExpanded = !_cycleHistoryExpanded,
                  ),
                  icon: Icon(
                    _cycleHistoryExpanded
                        ? Icons.close_fullscreen_rounded
                        : Icons.open_in_full_rounded,
                    size: 16,
                  ),
                  label: Text(_cycleHistoryExpanded ? 'Collapse' : 'Expand'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (intervals.isEmpty)
            Text(
              'Log at least two confirmed periods to view cycle length trends.',
              style: Theme.of(context).textTheme.bodySmall,
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final chartHeight = _cycleHistoryExpanded ? 260.0 : 190.0;
                final needsScroll =
                    _cycleHistoryExpanded && displayed.length > _initialVisibleCycles;
                final chartWidth = needsScroll
                    ? math.max(constraints.maxWidth, displayed.length * 64.0)
                    : constraints.maxWidth;

                final chart = SizedBox(
                  width: chartWidth,
                  height: chartHeight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12, top: 8),
                    child: LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: true),
                        lineTouchData: LineTouchData(
                          touchTooltipData: LineTouchTooltipData(
                            getTooltipItems: (touchedSpots) => touchedSpots
                                .map((spot) {
                                  final idx = spot.x.toInt();
                                  final dateLabel = (idx >= 0 &&
                                          idx < displayed.length)
                                      ? FloraDateUtils.formatShort(
                                          displayed[idx].currentStart,
                                        )
                                      : '';
                                  return LineTooltipItem(
                                    '$dateLabel\n${spot.y.round()} days',
                                    const TextStyle(
                                      color: FloraColors.warmWhite,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  );
                                })
                                .toList(),
                          ),
                        ),
                        titlesData: FlTitlesData(
                          rightTitles: const AxisTitles(),
                          topTitles: const AxisTitles(),
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 34,
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              interval: 1,
                              getTitlesWidget: (value, meta) {
                                final idx = value.toInt();
                                if (value != idx.toDouble() ||
                                    idx < 0 ||
                                    idx >= displayed.length) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    FloraDateUtils.formatShort(
                                      displayed[idx].currentStart,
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
                            spots: displayed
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
                );

                if (needsScroll) {
                  return Scrollbar(
                    controller: _cycleChartScrollController,
                    thumbVisibility: true,
                    child: SingleChildScrollView(
                      controller: _cycleChartScrollController,
                      scrollDirection: Axis.horizontal,
                      child: chart,
                    ),
                  );
                }
                return chart;
              },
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? FloraColors.lavender : FloraColors.deepViolet;

    return FloraCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent, size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: accent,
                ),
          ),
          const SizedBox(height: 2),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
