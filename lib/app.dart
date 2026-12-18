import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/flora_theme.dart';
import 'features/calendar/calendar_screen.dart';
import 'features/cycle_insights/cycle_insights_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/fertility/ovulation_fertility_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/period_tracking/log_period_screen.dart';
import 'features/pmos/clinical_assessment_screen.dart';
import 'features/pmos/clinical_info_screen.dart';
import 'features/pmos/pmos_screening_screen.dart';
import 'features/pregnancy/contraception_entry_page.dart';
import 'features/pregnancy/intercourse_entry_page.dart';
import 'features/pregnancy/intercourse_tracker_page.dart';
import 'features/pregnancy/pregnancy_assessment_history_page.dart';
import 'features/pregnancy/pregnancy_assessment_page.dart';
import 'features/pregnancy/pregnancy_results_page.dart';
import 'features/pregnancy/pregnancy_test_tracker_page.dart';
import 'features/pregnancy/widgets/pregnancy_widgets.dart';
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
        GoRoute(
          path: '/pmos/clinical-assessment',
          builder: (context, state) => const ClinicalAssessmentScreen(),
        ),
        GoRoute(
          path: '/fertility',
          builder: (context, state) => OvulationFertilityScreen(
            initialDate: state.extra as DateTime?,
          ),
        ),
        ShellRoute(
          builder: (context, state, child) => PregnancyShellScaffold(
            location: state.uri.path,
            child: child,
          ),
          routes: [
            GoRoute(
              path: '/pregnancy',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: PregnancyAssessmentPage(),
              ),
            ),
            GoRoute(
              path: '/pregnancy/intercourse',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: IntercourseTrackerPage(),
              ),
            ),
            GoRoute(
              path: '/pregnancy/results',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: PregnancyResultsPage(),
              ),
            ),
            GoRoute(
              path: '/pregnancy/tests',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: PregnancyTestTrackerPage(),
              ),
            ),
            GoRoute(
              path: '/pregnancy/history',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: PregnancyAssessmentHistoryPage(),
              ),
            ),
          ],
        ),
        GoRoute(
          path: '/pregnancy/intercourse/entry',
          builder: (context, state) => const IntercourseEntryPage(),
        ),
        GoRoute(
          path: '/pregnancy/contraception',
          builder: (context, state) => const ContraceptionEntryPage(),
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
                    final extra = state.extra;
                    DateTime? date;
                    TrackSection? section;
                    if (extra is DateTime) {
                      date = extra;
                    } else if (extra is Map<String, dynamic>) {
                      date = extra['date'] as DateTime?;
                      section = extra['section'] as TrackSection?;
                    }
                    return SymptomMoodScreen(
                      initialDate: date,
                      initialSection: section,
                    );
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
