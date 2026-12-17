import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/flora_colors.dart';

/// Displays Flora's neutral educational note about menstrual blood colour.
Future<void> showBloodColorInfoDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.info_outline_rounded, color: FloraColors.deepViolet),
          SizedBox(width: 8),
          Expanded(child: Text('About Blood Colour')),
        ],
      ),
      content: const Text(bloodColorHealthNote),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Got it'),
        ),
      ],
    ),
  );
}

/// Circular representative colour swatch for a [BloodColor].
class BloodColorSwatch extends StatelessWidget {
  const BloodColorSwatch({
    super.key,
    required this.bloodColor,
    this.size = 18,
  });

  final BloodColor bloodColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final swatch = FloraColors.bloodColorSwatch(bloodColor);
    final isOtherOrUnsure =
        bloodColor == BloodColor.other || bloodColor == BloodColor.notSure;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: swatch,
        shape: BoxShape.circle,
        border: Border.all(
          color: isDark
              ? FloraColors.warmWhite.withValues(alpha: 0.45)
              : FloraColors.darkText.withValues(alpha: 0.25),
          width: 1.2,
        ),
      ),
      child: isOtherOrUnsure
          ? Center(
              child: Text(
                '?',
                style: TextStyle(
                  fontSize: size * 0.58,
                  fontWeight: FontWeight.w800,
                  height: 1,
                  color: FloraColors.darkText,
                ),
              ),
            )
          : null,
    );
  }
}

/// Compact pill badge showing both swatch and accessible text label.
class BloodColorBadge extends StatelessWidget {
  const BloodColorBadge({
    super.key,
    required this.bloodColor,
  });

  final BloodColor bloodColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isDark ? FloraColors.eveningSurface : FloraColors.warmWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? FloraColors.eveningBorder : FloraColors.lightLavender,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          BloodColorSwatch(bloodColor: bloodColor, size: 14),
          const SizedBox(width: 6),
          Text(
            bloodColor.label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isDark ? FloraColors.eveningText : FloraColors.darkText,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

/// Selectable blood-colour section with swatch + label cards, optional clearing,
/// and accessible health-information tooltip dialog.
class BloodColorPickerSection extends StatelessWidget {
  const BloodColorPickerSection({
    super.key,
    required this.selectedColor,
    required this.onChanged,
    this.title = 'Blood Colour',
    this.instruction = 'Select the colour you observed today.',
    this.compact = false,
  });

  final BloodColor? selectedColor;
  final ValueChanged<BloodColor?> onChanged;
  final String title;
  final String instruction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Wrap(
                spacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    '(Optional)',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  IconButton(
                    tooltip: 'Blood colour information',
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 28, minHeight: 28),
                    icon: Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: isDark
                          ? FloraColors.lavender
                          : FloraColors.royalPurple,
                    ),
                    onPressed: () => showBloodColorInfoDialog(context),
                  ),
                ],
              ),
            ),
            if (selectedColor != null)
              TextButton(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                ),
                onPressed: () => onChanged(null),
                child: const Text('Clear'),
              ),
          ],
        ),
        if (instruction.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            instruction,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        SizedBox(height: compact ? 8 : 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: BloodColor.selectableOptions.map((option) {
            final isSelected =
                selectedColor != null && selectedColor!.matchesOption(option);
            final bgColor = isSelected
                ? (isDark
                    ? FloraColors.deepViolet
                    : FloraColors.lightLavender)
                : (isDark ? FloraColors.eveningSurface : FloraColors.warmWhite);
            final borderColor = isSelected
                ? (isDark ? FloraColors.lavender : FloraColors.deepViolet)
                : (isDark
                    ? FloraColors.eveningBorder
                    : FloraColors.lightLavender);
            final labelColor = isSelected
                ? (isDark ? FloraColors.paleLilac : FloraColors.deepViolet)
                : (isDark ? FloraColors.eveningText : FloraColors.darkText);

            return Semantics(
              button: true,
              selected: isSelected,
              label: option.label,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => onChanged(isSelected ? null : option),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 10 : 12,
                    vertical: compact ? 7 : 9,
                  ),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: borderColor,
                      width: isSelected ? 1.8 : 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BloodColorSwatch(
                        bloodColor: option,
                        size: compact ? 15 : 17,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        option.label,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: labelColor,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
