import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_utils.dart';
import 'flora_dialogs.dart';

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
    builder: (ctx) => FloraDialog(
      title: 'Overlapping Period Found',
      content: Text(
        'Your entry (${FloraDateUtils.formatRange(proposedStart, proposedEnd)}) overlaps with $overlapCount existing period record(s).\n\nWould you like to merge them into one continuous period, edit the existing record, or cancel?',
      ),
      actions: [
        FloraDialogAction(
          label: 'Cancel',
          style: FloraDialogActionStyle.text,
          onPressed: () => Navigator.of(ctx).pop(OverlapUserChoice.cancel),
        ),
        FloraDialogAction(
          label: 'Edit Existing',
          style: FloraDialogActionStyle.secondary,
          onPressed: () =>
              Navigator.of(ctx).pop(OverlapUserChoice.editExisting),
        ),
        FloraDialogAction(
          label: 'Merge Periods',
          style: FloraDialogActionStyle.primary,
          onPressed: () => Navigator.of(ctx).pop(OverlapUserChoice.merge),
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
    builder: (ctx) => FloraDialog(
      title: 'Date Already Logged',
      content: Text(
        '${FloraDateUtils.formatMedium(date)} is already recorded in your menstrual history. Would you like to update that day\'s flow or notes instead of creating a duplicate?',
      ),
      actions: [
        FloraDialogAction(
          label: 'Cancel',
          style: FloraDialogActionStyle.text,
          onPressed: () => Navigator.of(ctx).pop(false),
        ),
        FloraDialogAction(
          label: 'Edit Existing Day',
          style: FloraDialogActionStyle.primary,
          onPressed: () => Navigator.of(ctx).pop(true),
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
    builder: (ctx) => FloraDialog(
      title: 'Gap Between Bleeding Days',
      content: Text(
        '${FloraDateUtils.formatMedium(date)} is $gapDays day(s) after a recent bleeding record.\n\nFlora does not fill unlogged days automatically. Keep it as a separate entry, or confirm it as one continuous range?',
      ),
      actions: [
        FloraDialogAction(
          label: 'Cancel',
          style: FloraDialogActionStyle.text,
          onPressed: () => Navigator.of(ctx).pop(GapUserChoice.cancel),
        ),
        FloraDialogAction(
          label: 'Keep Separate',
          style: FloraDialogActionStyle.secondary,
          onPressed: () => Navigator.of(ctx).pop(GapUserChoice.keepSeparate),
        ),
        FloraDialogAction(
          label: 'Confirm Continuous Range',
          style: FloraDialogActionStyle.primary,
          onPressed: () =>
              Navigator.of(ctx).pop(GapUserChoice.confirmContinuous),
        ),
      ],
    ),
  );
  return result ?? GapUserChoice.cancel;
}
