import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/flora_theme.dart';
import 'features/calendar/calendar_screen.dart';
import 'features/cycle_insights/cycle_insights_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/period_tracking/log_period_screen.dart';
import 'features/pmos/clinical_info_screen.dart';
import 'features/pmos/pmos_screening_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/symptom_tracking/symptom_mood_screen.dart';
import 'shared/providers/app_providers.dart';
import 'shared/widgets/flora_botanical_art.dart';
import 'shared/widgets/flora_scaffold.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

class FloraApp extends ConsumerStatefulWidget {
  const FloraApp({super.key, this.initialRouteOverride});

  final String? initialRouteOverride;

  @override
  ConsumerState<FloraApp> createState() => _FloraAppState();
}

class _FloraAppState extends ConsumerState<FloraApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: widget.initialRouteOverride ?? '/boot',
      routes: [
        GoRoute(
          path: '/boot',
          builder: (context, state) => const _BootRouterScreen(),
        ),
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: '/pmos',
          builder: (context, state) => const PmosScreeningScreen(),
        ),
        GoRoute(
          path: '/pmos/clinical',
          builder: (context, state) => const ClinicalInfoScreen(),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return FloraScaffold(navigationShell: navigationShell);
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/home',
                  builder: (context, state) => const DashboardScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/calendar',
                  builder: (context, state) => const CalendarScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/log',
                  builder: (context, state) {
                    final extra = state.extra as Map<String, dynamic>?;
                    return LogPeriodScreen(
                      initialDate: extra?['date'] as DateTime?,
                      initialMode: extra?['mode'] as EntryMethod?,
                    );
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/track',
                  builder: (context, state) {
                    final date = state.extra as DateTime?;
                    return SymptomMoodScreen(initialDate: date);
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/insights',
                  builder: (context, state) => const CycleInsightsScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/settings',
                  builder: (context, state) => const SettingsScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themePref = ref.watch(themePreferenceProvider);
    final themeMode = switch (themePref) {
      ThemePreference.light => ThemeMode.light,
      ThemePreference.dark => ThemeMode.dark,
      ThemePreference.system => ThemeMode.system,
    };

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: FloraTheme.light(),
      darkTheme: FloraTheme.dark(),
      themeMode: themeMode,
      routerConfig: _router,
      builder: (context, child) {
        final brightness = Theme.of(context).brightness;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: FloraTheme.overlayStyleFor(brightness),
          sized: false,
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}

class _BootRouterScreen extends ConsumerStatefulWidget {
  const _BootRouterScreen();

  @override
  ConsumerState<_BootRouterScreen> createState() => _BootRouterScreenState();
}

class _BootRouterScreenState extends ConsumerState<_BootRouterScreen> {
  @override
  void initState() {
    super.initState();
    _resolveRoute();
  }

  Future<void> _resolveRoute() async {
    final profileRepo = ref.read(profileRepositoryProvider);
    final profile = await profileRepo.ensureProfile();
    await profileRepo.ensureSyncMetadata();
    await ref.read(predictionRepositoryProvider).recalculateAndSave(
          persistHistory: false,
        );
    if (!mounted) return;
    if (profile.onboardingCompleted) {
      context.go('/home');
    } else {
      context.go('/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: FloraBotanicalLogo(size: 72),
      ),
    );
  }
}
