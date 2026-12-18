import 'package:material_ui/material_ui.dart';

import '../../core/constants/flora_colors.dart';

enum FloraDialogActionStyle { primary, secondary, text, destructive }

class FloraDialogAction {
  const FloraDialogAction({
    required this.label,
    required this.onPressed,
    this.style = FloraDialogActionStyle.secondary,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final FloraDialogActionStyle style;
  final IconData? icon;
}

/// Shared non-overlapping vertical-action dialog for Flora.
/// Stacks action buttons cleanly with consistent gaps, wrapped centered labels,
/// scrollable body content, safe-area awareness, and balanced desktop max width.
class FloraDialog extends StatelessWidget {
  const FloraDialog({
    super.key,
    this.title,
    this.icon,
    this.iconColor,
    required this.content,
    required this.actions,
    this.maxWidth = 440,
  });

  final String? title;
  final IconData? icon;
  final Color? iconColor;
  final Widget content;
  final List<FloraDialogAction> actions;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surface = isDark ? FloraColors.eveningCard : FloraColors.offWhite;
    final border =
        isDark ? FloraColors.eveningBorder : FloraColors.lightLavender;

    return SafeArea(
      child: Dialog(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: border, width: 1),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title != null) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (icon != null) ...[
                        Icon(
                          icon,
                          color: iconColor ??
                              (isDark
                                  ? FloraColors.lavender
                                  : FloraColors.deepViolet),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Text(
                          title!,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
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
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < actions.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        _DialogActionButton(action: actions[i]),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DialogActionButton extends StatelessWidget {
  const _DialogActionButton({required this.action});

  final FloraDialogAction action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    const minSize = Size(double.infinity, 48);
    const padding = EdgeInsets.symmetric(horizontal: 18, vertical: 13);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );

    final labelChild = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.max,
      children: [
        if (action.icon != null) ...[
          Icon(action.icon, size: 18),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            action.label,
            textAlign: TextAlign.center,
            softWrap: true,
          ),
        ),
      ],
    );

    return switch (action.style) {
      FloraDialogActionStyle.primary => FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: minSize,
            padding: padding,
            shape: shape,
          ),
          onPressed: action.onPressed,
          child: labelChild,
        ),
      FloraDialogActionStyle.destructive => FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colorScheme.error,
            foregroundColor: colorScheme.onError,
            minimumSize: minSize,
            padding: padding,
            shape: shape,
          ),
          onPressed: action.onPressed,
          child: labelChild,
        ),
      FloraDialogActionStyle.secondary => OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor:
                isDark ? FloraColors.paleLilac : FloraColors.deepViolet,
            side: BorderSide(
              color: isDark ? FloraColors.lavender : FloraColors.lavender,
              width: 1.3,
            ),
            minimumSize: minSize,
            padding: padding,
            shape: shape,
          ),
          onPressed: action.onPressed,
          child: labelChild,
        ),
      FloraDialogActionStyle.text => TextButton(
          style: TextButton.styleFrom(
            foregroundColor:
                isDark ? FloraColors.lavender : FloraColors.royalPurple,
            minimumSize: minSize,
            padding: padding,
            shape: shape,
          ),
          onPressed: action.onPressed,
          child: labelChild,
        ),
    };
  }
}

/// Convenience helper for standard confirmation dialogs with stacked actions.
Future<T?> showFloraConfirmDialog<T>(
  BuildContext context, {
  required String title,
  required Widget content,
  required List<FloraDialogAction> actions,
  IconData? icon,
  Color? iconColor,
  double maxWidth = 440,
}) {
  return showDialog<T>(
    context: context,
    builder: (ctx) => FloraDialog(
      title: title,
      icon: icon,
      iconColor: iconColor,
      content: content,
      actions: actions,
      maxWidth: maxWidth,
    ),
  );
}
