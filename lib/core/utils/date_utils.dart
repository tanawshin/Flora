import 'package:intl/intl.dart';

/// Timezone-safe and DST-safe calendar date utilities.
///
/// All menstrual, symptom, mood, and prediction dates are stored and compared
/// as pure calendar dates (`YYYY-MM-DD`) rather than UTC instant timestamps,
/// preventing off-by-one shifts across timezones and DST boundaries.
abstract final class FloraDateUtils {
  /// Returns a normalized local calendar date with time set to midnight.
  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// Current local calendar date (without time component).
  static DateTime today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// Returns true if [date] is strictly after today's local calendar date.
  static bool isFutureDate(DateTime date, {DateTime? now}) {
    final reference = dateOnly(now ?? today());
    final candidate = dateOnly(date);
    return daysBetween(reference, candidate) > 0;
  }

  /// Formats a date as ISO-8601 calendar date `YYYY-MM-DD`.
  static String toIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Parses `YYYY-MM-DD` (or full ISO-8601 string, taking its date prefix)
  /// strictly into a local calendar `DateTime(year, month, day)`.
  static DateTime parseIsoDate(String value) {
    final datePart = value.split('T').first.trim();
    final parts = datePart.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid calendar date string: $value');
    }
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final day = int.parse(parts[2]);
    return DateTime(year, month, day);
  }

  /// Parses nullable ISO date string safely.
  static DateTime? tryParseIsoDate(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    try {
      return parseIsoDate(value);
    } catch (_) {
      return null;
    }
  }

  /// Exact calendar day difference `to - from` using UTC midnight to avoid DST skew.
  static int daysBetween(DateTime from, DateTime to) {
    final a = DateTime.utc(from.year, from.month, from.day);
    final b = DateTime.utc(to.year, to.month, to.day);
    return b.difference(a).inDays;
  }

  /// Adds [days] calendar days safely without DST drift.
  static DateTime addDays(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  /// Generates an inclusive list of calendar dates from [start] to [end].
  static List<DateTime> inclusiveRange(DateTime start, DateTime end) {
    final s = dateOnly(start);
    final e = dateOnly(end);
    final count = daysBetween(s, e);
    if (count < 0) return const [];
    return List<DateTime>.generate(count + 1, (i) => addDays(s, i));
  }

  static bool isSameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static String formatShort(DateTime date) => DateFormat('MMM d').format(date);

  static String formatMedium(DateTime date) =>
      DateFormat('MMM d, y').format(date);

  static String formatLong(DateTime date) =>
      DateFormat('MMMM d, y').format(date);

  static String formatWeekdayHeader(DateTime date) =>
      DateFormat('EEEE, MMMM d').format(date);

  static String formatRange(DateTime start, DateTime? end) {
    final s = dateOnly(start);
    if (end == null) {
      return '${formatMedium(s)} – Ongoing';
    }
    final e = dateOnly(end);
    if (isSameDay(s, e)) {
      return formatMedium(s);
    }
    if (s.year == e.year && s.month == e.month) {
      return '${DateFormat('MMMM d').format(s)} – ${e.day}, ${e.year}';
    }
    if (s.year == e.year) {
      return '${DateFormat('MMM d').format(s)} – ${DateFormat('MMM d, y').format(e)}';
    }
    return '${formatMedium(s)} – ${formatMedium(e)}';
  }
}
