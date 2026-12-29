/// Typed domain, storage, authentication, and sync exceptions for Flora.
sealed class FloraException implements Exception {
  const FloraException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Thrown when an individual bleeding day duplicates an existing bleeding record.
class DuplicateBleedingDayException extends FloraException {
  const DuplicateBleedingDayException({
    required this.date,
    required this.existingRecordId,
    required this.existingPeriodId,
    required String message,
  }) : super(message);

  final DateTime date;
  final String existingRecordId;
  final String? existingPeriodId;
}

/// Thrown when a proposed date range overlaps one or more existing periods.
class PeriodOverlapException extends FloraException {
  const PeriodOverlapException({
    required this.overlappingPeriodIds,
    required this.proposedStart,
    required this.proposedEnd,
    required String message,
  }) : super(message);

  final List<String> overlappingPeriodIds;
  final DateTime proposedStart;
  final DateTime? proposedEnd;
}

/// Thrown when an individual bleeding day is separated by a short gap from a recent period
/// so the user can choose to keep separate entries or confirm a continuous range.
class GapNearPeriodException extends FloraException {
  const GapNearPeriodException({
    required this.date,
    required this.adjacentPeriodId,
    required this.gapDays,
    required String message,
  }) : super(message);

  final DateTime date;
  final String adjacentPeriodId;
  final int gapDays;
}

class InvalidDateRangeException extends FloraException {
  const InvalidDateRangeException(super.message);
}

/// Thrown when a user attempts to log or edit reproductive health records
/// for a future calendar date.
class FutureDateNotAllowedException extends FloraException {
  const FutureDateNotAllowedException([
    super.message =
        'You can only record information for today or previous dates.',
  ]);
}

class AuthException extends FloraException {
  const AuthException(
    super.message, {
    this.requiresReauth = false,
    this.needsConfiguration = false,
  });

  final bool requiresReauth;
  final bool needsConfiguration;
}

class SyncException extends FloraException {
  const SyncException(super.message, {this.isOffline = false});
  final bool isOffline;
}

class DecryptionException extends FloraException {
  const DecryptionException(super.message);
}

class ResearchConsentRequiredException extends FloraException {
  const ResearchConsentRequiredException(super.message);
}

class PregnancyResearchConsentRequiredException extends FloraException {
  const PregnancyResearchConsentRequiredException(super.message);
}
