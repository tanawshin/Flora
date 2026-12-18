import 'package:material_ui/material_ui.dart';

import '../../../pmos/pmos_theme_config.dart';

/// Rounded PMOS pink-themed card with crisp contrast in light and dark modes.
class PmosCard extends StatelessWidget {
  const PmosCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.softPink = false,
    this.backgroundColor,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool softPink;
  final Color? backgroundColor;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultBg = softPink
        ? (isDark
            ? PmosColors.darkSoftPinkSurface
            : PmosColors.lightSoftPinkSurface)
        : (isDark
            ? PmosColors.darkCardBackground
            : PmosColors.lightCardBackground);
    final defaultBorder =
        isDark ? PmosColors.darkBorder : PmosColors.lightBorder;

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
            color: (isDark ? Colors.black : PmosColors.lightPrimaryAccent)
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

enum PmosDialogActionStyle { primary, secondary, text, destructive }

class PmosDialogAction {
  const PmosDialogAction({
    required this.label,
    required this.onPressed,
    this.style = PmosDialogActionStyle.secondary,
  });

  final String label;
  final VoidCallback? onPressed;
  final PmosDialogActionStyle style;
}

/// Non-overlapping vertical-action dialog themed with PMOS Pink.
class PmosDialog extends StatelessWidget {
  const PmosDialog({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
    this.icon,
    this.maxWidth = 480,
  });

  final String title;
  final Widget content;
  final List<PmosDialogAction> actions;
  final IconData? icon;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = PmosThemeConfig.themeFor(Theme.of(context).brightness);
    final isDark = theme.brightness == Brightness.dark;
    final surface = isDark
        ? PmosColors.darkCardBackground
        : PmosColors.lightCardBackground;
    final border = isDark ? PmosColors.darkBorder : PmosColors.lightBorder;

    return PmosThemeScope(
      child: SafeArea(
        child: Dialog(
          backgroundColor: surface,
          surfaceTintColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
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
                              ? PmosColors.darkPrimaryAccent
                              : PmosColors.lightAccessibleButtonPink,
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
                      _PmosDialogButton(action: actions[i]),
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

class _PmosDialogButton extends StatelessWidget {
  const _PmosDialogButton({required this.action});
  final PmosDialogAction action;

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
      PmosDialogActionStyle.primary => FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: minSize,
            padding: pad,
            shape: shape,
          ),
          onPressed: action.onPressed,
          child: label,
        ),
      PmosDialogActionStyle.destructive => FilledButton(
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
      PmosDialogActionStyle.secondary => OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: minSize,
            padding: pad,
            shape: shape,
          ),
          onPressed: action.onPressed,
          child: label,
        ),
      PmosDialogActionStyle.text => TextButton(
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

/// Shows a pink-themed DatePicker from anywhere inside the PMOS Assessment module.
Future<DateTime?> showPmosDatePicker(
  BuildContext context, {
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) {
  final theme = PmosThemeConfig.themeFor(Theme.of(context).brightness);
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
