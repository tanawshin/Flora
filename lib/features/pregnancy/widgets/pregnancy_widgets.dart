import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../pregnancy/pregnancy_assessment_service.dart';
import '../../../pregnancy/pregnancy_theme_config.dart';
import '../../../shared/widgets/flora_bottom_nav_bar.dart';

/// Rounded Sage & Ivory card with crisp light/dark borders and gentle shadow.
class SageCard extends StatelessWidget {
  const SageCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.backgroundColor,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultBg = isDark
        ? PregnancyColors.darkCardBackground
        : PregnancyColors.lightCardBackground;
    final defaultBorder =
        isDark ? PregnancyColors.darkBorder : PregnancyColors.lightBorder;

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
            color: (isDark ? Colors.black : PregnancyColors.lightDarkAccent)
                .withValues(alpha: isDark ? 0.22 : 0.05),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: inner,
    );
  }
}

/// Small, calm botanical olive/sage sprig illustration exclusively for Pregnancy Assessment.
class SageBotanicalIllustration extends StatelessWidget {
  const SageBotanicalIllustration({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isDark
            ? PregnancyColors.darkSecondaryBackground
            : PregnancyColors.lightSecondaryBackground,
        shape: BoxShape.circle,
        border: Border.all(
          color:
              isDark ? PregnancyColors.darkBorder : PregnancyColors.lightBorder,
        ),
      ),
      child: CustomPaint(
        painter: _SageSprigPainter(isDark: isDark),
      ),
    );
  }
}

class _SageSprigPainter extends CustomPainter {
  _SageSprigPainter({required this.isDark});
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final stemColor = isDark
        ? PregnancyColors.darkPrimaryAccent
        : PregnancyColors.lightDarkAccent;
    final leafLight = isDark
        ? PregnancyColors.darkPrimaryAccent.withValues(alpha: 0.72)
        : PregnancyColors.lightPrimaryAccent.withValues(alpha: 0.75);
    final accentGold = isDark
        ? PregnancyColors.darkSecondaryAccent
        : PregnancyColors.lightSecondaryAccent;

    final stemPaint = Paint()
      ..color = stemColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.045
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(size.width * 0.34, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.48,
        size.height * 0.50,
        size.width * 0.64,
        size.height * 0.22,
      );
    canvas.drawPath(path, stemPaint);

    void drawLeaf(Offset center, double angle, double rx, double ry, Color c) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      final leafPaint = Paint()..color = c;
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2),
        leafPaint,
      );
      canvas.restore();
    }

    drawLeaf(
      Offset(size.width * 0.35, size.height * 0.54),
      -math.pi / 4,
      size.width * 0.14,
      size.height * 0.075,
      leafLight,
    );
    drawLeaf(
      Offset(size.width * 0.58, size.height * 0.58),
      math.pi / 5,
      size.width * 0.14,
      size.height * 0.075,
      stemColor,
    );
    drawLeaf(
      Offset(size.width * 0.44, size.height * 0.36),
      -math.pi / 5,
      size.width * 0.125,
      size.height * 0.07,
      stemColor,
    );
    drawLeaf(
      Offset(size.width * 0.66, size.height * 0.38),
      math.pi / 6,
      size.width * 0.115,
      size.height * 0.065,
      leafLight,
    );
    canvas.drawCircle(
      Offset(size.width * 0.64, size.height * 0.22),
      size.width * 0.055,
      Paint()..color = accentGold,
    );
  }

  @override
  bool shouldRepaint(covariant _SageSprigPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

class SageDisclaimerBanner extends StatelessWidget {
  const SageDisclaimerBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SageCard(
      padding: const EdgeInsets.all(14),
      backgroundColor: isDark
          ? PregnancyColors.darkSecondaryBackground
          : PregnancyColors.lightSecondaryBackground,
      borderColor:
          isDark ? PregnancyColors.darkBorder : PregnancyColors.lightBorder,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 19,
            color: isDark
                ? PregnancyColors.darkPrimaryAccent
                : PregnancyColors.lightDarkAccent,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              PregnancyAssessmentService.persistentDisclaimer,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class SageSafetyNoticeBanner extends StatelessWidget {
  const SageSafetyNoticeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SageCard(
      padding: const EdgeInsets.all(14),
      backgroundColor:
          isDark ? PregnancyColors.darkAlertBg : PregnancyColors.lightAlertBg,
      borderColor: isDark
          ? PregnancyColors.darkAlertBorder
          : PregnancyColors.lightAlertBorder,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.health_and_safety_outlined,
            size: 20,
            color: isDark
                ? PregnancyColors.darkAlertText
                : PregnancyColors.lightAlertText,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              PregnancyAssessmentService.urgentSafetyMessage,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? PregnancyColors.darkAlertText
                        : PregnancyColors.lightAlertText,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

enum PregnancyDialogActionStyle { primary, secondary, text, destructive }

class PregnancyDialogAction {
  const PregnancyDialogAction({
    required this.label,
    required this.onPressed,
    this.style = PregnancyDialogActionStyle.secondary,
  });

  final String label;
  final VoidCallback? onPressed;
  final PregnancyDialogActionStyle style;
}

/// Non-overlapping vertical-action dialog themed strictly with Sage & Ivory.
class PregnancyDialog extends StatelessWidget {
  const PregnancyDialog({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
    this.icon,
    this.maxWidth = 440,
  });

  final String title;
  final Widget content;
  final List<PregnancyDialogAction> actions;
  final IconData? icon;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = isDark
        ? PregnancyColors.darkCardBackground
        : PregnancyColors.lightCardBackground;
    final border =
        isDark ? PregnancyColors.darkBorder : PregnancyColors.lightBorder;

    return PregnancyThemeScope(
      child: SafeArea(
        child: Dialog(
          backgroundColor: bg,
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
                              ? PregnancyColors.darkPrimaryAccent
                              : PregnancyColors.lightDarkAccent,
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
                      _PregnancyDialogBtn(action: actions[i]),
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

class _PregnancyDialogBtn extends StatelessWidget {
  const _PregnancyDialogBtn({required this.action});
  final PregnancyDialogAction action;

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
      PregnancyDialogActionStyle.primary => FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: minSize,
            padding: pad,
            shape: shape,
          ),
          onPressed: action.onPressed,
          child: label,
        ),
      PregnancyDialogActionStyle.destructive => FilledButton(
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
      PregnancyDialogActionStyle.secondary => OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: minSize,
            padding: pad,
            shape: shape,
          ),
          onPressed: action.onPressed,
          child: label,
        ),
      PregnancyDialogActionStyle.text => TextButton(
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

class _PregnancyShellScope extends InheritedWidget {
  const _PregnancyShellScope({required super.child});

  static bool isInsideShell(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PregnancyShellScope>() !=
      null;

  @override
  bool updateShouldNotify(covariant _PregnancyShellScope oldWidget) => false;
}

/// Persistent Sage & Ivory shell used by GoRouter's Pregnancy ShellRoute so the
/// sliding pill navbar stays mounted across tab switches and animates smoothly
/// between destinations using [FloraSlidingPillNavBar].
class PregnancyShellScaffold extends StatelessWidget {
  const PregnancyShellScaffold({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  static int indexForLocation(String location) {
    for (var i = PregnancyBottomNavBar.tabs.length - 1; i >= 0; i--) {
      final path = PregnancyBottomNavBar.tabs[i].$1;
      if (location == path || (i > 0 && location.startsWith(path))) {
        return i;
      }
    }
    return 0;
  }

  static String titleForIndex(int index) =>
      PregnancyBottomNavBar.tabs[index].$4;

  @override
  Widget build(BuildContext context) {
    final tabIndex = indexForLocation(location);
    return PregnancyThemeScope(
      child: Builder(
        builder: (themedCtx) => Scaffold(
          appBar: AppBar(
            leading: IconButton(
              tooltip: 'Back to Flora Home',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => themedCtx.go('/home'),
            ),
            title: Text(titleForIndex(tabIndex)),
          ),
          body: _PregnancyShellScope(child: child),
          bottomNavigationBar: PregnancyBottomNavBar(
            selectedIndex: tabIndex,
            onDestinationSelected: (i) =>
                themedCtx.go(PregnancyBottomNavBar.tabs[i].$1),
          ),
        ),
      ),
    );
  }
}

/// Pregnancy Control bottom navbar styled strictly in Sage & Ivory while
/// reusing [FloraSlidingPillNavBar]'s exact sliding-pill animation mechanics.
class PregnancyBottomNavBar extends StatelessWidget {
  const PregnancyBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static const tabs = [
    ('/pregnancy', 'Overview', Icons.spa_outlined, 'Pregnancy Assessment'),
    (
      '/pregnancy/intercourse',
      'Intercourse',
      Icons.event_note_outlined,
      'Intercourse & Contraception',
    ),
    (
      '/pregnancy/results',
      'Results',
      Icons.fact_check_outlined,
      'Pregnancy Results',
    ),
    (
      '/pregnancy/tests',
      'Tests',
      Icons.science_outlined,
      'Pregnancy Test Tracker',
    ),
    (
      '/pregnancy/history',
      'History',
      Icons.history_rounded,
      'Assessment History & Privacy',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barBg = isDark
        ? PregnancyColors.darkSecondaryBackground
        : PregnancyColors.lightSecondaryBackground;
    final borderColor =
        isDark ? PregnancyColors.darkBorder : PregnancyColors.lightBorder;
    final activeBg = isDark
        ? PregnancyColors.darkPrimaryAccent
        : PregnancyColors.lightDarkAccent;
    final activeFg = isDark ? PregnancyColors.darkBackground : Colors.white;
    final activeLabel = isDark
        ? PregnancyColors.darkPrimaryText
        : PregnancyColors.lightPrimaryText;
    final inactiveFg = isDark
        ? PregnancyColors.darkSecondaryText
        : PregnancyColors.lightSecondaryText;

    return FloraSlidingPillNavBar(
      destinations: tabs
          .map(
            (t) => FloraNavDestination(
              label: t.$2,
              icon: t.$3,
              selectedIcon: t.$3,
            ),
          )
          .toList(),
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      backgroundColor: barBg,
      capsuleColor: activeBg,
      activeIconColor: activeFg,
      activeLabelColor: activeLabel,
      inactiveColor: inactiveFg,
      border: Border(top: BorderSide(color: borderColor)),
      leftSafeArea: true,
      rightSafeArea: true,
    );
  }
}

/// Shared independent shell/scaffold for the top-level Pregnancy Assessment pages.
/// Delegates to [PregnancyShellScaffold] when hosted inside the GoRouter shell,
/// or renders standalone with [PregnancyBottomNavBar] if mounted directly.
class PregnancyModuleScaffold extends StatelessWidget {
  const PregnancyModuleScaffold({
    super.key,
    required this.title,
    required this.currentTabIndex,
    required this.body,
    this.floatingActionButton,
  });

  final String title;
  final int currentTabIndex;
  final Widget body;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    if (_PregnancyShellScope.isInsideShell(context)) {
      return body;
    }

    return PregnancyThemeScope(
      child: Builder(
        builder: (themedCtx) => Scaffold(
          appBar: AppBar(
            leading: IconButton(
              tooltip: 'Back to Flora Home',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => themedCtx.go('/home'),
            ),
            title: Text(title),
          ),
          body: body,
          floatingActionButton: floatingActionButton,
          bottomNavigationBar: PregnancyBottomNavBar(
            selectedIndex: currentTabIndex,
            onDestinationSelected: (i) =>
                themedCtx.go(PregnancyBottomNavBar.tabs[i].$1),
          ),
        ),
      ),
    );
  }
}

/// Shows a Sage & Ivory themed DatePicker from anywhere inside Pregnancy Assessment.
Future<DateTime?> showPregnancyDatePicker(
  BuildContext context, {
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) {
  final theme = PregnancyThemeConfig.themeFor(Theme.of(context).brightness);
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
