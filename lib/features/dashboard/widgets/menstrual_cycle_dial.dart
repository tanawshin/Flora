import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/flora_colors.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/period_with_days.dart';
import '../../../fertility/fertility_models.dart';
import '../../../fertility/fertility_theme_config.dart';
import '../../../prediction/prediction_models.dart';

enum DialPhaseType {
  menstrual,
  follicular,
  ovulation,
  luteal,
}

class CycleDialPhaseSegment {
  const CycleDialPhaseSegment({
    required this.type,
    required this.label,
    required this.shortLabel,
    required this.startDay,
    required this.endDay,
    required this.icon,
    required this.explanation,
  });

  final DialPhaseType type;
  final String label;
  final String shortLabel;
  final int startDay;
  final int endDay;
  final IconData icon;
  final String explanation;

  String get dayRangeLabel =>
      startDay == endDay ? 'Day $startDay' : 'Days $startDay–$endDay';

  bool containsDay(int day) => day >= startDay && day <= endDay;
}

class CycleDialData {
  const CycleDialData({
    required this.totalCycleDays,
    required this.currentCycleDay,
    required this.currentPhase,
    required this.segments,
    required this.isUncertain,
    required this.uncertaintyLabel,
  });

  final int totalCycleDays;
  final int currentCycleDay;
  final DialPhaseType currentPhase;
  final List<CycleDialPhaseSegment> segments;
  final bool isUncertain;
  final String? uncertaintyLabel;

  /// Effective day clamped onto the dial circumference (1..totalCycleDays)
  /// while [currentCycleDay] preserves the true elapsed cycle day.
  int get indicatorDay => currentCycleDay.clamp(1, totalCycleDays);

  /// Clockwise angle in radians starting from 12 o'clock (-pi / 2) for [day].
  double angleForDay(int day) {
    final clamped = day.clamp(1, totalCycleDays);
    final fraction = (clamped - 1) / totalCycleDays;
    return -math.pi / 2 + fraction * 2 * math.pi;
  }

  CycleDialPhaseSegment segmentFor(DialPhaseType type) {
    return segments.firstWhere(
      (s) => s.type == type,
      orElse: () => segments.first,
    );
  }
}

/// Pure presentation-layer adapter that maps Flora's existing prediction and
/// fertility estimates onto a dynamic N-day circular dial without altering
/// Flora's underlying menstrual prediction algorithm.
abstract final class CycleDialCalculator {
  static CycleDialData? build({
    required List<PeriodWithDays> periods,
    required PredictionResult prediction,
    required FertilityEstimate fertility,
    required int? cycleDay,
    required CyclePhase? phase,
  }) {
    if (periods.isEmpty ||
        cycleDay == null ||
        cycleDay < 1 ||
        prediction.insufficientData) {
      return null;
    }

    final rawCycleLength = prediction.predictedCycleLength ??
        fertility.estimatedCycleLengthDays;
    if (rawCycleLength == null || rawCycleLength < AppConstants.minPlausibleCycleDays) {
      return null;
    }

    final totalDays = rawCycleLength.clamp(
      AppConstants.minPlausibleCycleDays,
      AppConstants.maxPlausibleCycleDays,
    ).toInt();

    final latestPeriod = periods.first;
    final rawBleeding = latestPeriod.completedBleedingDurationDays ??
        prediction.predictedBleedingDuration ??
        5;
    final menstrualEnd = rawBleeding.clamp(2, math.max(2, totalDays ~/ 3)).toInt();

    // Derive ovulation center from existing FertilityEstimate when available,
    // otherwise from individualized luteal length (never hardcoded to Day 14).
    int ovulationCenter;
    if (fertility.estimatedOvulationDate != null) {
      final offset = FloraDateUtils.daysBetween(
            latestPeriod.startDate,
            fertility.estimatedOvulationDate!,
          ) +
          1;
      ovulationCenter = offset.clamp(menstrualEnd + 2, totalDays - 3).toInt();
    } else {
      final lutealLength = (fertility.estimatedLutealLengthDays ?? 14).clamp(
        10,
        16,
      ).toInt();
      ovulationCenter = (totalDays - lutealLength).clamp(
        menstrualEnd + 2,
        totalDays - 3,
      ).toInt();
    }

    final ovStart = math.max(menstrualEnd + 1, ovulationCenter - 1);
    final ovEnd = math.min(totalDays - 1, ovulationCenter + 1);
    final folStart = menstrualEnd + 1;
    final folEnd = math.max(folStart, ovStart - 1);
    final lutStart = math.min(totalDays, ovEnd + 1);

    final segments = <CycleDialPhaseSegment>[
      CycleDialPhaseSegment(
        type: DialPhaseType.menstrual,
        label: 'Menstrual Phase',
        shortLabel: 'Menstrual',
        startDay: 1,
        endDay: menstrualEnd,
        icon: Icons.water_drop_rounded,
        explanation:
            'Estimated bleeding phase based on your recorded or predicted period duration. Rest and gentle hydration can help during this phase.',
      ),
      if (folStart <= folEnd && folStart < ovStart)
        CycleDialPhaseSegment(
          type: DialPhaseType.follicular,
          label: 'Follicular Phase',
          shortLabel: 'Follicular',
          startDay: folStart,
          endDay: folEnd,
          icon: Icons.eco_outlined,
          explanation:
              'Estimated interval between the end of menstruation and ovulation as your body prepares for the next cycle shift.',
        ),
      CycleDialPhaseSegment(
        type: DialPhaseType.ovulation,
        label: 'Ovulation',
        shortLabel: 'Ovulation',
        startDay: ovStart,
        endDay: ovEnd,
        icon: Icons.wb_sunny_outlined,
        explanation:
            'Estimated ovulation window derived from your personal cycle length. Calendar estimates cannot confirm biological ovulation on their own.',
      ),
      if (lutStart <= totalDays)
        CycleDialPhaseSegment(
          type: DialPhaseType.luteal,
          label: 'Luteal Phase',
          shortLabel: 'Luteal',
          startDay: lutStart,
          endDay: totalDays,
          icon: Icons.nights_stay_outlined,
          explanation:
              'Estimated post-ovulation phase leading up to your next expected period.',
        ),
    ];

    final effectiveDay = cycleDay.clamp(1, totalDays);
    DialPhaseType activePhase;
    if (phase != null) {
      activePhase = switch (phase) {
        CyclePhase.menstrual => DialPhaseType.menstrual,
        CyclePhase.follicular => DialPhaseType.follicular,
        CyclePhase.ovulatory => DialPhaseType.ovulation,
        CyclePhase.luteal => DialPhaseType.luteal,
      };
    } else {
      activePhase = segments
          .firstWhere(
            (s) => s.containsDay(effectiveDay),
            orElse: () => segments.last,
          )
          .type;
    }

    final isUncertain = prediction.isPreliminary ||
        prediction.confidenceLevel == PredictionConfidence.low ||
        fertility.uncertaintyLevel == FertilityUncertaintyLevel.high;
    final uncertaintyLabel = isUncertain
        ? 'Estimated ranges • may vary with cycle irregularity'
        : 'Estimated from your $totalDays-day personal cycle';

    return CycleDialData(
      totalCycleDays: totalDays,
      currentCycleDay: cycleDay,
      currentPhase: activePhase,
      segments: segments,
      isUncertain: isUncertain,
      uncertaintyLabel: uncertaintyLabel,
    );
  }
}

class MenstrualCycleDial extends StatefulWidget {
  const MenstrualCycleDial({
    super.key,
    required this.data,
  });

  final CycleDialData data;

  @override
  State<MenstrualCycleDial> createState() => _MenstrualCycleDialState();
}

class _MenstrualCycleDialState extends State<MenstrualCycleDial> {
  DialPhaseType? _inspectedPhase;

  Color _phaseColor(DialPhaseType type, bool isDark) {
    return switch (type) {
      DialPhaseType.menstrual =>
        isDark ? const Color(0xFF8C5CC9) : FloraColors.deepViolet,
      DialPhaseType.follicular =>
        isDark ? const Color(0xFFAE84E0) : FloraColors.orchidPurple,
      DialPhaseType.ovulation => isDark
          ? FertilityColors.darkPrimaryAccent
          : FertilityColors.lightPrimaryAccent,
      DialPhaseType.luteal =>
        isDark ? const Color(0xFF6B5A94) : FloraColors.lavender,
    };
  }

  Color _phaseTint(DialPhaseType type, bool isDark) {
    return switch (type) {
      DialPhaseType.menstrual => isDark
          ? const Color(0xFF3E2957)
          : FloraColors.deepViolet.withValues(alpha: 0.14),
      DialPhaseType.follicular => isDark
          ? const Color(0xFF473363)
          : FloraColors.orchidPurple.withValues(alpha: 0.16),
      DialPhaseType.ovulation => isDark
          ? FertilityColors.darkHighlightBackground
          : FertilityColors.lightHighlightBackground,
      DialPhaseType.luteal => isDark
          ? const Color(0xFF342B47)
          : FloraColors.lightLavender.withValues(alpha: 0.7),
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final data = widget.data;
    final currentSegment = data.segmentFor(data.currentPhase);
    final targetAngle = data.angleForDay(data.indicatorDay);
    final selectedPhase = _inspectedPhase;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 320.0;
        final dialSize = maxWidth.clamp(216.0, 240.0);

        return Column(
          children: [
            // "TODAY — DAY N" pill badge above dial
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: isDark
                    ? FloraColors.eveningSurface
                    : FloraColors.warmWhite.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: _phaseColor(data.currentPhase, isDark)
                      .withValues(alpha: 0.55),
                ),
              ),
              child: Text(
                'TODAY — DAY ${data.currentCycleDay}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: isDark
                          ? FloraColors.eveningText
                          : FloraColors.deepViolet,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: SizedBox(
                width: dialSize,
                height: dialSize,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: targetAngle),
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeOutCubic,
                  builder: (context, animatedAngle, child) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: Size.square(dialSize),
                          painter: _CycleDialPainter(
                            data: data,
                            indicatorAngle: animatedAngle,
                            isDark: isDark,
                            phaseColorResolver: (t) => _phaseColor(t, isDark),
                          ),
                        ),
                        // Central circular status display
                        Container(
                          width: dialSize * 0.50,
                          height: dialSize * 0.50,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isDark
                                ? FloraColors.eveningCard
                                : FloraColors.warmWhite,
                            border: Border.all(
                              color: _phaseColor(data.currentPhase, isDark)
                                  .withValues(alpha: 0.45),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: (isDark
                                        ? Colors.black
                                        : FloraColors.deepViolet)
                                    .withValues(alpha: isDark ? 0.35 : 0.10),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: SizedBox(
                              width: dialSize * 0.44,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'DAY',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          letterSpacing: 1.2,
                                          fontWeight: FontWeight.w700,
                                          color: isDark
                                              ? FloraColors.eveningSecondaryText
                                              : FloraColors.secondaryText,
                                        ),
                                  ),
                                  Text(
                                    '${data.currentCycleDay}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .displaySmall
                                        ?.copyWith(
                                          fontSize: dialSize * 0.13,
                                          height: 1.05,
                                          fontWeight: FontWeight.w800,
                                          color: isDark
                                              ? FloraColors.eveningText
                                              : FloraColors.deepViolet,
                                        ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'CURRENT PHASE',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          fontSize: 8.5,
                                          letterSpacing: 0.7,
                                          color: isDark
                                              ? FloraColors.eveningSecondaryText
                                              : FloraColors.secondaryText,
                                        ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    currentSegment.label.toUpperCase(),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: _phaseColor(
                                            data.currentPhase,
                                            isDark,
                                          ),
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            if (data.uncertaintyLabel != null) ...[
              const SizedBox(height: 8),
              Text(
                data.uncertaintyLabel!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isDark
                          ? FloraColors.eveningSecondaryText
                          : FloraColors.secondaryText,
                    ),
              ),
            ],
            const SizedBox(height: 12),
            // Interactive phase breakdown chips (tap to inspect explanation)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: data.segments.map((seg) {
                final isActive = seg.type == data.currentPhase;
                final isInspected = seg.type == selectedPhase;
                final accent = _phaseColor(seg.type, isDark);
                final bg = _phaseTint(seg.type, isDark);

                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => setState(() {
                    _inspectedPhase =
                        _inspectedPhase == seg.type ? null : seg.type;
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: (isActive || isInspected)
                            ? accent
                            : accent.withValues(alpha: 0.35),
                        width: (isActive || isInspected) ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(seg.icon, size: 14, color: accent),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            '${seg.shortLabel} · ${seg.dayRangeLabel}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: isDark
                                      ? FloraColors.eveningText
                                      : FloraColors.darkText,
                                  fontWeight: isActive
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            if (selectedPhase != null) ...[
              const SizedBox(height: 10),
              Builder(
                builder: (ctx) {
                  final seg = data.segmentFor(selectedPhase);
                  final accent = _phaseColor(seg.type, isDark);
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _phaseTint(seg.type, isDark),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: accent.withValues(alpha: 0.45)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${seg.label} (${seg.dayRangeLabel})',
                          style:
                              Theme.of(ctx).textTheme.labelMedium?.copyWith(
                                    color: accent,
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          seg.explanation,
                          style: Theme.of(ctx).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ],
        );
      },
    );
  }
}

class _CycleDialPainter extends CustomPainter {
  const _CycleDialPainter({
    required this.data,
    required this.indicatorAngle,
    required this.isDark,
    required this.phaseColorResolver,
  });

  final CycleDialData data;
  final double indicatorAngle;
  final bool isDark;
  final Color Function(DialPhaseType) phaseColorResolver;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2;
    final ringRadius = outerRadius * 0.72;
    final ringStroke = outerRadius * 0.16;
    final numberRadius = outerRadius * 0.90;
    final tickInner = outerRadius * 0.805;
    final tickOuter = outerRadius * 0.835;

    final totalDays = data.totalCycleDays;
    final sweepPerDay = (2 * math.pi) / totalDays;

    // 1. Subtle base track
    final trackPaint = Paint()
      ..color = (isDark ? FloraColors.eveningBorder : FloraColors.lightLavender)
          .withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = ringStroke;
    canvas.drawCircle(center, ringRadius, trackPaint);

    // 2. Segmented phase arcs
    const gapRadians = 0.03;
    for (final seg in data.segments) {
      final startAngle = -math.pi / 2 + ((seg.startDay - 1) * sweepPerDay);
      final dayCount = seg.endDay - seg.startDay + 1;
      final sweep = math.max(0.05, dayCount * sweepPerDay - gapRadians);
      final isCurrent = seg.type == data.currentPhase;
      final color = phaseColorResolver(seg.type);

      final arcPaint = Paint()
        ..color = color.withValues(alpha: isCurrent ? 0.95 : 0.62)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isCurrent ? ringStroke * 1.08 : ringStroke * 0.94
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: ringRadius),
        startAngle + gapRadians / 2,
        sweep,
        false,
        arcPaint,
      );
    }

    // 3. Outer tick marks & adaptive day numbers
    final labelStep = totalDays <= 30
        ? 1
        : totalDays <= 42
            ? 2
            : 3;
    final fontSize = totalDays <= 28
        ? 9.5
        : totalDays <= 35
            ? 8.5
            : 8.0;

    final tickPaint = Paint()
      ..color = (isDark
              ? FloraColors.eveningSecondaryText
              : FloraColors.secondaryText)
          .withValues(alpha: 0.55)
      ..strokeWidth = 1.1;

    for (var day = 1; day <= totalDays; day++) {
      final angle = -math.pi / 2 + ((day - 1) * sweepPerDay);
      final cosA = math.cos(angle);
      final sinA = math.sin(angle);

      // Draw tick mark for every single cycle day
      canvas.drawLine(
        Offset(center.dx + tickInner * cosA, center.dy + tickInner * sinA),
        Offset(center.dx + tickOuter * cosA, center.dy + tickOuter * sinA),
        tickPaint,
      );

      // Draw day number (skipping current indicator day so it doesn't collide)
      final shouldDrawLabel =
          day == 1 || day == totalDays || (day % labelStep == 0);
      if (shouldDrawLabel && day != data.indicatorDay) {
        final tp = TextPainter(
          text: TextSpan(
            text: '$day',
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? FloraColors.eveningSecondaryText
                  : FloraColors.darkText.withValues(alpha: 0.72),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        final pos = Offset(
          center.dx + numberRadius * cosA - tp.width / 2,
          center.dy + numberRadius * sinA - tp.height / 2,
        );
        tp.paint(canvas, pos);
      }
    }

    // 4. Glowing movable current-day indicator on the outer ring
    final indCenter = Offset(
      center.dx + ringRadius * math.cos(indicatorAngle),
      center.dy + ringRadius * math.sin(indicatorAngle),
    );
    final activeColor = phaseColorResolver(data.currentPhase);

    // Outer glow
    canvas.drawCircle(
      indCenter,
      15.5,
      Paint()..color = activeColor.withValues(alpha: 0.28),
    );
    // Crisp white/dark halo
    canvas.drawCircle(
      indCenter,
      11.5,
      Paint()..color = isDark ? FloraColors.eveningCard : Colors.white,
    );
    // Core indicator dot
    canvas.drawCircle(
      indCenter,
      9.5,
      Paint()..color = activeColor,
    );

    // Current day number inside indicator
    final dayPainter = TextPainter(
      text: TextSpan(
        text: '${data.indicatorDay}',
        style: const TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    dayPainter.paint(
      canvas,
      Offset(
        indCenter.dx - dayPainter.width / 2,
        indCenter.dy - dayPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _CycleDialPainter oldDelegate) {
    return oldDelegate.data.totalCycleDays != data.totalCycleDays ||
        oldDelegate.data.currentCycleDay != data.currentCycleDay ||
        oldDelegate.data.currentPhase != data.currentPhase ||
        oldDelegate.indicatorAngle != indicatorAngle ||
        oldDelegate.isDark != isDark;
  }
}
