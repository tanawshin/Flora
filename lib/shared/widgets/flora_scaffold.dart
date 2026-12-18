import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/flora_colors.dart';
import 'flora_botanical_art.dart';
import 'flora_bottom_nav_bar.dart';

/// Responsive shell providing bottom NavigationBar on compact viewports (Android)
/// and a NavigationRail on wider viewports (Windows Desktop / tablets).
class FloraScaffold extends StatelessWidget {
  const FloraScaffold({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  static const List<FloraNavDestination> _destinations = [
    FloraNavDestination(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    FloraNavDestination(
      label: 'Calendar',
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month_rounded,
    ),
    FloraNavDestination(
      label: 'Log',
      icon: Icons.water_drop_outlined,
      selectedIcon: Icons.water_drop_rounded,
    ),
    FloraNavDestination(
      label: 'Track',
      icon: Icons.spa_outlined,
      selectedIcon: Icons.spa_rounded,
    ),
    FloraNavDestination(
      label: 'Insights',
      icon: Icons.auto_graph_outlined,
      selectedIcon: Icons.auto_graph_rounded,
    ),
    FloraNavDestination(
      label: 'Settings',
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings_rounded,
    ),
  ];

  void _onSelect(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= 820;

    if (useRail) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              extended: width >= 1100,
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onSelect,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
                child: width >= 1100
                    ? Row(
                        children: [
                          const FloraBotanicalLogo(size: 34, showBadge: false),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppConstants.appName,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      color: Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? FloraColors.paleLilac
                                          : FloraColors.deepViolet,
                                    ),
                              ),
                              Text(
                                AppConstants.tagline,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      )
                    : const FloraBotanicalLogo(size: 36, showBadge: false),
              ),
              destinations: _destinations
                  .map(
                    (d) => NavigationRailDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.selectedIcon),
                      label: Text(d.label),
                    ),
                  )
                  .toList(),
            ),
            VerticalDivider(
              width: 1,
              color: Theme.of(context).brightness == Brightness.dark
                  ? FloraColors.eveningBorder
                  : FloraColors.lavender.withValues(alpha: 0.45),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: navigationShell,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      extendBody: false,
      body: navigationShell,
      bottomNavigationBar: FloraBottomNavBar(
        destinations: _destinations,
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onSelect,
      ),
    );
  }
}
