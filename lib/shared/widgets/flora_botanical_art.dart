import 'package:material_ui/material_ui.dart';

import '../../core/constants/flora_colors.dart';

/// Flora's high-resolution flower logo widget backed by `assets/images/flora_logo.png`.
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final flower = Image.asset(
      'assets/images/flora_logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      semanticLabel: 'Flora flower logo',
    );

    if (!showBadge) return flower;

    return Container(
      width: size + 20,
      height: size + 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: isDark
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  FloraColors.eveningCard,
                  FloraColors.eveningSurface,
                ],
              )
            : FloraColors.heroGradient,
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : FloraColors.deepViolet)
                .withValues(alpha: isDark ? 0.28 : 0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: isDark ? FloraColors.eveningBorder : FloraColors.warmWhite,
          width: 2.2,
        ),
      ),
      child: Center(child: flower),
    );
  }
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
