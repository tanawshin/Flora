import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/flora_colors.dart';

/// Custom-painted botanical blossom logo for Flora.
class FloraBotanicalLogo extends StatelessWidget {
  const FloraBotanicalLogo({
    super.key,
    this.size = 76,
    this.showBadge = true,
  });

  final double size;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    final flower = CustomPaint(
      size: Size.square(size),
      painter: _FloraBlossomPainter(),
    );

    if (!showBadge) return flower;

    return Container(
      width: size + 20,
      height: size + 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: FloraColors.heroGradient,
        boxShadow: [
          BoxShadow(
            color: FloraColors.deepViolet.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: FloraColors.warmWhite,
          width: 2.5,
        ),
      ),
      child: Center(child: flower),
    );
  }
}

class _FloraBlossomPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.38;

    // Delicate botanical stem & leaves beneath the blossom
    final leafPaint = Paint()
      ..color = FloraColors.periwinkle.withValues(alpha: 0.45)
      ..style = PaintingStyle.fill;

    for (final angle in [-2.35, -0.78]) {
      canvas.save();
      canvas.translate(center.dx, center.dy + radius * 0.45);
      canvas.rotate(angle);
      final leaf = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(radius * 0.4, -radius * 0.2, radius * 0.7, 0)
        ..quadraticBezierTo(radius * 0.4, radius * 0.2, 0, 0);
      canvas.drawPath(leaf, leafPaint);
      canvas.restore();
    }

    // Outer 6 lavender/violet petals
    const petalCount = 6;
    for (var i = 0; i < petalCount; i++) {
      final angle = (i * 2 * math.pi) / petalCount - math.pi / 2;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);

      final petalPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: i.isEven
              ? [FloraColors.deepViolet, FloraColors.orchidPurple]
              : [FloraColors.royalPurple, FloraColors.lavender],
        ).createShader(
          Rect.fromCenter(
            center: Offset(0, -radius * 0.55),
            width: radius * 0.7,
            height: radius * 1.1,
          ),
        );

      final petal = Path()
        ..moveTo(0, 0)
        ..cubicTo(
          -radius * 0.42,
          -radius * 0.35,
          -radius * 0.36,
          -radius * 0.98,
          0,
          -radius * 1.06,
        )
        ..cubicTo(
          radius * 0.36,
          -radius * 0.98,
          radius * 0.42,
          -radius * 0.35,
          0,
          0,
        );

      canvas.drawPath(petal, petalPaint);
      canvas.restore();
    }

    // Soft blush inner petals
    for (var i = 0; i < petalCount; i++) {
      final angle =
          (i * 2 * math.pi) / petalCount - math.pi / 2 + math.pi / petalCount;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      final innerPaint = Paint()
        ..color = FloraColors.softPink.withValues(alpha: 0.75);
      final innerPetal = Path()
        ..moveTo(0, 0)
        ..cubicTo(
          -radius * 0.24,
          -radius * 0.22,
          -radius * 0.2,
          -radius * 0.58,
          0,
          -radius * 0.65,
        )
        ..cubicTo(
          radius * 0.2,
          -radius * 0.58,
          radius * 0.24,
          -radius * 0.22,
          0,
          0,
        );
      canvas.drawPath(innerPetal, innerPaint);
      canvas.restore();
    }

    // Warm golden-blush center
    canvas.drawCircle(
      center,
      radius * 0.23,
      Paint()..color = FloraColors.warmWhite,
    );
    canvas.drawCircle(
      center,
      radius * 0.16,
      Paint()..color = FloraColors.dustyRose,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Subtle floral background accent painted softly in corners of hero cards/screens.
class FloraFloralWatermark extends StatelessWidget {
  const FloraFloralWatermark({
    super.key,
    this.opacity = 0.12,
    this.size = 140,
  });

  final double opacity;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: opacity,
        child: CustomPaint(
          size: Size.square(size),
          painter: _BotanicalSprigPainter(),
        ),
      ),
    );
  }
}

class _BotanicalSprigPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stemPaint = Paint()
      ..color = FloraColors.royalPurple
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final stem = Path()
      ..moveTo(size.width * 0.15, size.height * 0.9)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.55,
        size.width * 0.78,
        size.height * 0.18,
      );
    canvas.drawPath(stem, stemPaint);

    final budPaint = Paint()..color = FloraColors.orchidPurple;
    final blushPaint = Paint()..color = FloraColors.dustyRose;

    final points = [
      Offset(size.width * 0.35, size.height * 0.68),
      Offset(size.width * 0.5, size.height * 0.52),
      Offset(size.width * 0.65, size.height * 0.36),
      Offset(size.width * 0.78, size.height * 0.18),
    ];

    for (var i = 0; i < points.length; i++) {
      final p = points[i];
      canvas.drawOval(
        Rect.fromCenter(center: p.translate(-8, -4), width: 18, height: 11),
        i.isEven ? budPaint : blushPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(center: p.translate(8, 3), width: 16, height: 10),
        i.isEven ? blushPaint : budPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
