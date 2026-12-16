import 'package:material_ui/material_ui.dart';

import '../../core/constants/flora_colors.dart';

/// Soft rounded card styled in Flora's pale lavender palette with gentle shadow.
class FloraCard extends StatelessWidget {
  const FloraCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.gradient,
    this.backgroundColor,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Gradient? gradient;
  final Color? backgroundColor;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultBg =
        isDark ? FloraColors.eveningCard : FloraColors.paleLilac;
    final defaultBorder =
        isDark ? FloraColors.eveningBorder : FloraColors.lightLavender;

    final content = Material(
      type: MaterialType.transparency,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: onTap,
              child: Padding(padding: padding, child: child),
            ),
    );

    return Container(
      decoration: BoxDecoration(
        color: gradient == null ? (backgroundColor ?? defaultBg) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor ?? defaultBorder),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : FloraColors.deepViolet)
                .withValues(alpha: isDark ? 0.25 : 0.05),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: content,
    );
  }
}
