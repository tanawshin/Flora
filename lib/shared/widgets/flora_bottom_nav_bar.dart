import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/flora_colors.dart';

/// Metadata for a navigation destination rendered by [FloraSlidingPillNavBar].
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

/// Shared bottom navigation bar implementing Flora's smooth sliding-pill
/// indicator, icon scale, typography transition, and ink interaction mechanics.
/// Module shells supply their own colours, borders, corners, and shadows.
class FloraSlidingPillNavBar extends StatelessWidget {
  const FloraSlidingPillNavBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.backgroundColor,
    required this.capsuleColor,
    required this.activeIconColor,
    required this.activeLabelColor,
    required this.inactiveColor,
    required this.border,
    this.borderRadius = BorderRadius.zero,
    this.boxShadow,
    this.capsuleShadow,
    this.leftSafeArea = false,
    this.rightSafeArea = false,
  });

  final List<FloraNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Color backgroundColor;
  final Color capsuleColor;
  final Color activeIconColor;
  final Color activeLabelColor;
  final Color inactiveColor;
  final BoxBorder border;
  final BorderRadius borderRadius;
  final List<BoxShadow>? boxShadow;
  final List<BoxShadow>? capsuleShadow;
  final bool leftSafeArea;
  final bool rightSafeArea;

  static const double barHeight = 62;
  static const Duration animDuration = Duration(milliseconds: 280);
  static const Duration scaleDuration = Duration(milliseconds: 220);
  static const Curve animCurve = Curves.easeOutCubic;

  @override
  Widget build(BuildContext context) {
    final content = MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: const TextScaler.linear(1.0),
      ),
      child: SizedBox(
        height: barHeight,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final count = destinations.length;
            final slotWidth = count > 0 ? constraints.maxWidth / count : 0.0;
            final pillWidth = math.min(48.0, math.max(36.0, slotWidth - 8));
            final pillLeft = count > 0
                ? (selectedIndex * slotWidth) + (slotWidth - pillWidth) / 2
                : 0.0;

            return Stack(
              children: [
                // Smooth sliding selection capsule behind the active icon.
                AnimatedPositioned(
                  duration: animDuration,
                  curve: animCurve,
                  left: pillLeft,
                  top: 8,
                  width: pillWidth,
                  height: 30,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: capsuleColor,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: capsuleShadow,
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
                          splashColor: capsuleColor.withValues(alpha: 0.12),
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
                                      duration: scaleDuration,
                                      curve: animCurve,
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
                                      duration: animDuration,
                                      curve: animCurve,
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
    );

    final safeInner = SafeArea(
      top: false,
      left: leftSafeArea,
      right: rightSafeArea,
      child: content,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: borderRadius,
        border: border,
        boxShadow: boxShadow,
      ),
      child: borderRadius == BorderRadius.zero
          ? safeInner
          : ClipRRect(
              borderRadius: borderRadius,
              child: safeInner,
            ),
    );
  }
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

  static const double barHeight = FloraSlidingPillNavBar.barHeight;
  static const Duration _animDuration = FloraSlidingPillNavBar.animDuration;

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

    assert(_animDuration.inMilliseconds == 280);
    return FloraSlidingPillNavBar(
      destinations: destinations,
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      backgroundColor: backgroundColor,
      capsuleColor: capsuleColor,
      activeIconColor: activeIconColor,
      activeLabelColor: activeLabelColor,
      inactiveColor: inactiveColor,
      border: Border(top: BorderSide(color: topBorderColor, width: 1)),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      boxShadow: [
        BoxShadow(
          color: shadowColor,
          blurRadius: 16,
          offset: const Offset(0, -4),
        ),
      ],
      capsuleShadow: [
        BoxShadow(
          color: capsuleColor.withValues(alpha: 0.28),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }
}
