import 'package:material_ui/material_ui.dart';

import '../../core/constants/flora_colors.dart';
import '../../core/utils/date_utils.dart';

enum OverlapUserChoice { merge, editExisting, cancel }

enum GapUserChoice { keepSeparate, confirmContinuous, cancel }

/// Shows an explicit resolution dialog when a date range overlaps existing periods.
Future<OverlapUserChoice> showOverlapResolutionDialog(
  BuildContext context, {
  required DateTime proposedStart,
  required DateTime? proposedEnd,
  required int overlapCount,
}) async {
  final result = await showDialog<OverlapUserChoice>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Overlapping Period Found'),
      content: Text(
        'Your entry (${FloraDateUtils.formatRange(proposedStart, proposedEnd)}) overlaps with $overlapCount existing period record(s).\n\nWould you like to merge them into one continuous period, edit the existing record, or cancel?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(OverlapUserChoice.cancel),
          child: const Text('Cancel'),
        ),
        OutlinedButton(
          onPressed: () =>
              Navigator.of(ctx).pop(OverlapUserChoice.editExisting),
          child: const Text('Edit Existing'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(OverlapUserChoice.merge),
          child: const Text('Merge Periods'),
        ),
      ],
    ),
  );
  return result ?? OverlapUserChoice.cancel;
}

/// Shows an explicit resolution dialog when an individual day duplicates an
/// existing bleeding record (e.g., inside an existing date range).
Future<bool> showDuplicateDayDialog(
  BuildContext context, {
  required DateTime date,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Date Already Logged'),
      content: Text(
        '${FloraDateUtils.formatMedium(date)} is already recorded in your menstrual history. Would you like to update that day\'s flow or notes instead of creating a duplicate?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Edit Existing Day'),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Shows an explicit choice when an individual bleeding day has a 1–2 day gap
/// from an adjacent period, ensuring Flora never silently invents missing dates.
Future<GapUserChoice> showGapConfirmationDialog(
  BuildContext context, {
  required DateTime date,
  required int gapDays,
}) async {
  final result = await showDialog<GapUserChoice>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Gap Between Bleeding Days'),
      content: Text(
        '${FloraDateUtils.formatMedium(date)} is $gapDays day(s) after a recent bleeding record.\n\nFlora does not fill unlogged days automatically. Keep it as a separate entry, or confirm it as one continuous range?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(GapUserChoice.cancel),
          child: const Text('Cancel'),
        ),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: FloraColors.deepViolet,
          ),
          onPressed: () => Navigator.of(ctx).pop(GapUserChoice.keepSeparate),
          child: const Text('Keep Separate'),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.of(ctx).pop(GapUserChoice.confirmContinuous),
          child: const Text('Confirm Continuous Range'),
        ),
      ],
    ),
  );
  return result ?? GapUserChoice.cancel;
}
