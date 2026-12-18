import 'package:material_ui/material_ui.dart';

import '../../../fertility/fertility_theme_config.dart';
import '../../../shared/widgets/flora_bottom_nav_bar.dart';

/// Rounded Peach & Terracotta card with crisp contrast in light and dark modes.
class FertilityCard extends StatelessWidget {
  const FertilityCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.softPeach = false,
    this.highlighted = false,
    this.backgroundColor,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool softPeach;
  final bool highlighted;
  final Color? backgroundColor;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultBg = highlighted
        ? (isDark
            ? FertilityColors.darkHighlightBackground
            : FertilityColors.lightHighlightBackground)
        : softPeach
            ? (isDark
                ? FertilityColors.darkSecondaryBackground
                : FertilityColors.lightSecondaryBackground)
            : (isDark
                ? FertilityColors.darkSecondaryBackground
                : FertilityColors.lightCardBackground);
    final defaultBorder =
        isDark ? FertilityColors.darkBorder : FertilityColors.lightBorder;

    final inner = Material(
      type: MaterialType.transparency,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: onTap,
              child: Padding(padding: padding, child: child),
            ),
    );

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? defaultBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor ?? defaultBorder),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : FertilityColors.lightPrimaryAccent)
                .withValues(alpha: isDark ? 0.22 : 0.06),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: inner,
    );
  }
}

enum FertilityDialogActionStyle { primary, secondary, text, destructive }

class FertilityDialogAction {
  const FertilityDialogAction({
    required this.label,
    required this.onPressed,
    this.style = FertilityDialogActionStyle.secondary,
  });

  final String label;
  final VoidCallback? onPressed;
  final FertilityDialogActionStyle style;
}

/// Non-overlapping vertical-action dialog themed strictly in Peach & Terracotta.
class FertilityDialog extends StatelessWidget {
  const FertilityDialog({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
    this.icon,
    this.maxWidth = 440,
  });

  final String title;
  final Widget content;
  final List<FertilityDialogAction> actions;
  final IconData? icon;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = isDark
        ? FertilityColors.darkSecondaryBackground
        : FertilityColors.lightCardBackground;
    final border =
        isDark ? FertilityColors.darkBorder : FertilityColors.lightBorder;

    return FertilityThemeScope(
      child: SafeArea(
        child: Dialog(
          backgroundColor: bg,
          surfaceTintColor: Colors.transparent,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: border),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      if (icon != null) ...[
                        Icon(
                          icon,
                          color: isDark
                              ? FertilityColors.darkPrimaryAccent
                              : FertilityColors.lightActiveSelection,
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Text(title, style: theme.textTheme.titleLarge),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Flexible(
                    child: SingleChildScrollView(
                      child: DefaultTextStyle(
                        style: theme.textTheme.bodyMedium!,
                        child: content,
                      ),
                    ),
                  ),
                  if (actions.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    for (var i = 0; i < actions.length; i++) ...[
                      if (i > 0) const SizedBox(height: 10),
                      _FertilityDialogBtn(action: actions[i]),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FertilityDialogBtn extends StatelessWidget {
  const _FertilityDialogBtn({required this.action});
  final FertilityDialogAction action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const minSize = Size(double.infinity, 48);
    const pad = EdgeInsets.symmetric(horizontal: 18, vertical: 13);
    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
    final label = Text(
      action.label,
      textAlign: TextAlign.center,
      softWrap: true,
    );

    return switch (action.style) {
      FertilityDialogActionStyle.primary => FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: minSize,
            padding: pad,
            shape: shape,
          ),
          onPressed: action.onPressed,
          child: label,
        ),
      FertilityDialogActionStyle.destructive => FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.error,
            foregroundColor: theme.colorScheme.onError,
            minimumSize: minSize,
            padding: pad,
            shape: shape,
          ),
          onPressed: action.onPressed,
          child: label,
        ),
      FertilityDialogActionStyle.secondary => OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: minSize,
            padding: pad,
            shape: shape,
          ),
          onPressed: action.onPressed,
          child: label,
        ),
      FertilityDialogActionStyle.text => TextButton(
          style: TextButton.styleFrom(
            minimumSize: minSize,
            padding: pad,
            shape: shape,
          ),
          onPressed: action.onPressed,
          child: label,
        ),
    };
  }
}

/// Peach & Terracotta bottom navigation bar for Ovulation & Fertility reusing
/// [FloraSlidingPillNavBar]'s sliding-pill mechanics with its own warm palette.
class FertilityBottomNavBar extends StatelessWidget {
  const FertilityBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static const destinations = [
    FloraNavDestination(
      label: 'Overview',
      icon: Icons.wb_twilight_outlined,
      selectedIcon: Icons.wb_twilight_rounded,
    ),
    FloraNavDestination(
      label: 'Log',
      icon: Icons.thermostat_outlined,
      selectedIcon: Icons.thermostat_rounded,
    ),
    FloraNavDestination(
      label: 'Phases',
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book_rounded,
    ),
    FloraNavDestination(
      label: 'History',
      icon: Icons.history_rounded,
      selectedIcon: Icons.history_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark
        ? FertilityColors.darkSecondaryBackground
        : FertilityColors.lightSecondaryBackground;
    final borderColor =
        isDark ? FertilityColors.darkBorder : FertilityColors.lightBorder;
    final activePill = isDark
        ? FertilityColors.darkActiveSelection
        : FertilityColors.lightActiveSelection;
    final activeIcon = isDark ? FertilityColors.darkBackground : Colors.white;
    final activeLabel = isDark
        ? FertilityColors.darkPrimaryText
        : FertilityColors.lightPrimaryText;
    final inactiveColor = isDark
        ? FertilityColors.darkSecondaryText
        : FertilityColors.lightSecondaryText;

    return FloraSlidingPillNavBar(
      destinations: destinations,
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      backgroundColor: bg,
      capsuleColor: activePill,
      activeIconColor: activeIcon,
      activeLabelColor: activeLabel,
      inactiveColor: inactiveColor,
      border: Border(top: BorderSide(color: borderColor)),
      leftSafeArea: true,
      rightSafeArea: true,
    );
  }
}

/// Shows a Peach & Terracotta themed DatePicker inside Ovulation & Fertility.
Future<DateTime?> showFertilityDatePicker(
  BuildContext context, {
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) {
  final theme = FertilityThemeConfig.themeFor(Theme.of(context).brightness);
  return showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
    builder: (ctx, child) => Theme(
      data: theme,
      child: child ?? const SizedBox.shrink(),
    ),
  );
}

/// Shows a Peach & Terracotta themed TimePicker inside Ovulation & Fertility.
Future<TimeOfDay?> showFertilityTimePicker(
  BuildContext context, {
  required TimeOfDay initialTime,
}) {
  final theme = FertilityThemeConfig.themeFor(Theme.of(context).brightness);
  return showTimePicker(
    context: context,
    initialTime: initialTime,
    builder: (ctx, child) => Theme(
      data: theme,
      child: child ?? const SizedBox.shrink(),
    ),
  );
}
