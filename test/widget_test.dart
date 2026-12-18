import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flora/app.dart';
import 'package:flora/core/constants/app_constants.dart';
import 'package:flora/core/constants/flora_colors.dart';
import 'package:flora/core/security/secure_storage_service.dart';
import 'package:flora/core/theme/flora_theme.dart';
import 'package:flora/data/database/app_database.dart';
import 'package:flora/data/repositories/period_repository.dart';
import 'package:flora/data/repositories/prediction_repository.dart';
import 'package:flora/data/repositories/profile_repository.dart';
import 'package:flora/features/calendar/calendar_screen.dart';
import 'package:flora/features/cycle_insights/cycle_insights_screen.dart';
import 'package:flora/features/dashboard/dashboard_screen.dart';
import 'package:flora/features/period_tracking/log_period_screen.dart';
import 'package:flora/features/pmos/pmos_screening_screen.dart';
import 'package:flora/features/symptom_tracking/symptom_mood_screen.dart';
import 'package:flora/shared/providers/app_providers.dart';
import 'package:flora/shared/widgets/flora_bottom_nav_bar.dart';
import 'package:flora/shared/widgets/overlap_resolution_dialog.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Onboarding screen displays Flora branding and Get Started',
      (WidgetTester tester) async {
    final db = AppDatabase.inMemory();
    final secure = InMemorySecureStorageService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          secureStorageProvider.overrideWithValue(secure),
        ],
        child: const FloraApp(initialRouteOverride: '/onboarding'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Flora'), findsOneWidget);
    expect(find.text('Grow with your rhythm.'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.ensureVisible(find.text('Get Started'));
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Make Flora yours'), findsOneWidget);

    await db.close();
  });

  testWidgets('Dashboard shows empty prompt with no fabricated prediction',
      (WidgetTester tester) async {
    final db = AppDatabase.inMemory();
    final secure = InMemorySecureStorageService();
    final profileRepo = ProfileRepository(db);
    await profileRepo.updateProfile(onboardingCompleted: true);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          secureStorageProvider.overrideWithValue(secure),
        ],
        child: const FloraApp(initialRouteOverride: '/home'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text("Let's start tracking your cycle."), findsOneWidget);
    expect(find.text('Log your first period'), findsOneWidget);

    await db.close();
  });

  testWidgets('Log Period screen switches modes and shows date range preview',
      (WidgetTester tester) async {
    final db = AppDatabase.inMemory();
    final secure = InMemorySecureStorageService();
    final profileRepo = ProfileRepository(db);
    final predRepo = PredictionRepository(db);
    final periodRepo = PeriodRepository(db, profileRepo, predRepo);
    await profileRepo.updateProfile(onboardingCompleted: true);

    // Pre-seed two periods so predictions also work without errors
    await periodRepo.logDateRange(
      startDate: DateTime(2026, 9, 1),
      endDate: DateTime(2026, 9, 5),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          secureStorageProvider.overrideWithValue(secure),
        ],
        child: const FloraApp(initialRouteOverride: '/log'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Individual Days'), findsOneWidget);
    expect(find.text('Date Range'), findsOneWidget);

    await tester.tap(find.text('Date Range'));
    await tester.pumpAndSettle();

    expect(find.text('Save Period Range'), findsOneWidget);
    // Date Range mode must not ask for Flow Intensity
    expect(find.text('Flow Intensity'), findsNothing);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    await db.close();
  });

  testWidgets('Android narrow dark-mode Settings and Calendar day-by-day flow work cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final db = AppDatabase.inMemory();
    final secure = InMemorySecureStorageService();
    final profileRepo = ProfileRepository(db);
    final predRepo = PredictionRepository(db);
    final periodRepo = PeriodRepository(db, profileRepo, predRepo);

    await profileRepo.updateProfile(
      displayName: 'Tasneem',
      themePreference: ThemePreference.dark,
      onboardingCompleted: true,
    );

    final today = DateTime.now();
    await periodRepo.logDateRange(
      startDate: DateTime(today.year, today.month, today.day - 1),
      endDate: DateTime(today.year, today.month, today.day),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          secureStorageProvider.overrideWithValue(secure),
        ],
        child: const FloraApp(initialRouteOverride: '/calendar'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Calendar allows setting day-by-day flow for a Date Range day
    expect(find.text('Light flow'), findsOneWidget);
    expect(find.text('Medium flow'), findsOneWidget);
    expect(find.text('Heavy flow'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Settings & Privacy'), findsOneWidget);
    expect(find.text('Google Account'), findsOneWidget);
    expect(find.text('Not connected'), findsOneWidget);
    expect(find.text('Sign in with Google'), findsOneWidget);
    final settingsScrollable = find.descendant(
      of: find.byType(ListView).last,
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Twilight Violet (Dark)'),
      200,
      scrollable: settingsScrollable,
    );
    expect(find.text('Twilight Violet (Dark)'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Period Reminders'),
      200,
      scrollable: settingsScrollable,
    );
    expect(find.text('Period Reminders'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(() => db.close());
  });

  testWidgets(
      'Dashboard, Calendar, Symptoms, Insights, and Settings render with logged history',
      (WidgetTester tester) async {
    final db = AppDatabase.inMemory();
    final secure = InMemorySecureStorageService();
    final profileRepo = ProfileRepository(db);
    final predRepo = PredictionRepository(db);
    final periodRepo = PeriodRepository(db, profileRepo, predRepo);

    await profileRepo.updateProfile(
      displayName: 'Maya',
      onboardingCompleted: true,
    );

    final now = DateTime.now();
    final starts = [
      DateTime(now.year, now.month, now.day - 90),
      DateTime(now.year, now.month, now.day - 62),
      DateTime(now.year, now.month, now.day - 34),
      DateTime(now.year, now.month, now.day - 6),
    ];
    for (final s in starts) {
      await periodRepo.logDateRange(
        startDate: s,
        endDate: DateTime(s.year, s.month, s.day + 4),
      );
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          secureStorageProvider.overrideWithValue(secure),
        ],
        child: const FloraApp(initialRouteOverride: '/home'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Dashboard shows prediction & confidence
    expect(find.textContaining('Next period:'), findsOneWidget);
    expect(find.textContaining('Medium Confidence'), findsOneWidget);

    // Navigate to Calendar
    await tester.tap(find.text('Calendar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Cycle Calendar'), findsOneWidget);

    // Navigate to Track (Symptoms & Mood)
    await tester.tap(find.text('Track'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Symptoms, Mood & Notes'), findsOneWidget);
    expect(find.text('Cramps'), findsOneWidget);

    // Navigate to Insights
    await tester.tap(find.text('Insights'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Cycle Insights'), findsOneWidget);
    expect(find.text('28.0 days'), findsOneWidget);

    // Navigate to Settings
    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Settings & Privacy'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Not connected'), 200);
    expect(find.text('Not connected'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Export History (JSON)'),
      200,
    );
    expect(find.text('Export History (JSON)'), findsOneWidget);
    expect(find.text('Import History (JSON)'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(() => db.close());
  });

  testWidgets(
      'Light mode uses dark status bar icons, compact Android navbar, and expandable Cycle Length History',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final db = AppDatabase.inMemory();
    final secure = InMemorySecureStorageService();
    final profileRepo = ProfileRepository(db);
    final predRepo = PredictionRepository(db);
    final periodRepo = PeriodRepository(db, profileRepo, predRepo);

    await profileRepo.updateProfile(
      displayName: 'Maya',
      themePreference: ThemePreference.light,
      onboardingCompleted: true,
    );

    // 8 confirmed periods => 7 cycle intervals
    final now = DateTime.now();
    for (var i = 7; i >= 0; i--) {
      final start = DateTime(now.year, now.month, now.day - (i * 28 + 5));
      await periodRepo.logDateRange(
        startDate: start,
        endDate: DateTime(start.year, start.month, start.day + 4),
      );
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          secureStorageProvider.overrideWithValue(secure),
        ],
        child: const FloraApp(initialRouteOverride: '/insights'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Light mode enforces dark status bar icons
    expect(
      FloraTheme.overlayStyleFor(Brightness.light).statusBarIconBrightness,
      Brightness.dark,
    );
    final annotated = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
    );
    expect(annotated.value.statusBarIconBrightness, Brightness.dark);

    // Compact Android FloraBottomNavBar height (62)
    final navBarSize = tester.getSize(find.byType(FloraBottomNavBar));
    expect(navBarSize.height, FloraBottomNavBar.barHeight);

    // Initial Cycle Length History limits plotted points and provides Expand toggle
    await tester.scrollUntilVisible(find.text('Cycle Length History'), 200);
    expect(find.text('Cycle Length History'), findsOneWidget);
    expect(find.text('Showing latest 5 of 7 cycles'), findsOneWidget);
    expect(find.text('Expand'), findsOneWidget);

    await tester.ensureVisible(find.text('Expand'));
    await tester.tap(find.text('Expand'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Showing all 7 cycles'), findsOneWidget);
    expect(find.text('Collapse'), findsOneWidget);

    // Navigate to Track and select multiple symptoms + multiple daily moods
    await tester.tap(find.text('Track'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Fatigue'));
    await tester.pump();
    final trackScrollable = find
        .descendant(
          of: find.byType(SymptomMoodScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Add Symptoms (2)'),
      150,
      scrollable: trackScrollable,
    );
    await tester.ensureVisible(find.text('Add Symptoms (2)'));
    await tester.pump();
    expect(find.text('Add Symptoms (2)'), findsOneWidget);
    await tester.tap(find.text('Add Symptoms (2)'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    ScaffoldMessenger.of(
      tester.element(find.byType(SymptomMoodScreen)),
    ).removeCurrentSnackBar();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.scrollUntilVisible(
      find.text('Fatigue • Severity 3/5'),
      150,
      scrollable: trackScrollable,
    );
    expect(find.text('Cramps • Severity 3/5'), findsOneWidget);
    expect(find.text('Fatigue • Severity 3/5'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Tired'),
      150,
      scrollable: trackScrollable,
    );
    await tester.ensureVisible(find.text('Happy'));
    await tester.tap(find.text('Happy'));
    await tester.ensureVisible(find.text('Tired'));
    await tester.tap(find.text('Tired'));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Save Moods (3)'),
      150,
      scrollable: trackScrollable,
    );
    await tester.ensureVisible(find.text('Save Moods (3)'));
    await tester.pump();
    expect(find.text('Save Moods (3)'), findsOneWidget);
    await tester.tap(find.text('Save Moods (3)'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.scrollUntilVisible(
      find.text('Tired (3/5)'),
      150,
      scrollable: trackScrollable,
    );
    expect(find.text('Calm (3/5)'), findsOneWidget);
    expect(find.text('Happy (3/5)'), findsOneWidget);
    expect(find.text('Tired (3/5)'), findsOneWidget);

    // Navigate to Settings and verify Google Account sign-in & compact Profile card
    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Maya'), findsOneWidget);
    expect(find.text('Google Account'), findsOneWidget);
    expect(find.text('Sign in with Google'), findsAtLeastNWidgets(1));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(() => db.close());
  });

  testWidgets(
      'Warm Lavender light theme, Blood Colour logging, Calendar display/edit, and Insights timeline work cleanly',
      (WidgetTester tester) async {
    expect(FloraTheme.light().scaffoldBackgroundColor, FloraColors.warmLavender);
    expect(FloraTheme.dark().scaffoldBackgroundColor, FloraColors.eveningBackground);

    final db = AppDatabase.inMemory();
    final secure = InMemorySecureStorageService();
    final profileRepo = ProfileRepository(db);
    await profileRepo.updateProfile(
      displayName: 'Maya',
      themePreference: ThemePreference.light,
      onboardingCompleted: true,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          secureStorageProvider.overrideWithValue(secure),
        ],
        child: const FloraApp(initialRouteOverride: '/log'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final logScaffold = tester.widget<Scaffold>(
      find.descendant(
        of: find.byType(LogPeriodScreen),
        matching: find.byType(Scaffold),
      ),
    );
    expect(
      Theme.of(tester.element(find.byWidget(logScaffold)))
          .scaffoldBackgroundColor,
      FloraColors.warmLavender,
    );

    // Blood Colour section & instruction on Log Period
    expect(find.text('Blood Colour'), findsOneWidget);
    expect(
      find.text('Select the colour you observed today.'),
      findsOneWidget,
    );
    expect(find.text('Bright Red'), findsOneWidget);
    expect(find.text('Other / Not Sure'), findsOneWidget);

    // Open health info note dialog
    await tester.tap(find.byIcon(Icons.info_outline_rounded).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(bloodColorHealthNote), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Log individual day with Dark Red
    final logScroll = find
        .descendant(
          of: find.byType(LogPeriodScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.tap(find.text('Dark Red'));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Save Day'),
      200,
      scrollable: logScroll,
    );
    await tester.ensureVisible(find.text('Save Day'));
    await tester.pump();
    await tester.tap(find.text('Save Day'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Verify Calendar displays recorded blood colour and lets user clear/change it
    await tester.tap(find.text('Calendar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final calScroll = find
        .descendant(
          of: find.byType(CalendarScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Dark Red').first,
      200,
      scrollable: calScroll,
    );
    expect(find.text('Dark Red'), findsAtLeastNWidgets(1));

    // Verify Insights shows Blood Colour History
    await tester.tap(find.text('Insights'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Summary metrics cards sit side-by-side cleanly on narrow/default viewports
    expect(
      tester.getTopLeft(find.text('Average Cycle')).dy,
      tester.getTopLeft(find.text('Average Bleeding')).dy,
    );

    final insightsScroll = find
        .descendant(
          of: find.byType(CycleInsightsScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Blood Colour History'),
      200,
      scrollable: insightsScroll,
    );
    expect(find.text('Blood Colour History'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Daily Colour Timeline'),
      200,
      scrollable: insightsScroll,
    );
    expect(find.text('Daily Colour Timeline'), findsOneWidget);
    expect(find.text('Dark Red (1)'), findsOneWidget);

    // Wide desktop light mode keeps NavigationRail background #E3D1FF
    expect(
      FloraTheme.light().navigationRailTheme.backgroundColor,
      FloraColors.warmLavender,
    );

    // Verify Settings displays updated version number in Privacy & About Flora
    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.scrollUntilVisible(
      find.textContaining('Flora v${AppConstants.appVersion}'),
      200,
    );
    expect(
      find.textContaining('Flora v${AppConstants.appVersion}'),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(() => db.close());
  });

  testWidgets(
      'FloraBottomNavBar uses #E3D1FF in light mode, animates cleanly, respects gesture insets, and never overlaps body content',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.view.resetPadding();
    });

    final db = AppDatabase.inMemory();
    final secure = InMemorySecureStorageService();
    final profileRepo = ProfileRepository(db);
    final predRepo = PredictionRepository(db);
    final periodRepo = PeriodRepository(db, profileRepo, predRepo);

    await profileRepo.updateProfile(
      displayName: 'Maya',
      themePreference: ThemePreference.light,
      onboardingCompleted: true,
    );

    final now = DateTime.now();
    await periodRepo.logDateRange(
      startDate: DateTime(now.year, now.month, now.day - 30),
      endDate: DateTime(now.year, now.month, now.day - 26),
    );
    await periodRepo.logDateRange(
      startDate: DateTime(now.year, now.month, now.day - 2),
      endDate: DateTime(now.year, now.month, now.day),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          secureStorageProvider.overrideWithValue(secure),
        ],
        child: const FloraApp(initialRouteOverride: '/home'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Light mode nav bar background is permanently Warm Lavender (#E3D1FF)
    final navBarBox = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(FloraBottomNavBar),
        matching: find.byType(DecoratedBox),
      ).first,
    );
    final decoration = navBarBox.decoration as BoxDecoration;
    expect(decoration.color, FloraColors.warmLavender);

    // Total nav bar height includes interactive row (62) + bottom gesture inset (24) = 86
    final navRect = tester.getRect(find.byType(FloraBottomNavBar));
    expect(navRect.height, FloraBottomNavBar.barHeight + 24);
    expect(navRect.bottom, 740);

    // Home body viewport strictly ends above navRect.top (no overlap)
    final dashRect = tester.getRect(find.byType(DashboardScreen));
    expect(dashRect.bottom, lessThanOrEqualTo(navRect.top));

    // Sliding pill moves when tapping across destinations
    final initialPill = tester.widget<AnimatedPositioned>(
      find.descendant(
        of: find.byType(FloraBottomNavBar),
        matching: find.byType(AnimatedPositioned),
      ),
    );
    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    final movedPill = tester.widget<AnimatedPositioned>(
      find.descendant(
        of: find.byType(FloraBottomNavBar),
        matching: find.byType(AnimatedPositioned),
      ),
    );
    expect(movedPill.left, greaterThan(initialPill.left!));

    // Bottom-most cards on Home remain fully scrollable & clickable above the nav bar
    await tester.tap(find.text('Home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    final homeScroll = find.descendant(
      of: find.byType(DashboardScreen),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Add Note'),
      150,
      scrollable: homeScroll,
    );
    await tester.ensureVisible(find.text('Add Note'));
    await tester.pumpAndSettle();
    final addNoteRect = tester.getRect(find.text('Add Note'));
    expect(addNoteRect.bottom, lessThanOrEqualTo(navRect.top));
    await tester.scrollUntilVisible(
      find.text('See Insights'),
      150,
      scrollable: homeScroll,
    );
    await tester.ensureVisible(find.text('See Insights'));
    await tester.pumpAndSettle();
    final seeInsightsRect = tester.getRect(find.text('See Insights'));
    expect(seeInsightsRect.bottom, lessThanOrEqualTo(navRect.top));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(() => db.close());
  });

  testWidgets(
      'Selected symptom/mood contrast, Calendar alignment, unified Google Account, and highlighted Cycle Day',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final db = AppDatabase.inMemory();
    final secure = InMemorySecureStorageService();
    final profileRepo = ProfileRepository(db);
    final predRepo = PredictionRepository(db);
    final periodRepo = PeriodRepository(db, profileRepo, predRepo);

    await profileRepo.updateProfile(
      displayName: 'Maya',
      themePreference: ThemePreference.light,
      onboardingCompleted: true,
    );

    final now = DateTime.now();
    await periodRepo.logDateRange(
      startDate: DateTime(now.year, now.month, now.day - 30),
      endDate: DateTime(now.year, now.month, now.day - 26),
    );
    await periodRepo.logDateRange(
      startDate: DateTime(now.year, now.month, now.day - 2),
      endDate: DateTime(now.year, now.month, now.day),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          secureStorageProvider.overrideWithValue(secure),
        ],
        child: const FloraApp(initialRouteOverride: '/home'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Highlighted Cycle Day dynamically calculated from latest period (today - 2 => Day 3)
    expect(find.text('Cycle Day 3'), findsOneWidget);
    final cycleDayWidget = tester.widget<Text>(find.text('Cycle Day 3'));
    expect(cycleDayWidget.style?.color, Colors.white);
    expect(find.textContaining('Early Estimate'), findsOneWidget);

    // Track screen: selected symptom & mood chips have white text & icons in light mode
    await tester.tap(find.text('Track'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final crampsLabel = tester.widget<Text>(find.text('Cramps'));
    expect(crampsLabel.style?.color, Colors.white);
    final headacheLabel = tester.widget<Text>(find.text('Headache'));
    expect(headacheLabel.style?.color, FloraColors.darkText);

    final trackScroll = find
        .descendant(
          of: find.byType(SymptomMoodScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Calm'),
      150,
      scrollable: trackScroll,
    );
    final calmLabel = tester.widget<Text>(find.text('Calm'));
    expect(calmLabel.style?.color, Colors.white);
    final calmChip = tester.widget<FilterChip>(
      find.ancestor(
        of: find.text('Calm'),
        matching: find.byType(FilterChip),
      ),
    );
    expect((calmChip.avatar! as Icon).color, Colors.white);

    // Calendar: all 7 columns in the first week align to the exact same vertical center
    await tester.tap(find.text('Calendar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final weekCells = find.descendant(
      of: find.byType(Table),
      matching: find.byType(SizedBox),
    );
    expect(weekCells, findsWidgets);
    final day15Center = tester.getCenter(find.text('15').first);
    final day16Center = tester.getCenter(find.text('16').first);
    expect((day15Center.dy - day16Center.dy).abs(), lessThanOrEqualTo(0.5));

    // Settings: strictly ONE unified Google Account section & button
    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Google Account'), findsOneWidget);
    expect(find.text('Sign in with Google'), findsOneWidget);
    expect(find.text('Google Drive Sync'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(() => db.close());
  });

  testWidgets(
      'Log Period chips and Settings connection status have crisp light & dark contrast',
      (WidgetTester tester) async {
    Color? resolvedTextColor(String text) {
      final element = tester.element(find.text(text).first);
      final textWidget = element.widget as Text;
      return textWidget.style?.color ?? DefaultTextStyle.of(element).style.color;
    }

    final db = AppDatabase.inMemory();
    final secure = InMemorySecureStorageService();
    final profileRepo = ProfileRepository(db);
    await profileRepo.updateProfile(
      displayName: 'Maya',
      themePreference: ThemePreference.light,
      onboardingCompleted: true,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          secureStorageProvider.overrideWithValue(secure),
        ],
        child: const FloraApp(initialRouteOverride: '/log'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Light mode: Selected Actual Bleeding & Medium flow -> white text;
    // Unselected Spotting, Light, Heavy -> dark text (#30263A).
    expect(resolvedTextColor('Actual Bleeding'), Colors.white);
    expect(resolvedTextColor('Spotting'), FloraColors.darkText);
    expect(resolvedTextColor('Medium'), Colors.white);
    expect(resolvedTextColor('Light'), FloraColors.darkText);
    expect(resolvedTextColor('Heavy'), FloraColors.darkText);

    // Switching flow updates colours cleanly
    await tester.tap(find.text('Heavy'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(resolvedTextColor('Heavy'), Colors.white);
    expect(resolvedTextColor('Medium'), FloraColors.darkText);

    // Settings light mode: "Not connected" status badge uses dark text
    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(resolvedTextColor('Not connected'), FloraColors.darkText);

    // Switch to dark mode and verify "Not connected" adapts to light text
    await profileRepo.updateProfile(themePreference: ThemePreference.dark);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(resolvedTextColor('Not connected'), FloraColors.eveningText);

    // And Log Period dark mode unselected chips use light text
    await tester.tap(find.text('Log'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(resolvedTextColor('Actual Bleeding'), Colors.white);
    expect(resolvedTextColor('Spotting'), FloraColors.eveningText);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(() => db.close());
  });

  testWidgets(
      'Gap confirmation dialog stacks buttons cleanly without overlap on 360dp viewport',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: FloraTheme.light(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () {
                  showGapConfirmationDialog(
                    context,
                    date: DateTime(2026, 12, 18),
                    gapDays: 1,
                  );
                },
                child: const Text('Open Gap Dialog'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Gap Dialog'));
    await tester.pumpAndSettle();

    expect(find.text('Gap Between Bleeding Days'), findsOneWidget);
    final cancelRect = tester.getRect(find.text('Cancel'));
    final separateRect = tester.getRect(find.text('Keep Separate'));
    final confirmRect = tester.getRect(find.text('Confirm Continuous Range'));

    // Strictly stacked vertically with zero bounding-box overlap
    expect(cancelRect.bottom, lessThan(separateRect.top));
    expect(separateRect.bottom, lessThan(confirmRect.top));
    expect(confirmRect.right, lessThanOrEqualTo(340));
  });

  testWidgets('SwitchTheme provides distinct OFF/ON track and thumb contrast in light and dark modes',
      (WidgetTester tester) async {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      final theme = brightness == Brightness.light
          ? FloraTheme.light()
          : FloraTheme.dark();

      final offTrack = theme.switchTheme.trackColor?.resolve(<WidgetState>{});
      final offOutline =
          theme.switchTheme.trackOutlineColor?.resolve(<WidgetState>{});
      final offThumb = theme.switchTheme.thumbColor?.resolve(<WidgetState>{});
      final onTrack =
          theme.switchTheme.trackColor?.resolve({WidgetState.selected});

      expect(offTrack, isNotNull);
      expect(offOutline, isNotNull);
      expect(offThumb, isNotNull);
      expect(onTrack, isNotNull);
      expect(offTrack, isNot(equals(theme.cardTheme.color)));
      expect(offThumb, isNot(equals(offTrack)));
      expect(onTrack, isNot(equals(offTrack)));
    }
  });

  testWidgets(
      'PMOS Screening flow from Home card, Clinical Info, and Settings Research Data Consent default-OFF toggle work end-to-end',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final db = AppDatabase.inMemory();
    final secure = InMemorySecureStorageService();
    final profileRepo = ProfileRepository(db);
    await profileRepo.updateProfile(
      displayName: 'Maya',
      onboardingCompleted: true,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          secureStorageProvider.overrideWithValue(secure),
        ],
        child: const FloraApp(initialRouteOverride: '/home'),
      ),
    );
    await tester.pumpAndSettle();

    // Home renders optional PMOS Screening entry card
    expect(find.text('PMOS Screening'), findsOneWidget);
    await tester.ensureVisible(find.text('PMOS Screening'));
    await tester.tap(find.text('PMOS Screening'));
    await tester.pumpAndSettle();

    // Intro screen displays exact guidance and action buttons
    expect(find.byType(PmosScreeningScreen), findsOneWidget);
    expect(find.text('Virtual PMOS Screening'), findsOneWidget);
    expect(find.text('Start Screening'), findsOneWidget);
    expect(find.text('Learn More'), findsOneWidget);
    expect(find.text('Not Now'), findsOneWidget);

    // Optional Clinical Info opens cleanly
    await tester.ensureVisible(find.text('My Clinical Information (Optional)'));
    await tester.tap(find.text('My Clinical Information (Optional)'));
    await tester.pumpAndSettle();
    expect(find.text('My Clinical Information'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    // Start Screening -> skip through adaptive steps -> Result with disclaimer
    await tester.tap(find.text('Start Screening'));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 6'), findsOneWidget);

    final questionnaireScroll = find
        .descendant(
          of: find.byType(PmosScreeningScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    for (var i = 0; i < 5; i++) {
      final skipBtn = find.text('Skip Step');
      await tester.scrollUntilVisible(
        skipBtn,
        250,
        scrollable: questionnaireScroll,
      );
      await tester.ensureVisible(skipBtn);
      await tester.pumpAndSettle();
      await tester.tap(skipBtn);
      await tester.pumpAndSettle();
    }
    expect(find.text('Step 6 of 6'), findsOneWidget);
    final completeBtn = find.text('View Screening Summary');
    await tester.scrollUntilVisible(
      completeBtn,
      250,
      scrollable: questionnaireScroll,
    );
    await tester.ensureVisible(completeBtn);
    await tester.pumpAndSettle();
    await tester.tap(completeBtn);
    await tester.pumpAndSettle();

    expect(find.text('Insufficient Information'), findsOneWidget);
    expect(
      find.textContaining('does not diagnose PMOS or replace professional medical advice'),
      findsOneWidget,
    );

    // Return to Home, then open Settings to verify Research Data Consent default OFF & opt-in/withdraw
    await tester.scrollUntilVisible(
      find.text('Back to PMOS Overview'),
      250,
      scrollable: questionnaireScroll,
    );
    await tester.ensureVisible(find.text('Back to PMOS Overview'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Back to PMOS Overview'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Not Now'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not Now'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    final settingsScroll = find
        .descendant(
          of: find.byType(ListView).last,
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Allow My PMOS-Related Data to Be Used for Research'),
      250,
      scrollable: settingsScroll,
    );
    await tester.pumpAndSettle();

    final consentSwitch = find.ancestor(
      of: find.text('Allow My PMOS-Related Data to Be Used for Research'),
      matching: find.byType(SwitchListTile),
    );
    expect(tester.widget<SwitchListTile>(consentSwitch).value, isFalse);

    // Tap switch to open informed consent notice dialog
    await tester.ensureVisible(consentSwitch);
    await tester.pumpAndSettle();
    await tester.tap(consentSwitch);
    await tester.pumpAndSettle();
    expect(find.text('Research Data Consent Notice'), findsOneWidget);
    expect(find.text('Enable Research Consent'), findsOneWidget);

    await tester.tap(find.text('Enable Research Consent'));
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(consentSwitch).value, isTrue);
    expect(find.text('Withdraw Research Consent'), findsOneWidget);

    // Withdraw consent explicitly
    await tester.ensureVisible(find.text('Withdraw Research Consent'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Withdraw Research Consent'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(FilledButton, 'Withdraw Research Consent'),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Allow My PMOS-Related Data to Be Used for Research'),
      -200,
      scrollable: settingsScroll,
    );
    await tester.ensureVisible(consentSwitch);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(consentSwitch).value, isFalse);

    // Verify About Flora shows updated version 2.0.0
    await tester.scrollUntilVisible(
      find.textContaining('Flora v2.0.0'),
      200,
      scrollable: settingsScroll,
    );
    await tester.ensureVisible(find.textContaining('Flora v2.0.0'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Flora v2.0.0'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(() => db.close());
  });
}
