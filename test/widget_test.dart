import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flora/app.dart';
import 'package:flora/core/constants/app_constants.dart';
import 'package:flora/core/security/secure_storage_service.dart';
import 'package:flora/data/database/app_database.dart';
import 'package:flora/data/repositories/period_repository.dart';
import 'package:flora/data/repositories/prediction_repository.dart';
import 'package:flora/data/repositories/profile_repository.dart';
import 'package:flora/shared/providers/app_providers.dart';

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
    expect(find.text('Twilight Violet (Dark)'), findsOneWidget);
    expect(find.text('Period Reminders'), findsOneWidget);
    expect(find.text('Google Drive Sync'), findsOneWidget);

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
}
