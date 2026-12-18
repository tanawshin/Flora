import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/flora_colors.dart';

/// Metadata for a primary Flora navigation destination.
class FloraNavDestination {
  const FloraNavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Custom animated bottom navigation bar styled in Flora's Warm Lavender theme
/// (permanently `#E3D1FF` in light mode) with a sliding purple pill indicator.
class FloraBottomNavBar extends StatelessWidget {
  const FloraBottomNavBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final List<FloraNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static const double barHeight = 62;
  static const Duration _animDuration = Duration(milliseconds: 280);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Warm Lavender (#E3D1FF) is permanently required in light mode.
    final backgroundColor =
        isDark ? FloraColors.eveningSurface : FloraColors.warmLavender;
    final capsuleColor =
        isDark ? FloraColors.royalPurple : FloraColors.deepViolet;
    final activeIconColor = FloraColors.warmWhite;
    final activeLabelColor =
        isDark ? FloraColors.paleLilac : FloraColors.deepViolet;
    final inactiveColor = isDark
        ? FloraColors.eveningSecondaryText
        : FloraColors.darkText.withValues(alpha: 0.64);
    final topBorderColor = isDark
        ? FloraColors.eveningBorder
        : FloraColors.lavender.withValues(alpha: 0.55);
    final shadowColor = isDark
        ? Colors.black.withValues(alpha: 0.32)
        : FloraColors.deepViolet.withValues(alpha: 0.12);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: topBorderColor, width: 1)),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: SafeArea(
          top: false,
          left: false,
          right: false,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.0),
            ),
            child: SizedBox(
              height: barHeight,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final count = destinations.length;
                  final slotWidth =
                      count > 0 ? constraints.maxWidth / count : 0.0;
                  final pillWidth = math.min(48.0, math.max(36.0, slotWidth - 8));
                  final pillLeft = count > 0
                      ? (selectedIndex * slotWidth) + (slotWidth - pillWidth) / 2
                      : 0.0;

                  return Stack(
                    children: [
                      // Smooth sliding selection capsule behind the active icon.
                      AnimatedPositioned(
                        duration: _animDuration,
                        curve: Curves.easeOutCubic,
                        left: pillLeft,
                        top: 8,
                        width: pillWidth,
                        height: 30,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: capsuleColor,
                              borderRadius: BorderRadius.circular(15),
                              boxShadow: [
                                BoxShadow(
                                  color: capsuleColor.withValues(alpha: 0.28),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: List.generate(count, (index) {
                          final item = destinations[index];
                          final isSelected = index == selectedIndex;

                          return Expanded(
                            child: Semantics(
                              button: true,
                              selected: isSelected,
                              label: item.label,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                splashColor:
                                    capsuleColor.withValues(alpha: 0.12),
                                highlightColor: Colors.transparent,
                                onTap: () => onDestinationSelected(index),
                                child: SizedBox(
                                  height: barHeight,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        height: 30,
                                        child: Center(
                                          child: AnimatedScale(
                                            scale: isSelected ? 1.08 : 1.0,
                                            duration: const Duration(
                                              milliseconds: 220,
                                            ),
                                            curve: Curves.easeOutCubic,
                                            child: Icon(
                                              isSelected
                                                  ? item.selectedIcon
                                                  : item.icon,
                                              size: 20,
                                              color: isSelected
                                                  ? activeIconColor
                                                  : inactiveColor,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 2,
                                        ),
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: AnimatedDefaultTextStyle(
                                            duration: _animDuration,
                                            curve: Curves.easeOutCubic,
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              height: 1.1,
                                              letterSpacing: -0.2,
                                              fontWeight: isSelected
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                              color: isSelected
                                                  ? activeLabelColor
                                                  : inactiveColor,
                                            ),
                                            child: Text(
                                              item.label,
                                              maxLines: 1,
                                              softWrap: false,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
