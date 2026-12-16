import 'dart:math' as math;

import 'prediction_models.dart';

/// Descriptive cycle variability and summary statistics analyzer.
/// Categories are descriptive application-level labels, not medical diagnoses.
abstract final class VariabilityAnalyzer {
  static CycleVariabilityStats analyze(List<int> cycleLengths) {
    if (cycleLengths.isEmpty) {
      return const CycleVariabilityStats(
        arithmeticMean: null,
        median: null,
        minCycleLength: null,
        maxCycleLength: null,
        sampleStandardDeviation: null,
        variability: CycleVariability.insufficient,
      );
    }

    final sorted = List<int>.from(cycleLengths)..sort();
    final sum = sorted.fold<int>(0, (acc, v) => acc + v);
    final mean = sum / sorted.length;

    final double median;
    final mid = sorted.length ~/ 2;
    if (sorted.length.isOdd) {
      median = sorted[mid].toDouble();
    } else {
      median = (sorted[mid - 1] + sorted[mid]) / 2.0;
    }

    final minLen = sorted.first;
    final maxLen = sorted.last;

    // Do not calculate sample standard deviation with fewer than two valid intervals.
    if (sorted.length < 2) {
      return CycleVariabilityStats(
        arithmeticMean: mean,
        median: median,
        minCycleLength: minLen,
        maxCycleLength: maxLen,
        sampleStandardDeviation: null,
        variability: CycleVariability.insufficient,
      );
    }

    final squaredDiffSum = sorted.fold<double>(
      0.0,
      (acc, v) => acc + math.pow(v - mean, 2),
    );
    final sampleSd = math.sqrt(squaredDiffSum / (sorted.length - 1));

    final CycleVariability category;
    if (sampleSd < 3.0) {
      category = CycleVariability.consistent;
    } else if (sampleSd <= 7.0) {
      category = CycleVariability.moderate;
    } else {
      category = CycleVariability.high;
    }

    return CycleVariabilityStats(
      arithmeticMean: mean,
      median: median,
      minCycleLength: minLen,
      maxCycleLength: maxLen,
      sampleStandardDeviation: sampleSd,
      variability: category,
    );
  }
}
