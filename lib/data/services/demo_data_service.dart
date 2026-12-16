import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../repositories/period_repository.dart';
import '../repositories/profile_repository.dart';
import '../repositories/tracking_repository.dart';

/// Development-only sample data loader.
/// Never auto-invoked in production builds or screens.
class DemoDataService {
  DemoDataService({
    required this._profileRepo,
    required this._periodRepo,
    required this._trackingRepo,
  });

  final ProfileRepository _profileRepo;
  final PeriodRepository _periodRepo;
  final TrackingRepository _trackingRepo;

  Future<void> seedDevelopmentDemoData() async {
    if (!kDebugMode) return;

    await _profileRepo.updateProfile(
      displayName: 'Maya',
      preferredCycleLength: 29,
      preferredBleedingDuration: 5,
      onboardingCompleted: true,
    );

    final today = FloraDateUtils.today();
    final starts = [
      FloraDateUtils.addDays(today, -172),
      FloraDateUtils.addDays(today, -143),
      FloraDateUtils.addDays(today, -115),
      FloraDateUtils.addDays(today, -86),
      FloraDateUtils.addDays(today, -58),
      FloraDateUtils.addDays(today, -29),
      FloraDateUtils.addDays(today, -1),
    ];

    for (var i = 0; i < starts.length; i++) {
      final s = starts[i];
      final isOngoing = i == starts.length - 1;
      try {
        await _periodRepo.logDateRange(
          startDate: s,
          endDate: isOngoing ? null : FloraDateUtils.addDays(s, 4),
          flowIntensity:
              i.isEven ? FlowIntensity.medium : FlowIntensity.light,
          isOngoing: isOngoing,
          notes: 'Development demo cycle ${i + 1}',
        );
      } catch (_) {
        // Ignore if overlapping existing user entries.
      }
    }

    await _trackingRepo.addSymptom(
      date: today,
      symptomType: SymptomType.cramps,
      severity: 2,
      notes: 'Mild warmth helps',
    );
    await _trackingRepo.logMood(
      date: today,
      mood: MoodType.calm,
      intensity: 4,
    );
  }
}
