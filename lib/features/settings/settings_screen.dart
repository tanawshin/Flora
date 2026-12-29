import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/flora_colors.dart';
import '../../core/errors/flora_exceptions.dart';
import '../../pmos/pmos_models.dart';
import '../../pregnancy/pregnancy_models.dart';
import '../../research/research_models.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/flora_botanical_art.dart';
import '../../shared/widgets/flora_card.dart';
import '../../shared/widgets/flora_dialogs.dart';
import '../../shared/widgets/google_sign_in_dialogs.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _syncing = false;
  String? _syncFeedback;
  bool _syncFeedbackIsError = false;

  Future<String?> _askPassphraseDialog({required String title}) async {
    final controller = TextEditingController();
    final result = await showDialog<String?>(
      context: context,
      builder: (ctx) => FloraDialog(
        title: title,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Optional recovery passphrase derives an AES-256-GCM key via PBKDF2 so you can restore backups across devices. Leave empty to use this device\'s secure hardware/OS key.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Recovery Passphrase (optional)',
              ),
            ),
          ],
        ),
        actions: [
          FloraDialogAction(
            label: 'Cancel',
            style: FloraDialogActionStyle.text,
            onPressed: () => Navigator.of(ctx).pop(null),
          ),
          FloraDialogAction(
            label: 'Continue',
            style: FloraDialogActionStyle.primary,
            onPressed: () => Navigator.of(ctx).pop(controller.text),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  Future<void> _editProfileDialog() async {
    final current = await ref.read(profileRepositoryProvider).ensureProfile();
    if (!mounted) return;
    final nameCtrl = TextEditingController(text: current.displayName ?? '');
    final cycleCtrl = TextEditingController(
      text: current.preferredCycleLength?.toString() ?? '',
    );
    final bleedCtrl = TextEditingController(
      text: current.preferredBleedingDuration?.toString() ?? '',
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => FloraDialog(
        title: 'Edit Profile',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Display Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: cycleCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Typical Cycle Length (days)',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: bleedCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Typical Bleeding Duration (days)',
              ),
            ),
          ],
        ),
        actions: [
          FloraDialogAction(
            label: 'Cancel',
            style: FloraDialogActionStyle.text,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          FloraDialogAction(
            label: 'Save',
            style: FloraDialogActionStyle.primary,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (saved == true) {
      await ref.read(profileRepositoryProvider).updateProfile(
            displayName: nameCtrl.text.trim(),
            preferredCycleLength: int.tryParse(cycleCtrl.text.trim()),
            preferredBleedingDuration: int.tryParse(bleedCtrl.text.trim()),
          );
    }
    nameCtrl.dispose();
    cycleCtrl.dispose();
    bleedCtrl.dispose();
  }

  Future<void> _syncNow() async {
    final passphrase = await _askPassphraseDialog(
      title: 'Cloud Sync Encryption',
    );
    if (passphrase == null) return;

    setState(() {
      _syncing = true;
      _syncFeedback = null;
      _syncFeedbackIsError = false;
    });
    try {
      await ref.read(driveSyncServiceProvider).syncNow(
            recoveryPassphrase: passphrase.isEmpty ? null : passphrase,
          );
      if (mounted) {
        const msg = 'Backup synced with Google Drive.';
        setState(() {
          _syncFeedback = msg;
          _syncFeedbackIsError = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(msg)),
        );
      }
    } on FloraException catch (e) {
      if (mounted) {
        setState(() {
          _syncFeedback = e.message;
          _syncFeedbackIsError = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  Future<void> _importHistoryJson() async {
    final picked = await FilePicker.pickFile(
      dialogTitle: 'Import Flora History (JSON)',
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (picked == null) return;

    try {
      final content = utf8.decode(await picked.readAsBytes());
      await ref.read(driveSyncServiceProvider).importHistoryJson(content);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('History imported and merged into Flora.'),
          ),
        );
      }
    } on FloraException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not read JSON file: $e')),
        );
      }
    }
  }

  Future<void> _exportHistoryJson() async {
    final jsonText =
        await ref.read(driveSyncServiceProvider).exportPlaintextJson();
    final savedUri = await FilePicker.saveFile(
      dialogTitle: 'Export Flora History (JSON)',
      fileName: 'flora_history.json',
      mimeType: 'application/json',
      bytes: Uint8List.fromList(utf8.encode(jsonText)),
    );
    if (savedUri != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('History exported: $savedUri')),
      );
    }
  }

  Future<void> _handlePeriodResearchConsentToggle(
    bool nextValue,
    CategoryConsentState current,
  ) async {
    if (nextValue) {
      var includeHistorical = current.includeHistorical;
      var includeNotes = current.includeNotes;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setModalState) => FloraDialog(
            title: 'Period / Menstrual Tracking Research Consent',
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Voluntarily contribute de-identified menstrual tracking records (period dates, flow, cycle lengths, symptoms, moods, and prediction summaries) to Flora\'s Supabase research database.\n\n'
                  'This consent is independent of PMOS and Pregnancy Control consent, and completely separate from Google Drive backups.',
                ),
                const SizedBox(height: 10),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: includeHistorical,
                  onChanged: (v) =>
                      setModalState(() => includeHistorical = v ?? false),
                  title: const Text('Include historical period records'),
                  subtitle: const Text(
                    'Leave unchecked to contribute future records only.',
                  ),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: includeNotes,
                  onChanged: (v) =>
                      setModalState(() => includeNotes = v ?? false),
                  title: const Text('Include daily notes'),
                  subtitle: const Text(
                    'Optional — notes are excluded unless checked.',
                  ),
                ),
              ],
            ),
            actions: [
              FloraDialogAction(
                label: 'Cancel',
                style: FloraDialogActionStyle.text,
                onPressed: () => Navigator.of(ctx).pop(false),
              ),
              FloraDialogAction(
                label: 'Enable Period Research Consent',
                style: FloraDialogActionStyle.primary,
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
            ],
          ),
        ),
      );
      if (confirmed == true) {
        await ref
            .read(researchContributionServiceProvider)
            .grantCategoryConsent(
              category: ResearchCategory.period,
              accessToken: null,
              includeHistorical: includeHistorical,
              includeNotes: includeNotes,
            );
      }
    } else {
      await ref
          .read(researchContributionServiceProvider)
          .withdrawCategoryConsent(
            category: ResearchCategory.period,
            accessToken: null,
          );
    }
  }

  Future<void> _handleResearchConsentToggle(
    bool nextValue,
    ResearchConsentState current,
  ) async {
    if (nextValue) {
      await _showResearchConsentNoticeDialog(initialScope: current.scope);
    } else {
      await _showWithdrawConsentDialog();
    }
  }

  Future<void> _showResearchConsentNoticeDialog({
    ResearchConsentScope initialScope = ResearchConsentScope.futureOnly,
    bool readOnlyReview = false,
  }) async {
    var includeHistorical =
        initialScope == ResearchConsentScope.includeHistorical;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => FloraDialog(
          title: 'Research Data Consent Notice',
          icon: Icons.science_outlined,
          maxWidth: 500,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Help contribute to PMOS-related research.\n\n'
                'With your permission, information you provide through Flora may be used for research purposes to help improve understanding of menstrual health and PMOS-related patterns.\n\n'
                'Your participation is completely voluntary. Your decision will not affect your access to Flora, menstrual tracking, or the PMOS Assessment module.\n\n'
                'You can decline or withdraw your consent at any time.',
              ),
              const SizedBox(height: 14),
              Text(
                '1. Purpose: PMOS-related research and statistical pattern analysis.\n'
                '2. Data categories: Menstrual history, PMOS Assessment responses/outcomes, related symptoms, and optional clinical information or medical records you choose to enter.\n'
                '3. Privacy & confidentiality limits: Direct identifiers (such as your name and email) are removed before any research dataset preparation. While de-identification safeguards are applied, complete anonymity cannot be guaranteed if rare combinations of health patterns exist.\n'
                '4. Voluntary participation: Declining or withdrawing never limits any Flora feature or prediction.\n'
                '5. Withdrawal: You can withdraw consent at any time in Settings -> Privacy.\n'
                '6. Data handling & retention: Your data remains local-first until an authorized research export occurs under this consent scope. Withdrawing stops all future research use, though records already included in completed research analyses cannot always be retroactively removed.',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              if (!readOnlyReview) ...[
                const SizedBox(height: 14),
                Text(
                  'Consent Scope (Default: future data only)',
                  style: Theme.of(ctx).textTheme.titleSmall,
                ),
                const SizedBox(height: 6),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: includeHistorical,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text(
                    'Also include previously collected eligible records',
                  ),
                  subtitle: const Text(
                    'Leave unchecked to include only eligible records created from the time consent is granted onward.',
                  ),
                  onChanged: (v) => setDialogState(
                    () => includeHistorical = v ?? false,
                  ),
                ),
              ],
            ],
          ),
          actions: readOnlyReview
              ? [
                  FloraDialogAction(
                    label: 'Close',
                    style: FloraDialogActionStyle.primary,
                    onPressed: () => Navigator.of(ctx).pop(false),
                  ),
                ]
              : [
                  FloraDialogAction(
                    label: 'Cancel',
                    style: FloraDialogActionStyle.text,
                    onPressed: () => Navigator.of(ctx).pop(false),
                  ),
                  FloraDialogAction(
                    label: 'Enable Research Consent',
                    style: FloraDialogActionStyle.primary,
                    onPressed: () => Navigator.of(ctx).pop(true),
                  ),
                ],
        ),
      ),
    );

    if (confirmed == true && !readOnlyReview) {
      final scope = includeHistorical
          ? ResearchConsentScope.includeHistorical
          : ResearchConsentScope.futureOnly;
      await ref.read(pmosRepositoryProvider).grantResearchConsent(scope: scope);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Research Data Consent enabled with your selected scope.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _showWithdrawConsentDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => FloraDialog(
        title: 'Withdraw Research Consent?',
        icon: Icons.privacy_tip_outlined,
        content: const Text(
          'Turning off Research Data Consent immediately stops authorizing any new research use of your PMOS-related data and excludes your records from any future research datasets.\n\n'
          'Your menstrual records, PMOS assessment history, clinical information, and Flora account will NOT be deleted.\n\n'
          'Note: Data already transferred or included in completed research analyses prior to withdrawal cannot always be retroactively removed.',
        ),
        actions: [
          FloraDialogAction(
            label: 'Cancel',
            style: FloraDialogActionStyle.text,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          FloraDialogAction(
            label: 'Withdraw Research Consent',
            style: FloraDialogActionStyle.destructive,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(pmosRepositoryProvider).withdrawResearchConsent();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Research consent withdrawn. Your local Flora records remain intact.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _handlePregnancyConsentToggle(
    bool nextValue,
    PregnancyConsentState current,
  ) async {
    if (nextValue) {
      await _showPregnancyConsentNoticeDialog(initialScope: current.scope);
    } else {
      await _showWithdrawPregnancyConsentDialog();
    }
  }

  Future<void> _showPregnancyConsentNoticeDialog({
    ResearchConsentScope initialScope = ResearchConsentScope.futureOnly,
    bool readOnlyReview = false,
  }) async {
    var includeHistorical =
        initialScope == ResearchConsentScope.includeHistorical;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => FloraDialog(
          title: 'Pregnancy Assessment Research Consent',
          icon: Icons.verified_user_outlined,
          maxWidth: 500,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pregnancy, intercourse, contraception, and pregnancy test records are strictly separated from PMOS research consent. PMOS research consent NEVER authorizes use of Pregnancy Assessment data.\n\n'
                'Participating in research with your Pregnancy Assessment records is completely voluntary and OFF by default. Declining or withdrawing never limits any Flora feature.',
              ),
              if (!readOnlyReview) ...[
                const SizedBox(height: 12),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: includeHistorical,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text(
                    'Also include previously collected eligible records',
                  ),
                  subtitle: const Text(
                    'Leave unchecked to authorize only records created from today onward.',
                  ),
                  onChanged: (v) => setDialogState(
                    () => includeHistorical = v ?? false,
                  ),
                ),
              ],
            ],
          ),
          actions: readOnlyReview
              ? [
                  FloraDialogAction(
                    label: 'Close',
                    style: FloraDialogActionStyle.primary,
                    onPressed: () => Navigator.of(ctx).pop(false),
                  ),
                ]
              : [
                  FloraDialogAction(
                    label: 'Cancel',
                    style: FloraDialogActionStyle.text,
                    onPressed: () => Navigator.of(ctx).pop(false),
                  ),
                  FloraDialogAction(
                    label: 'Enable Pregnancy Research Consent',
                    style: FloraDialogActionStyle.primary,
                    onPressed: () => Navigator.of(ctx).pop(true),
                  ),
                ],
        ),
      ),
    );

    if (confirmed == true && !readOnlyReview) {
      final scope = includeHistorical
          ? ResearchConsentScope.includeHistorical
          : ResearchConsentScope.futureOnly;
      await ref
          .read(pregnancyRepositoryProvider)
          .grantPregnancyResearchConsent(scope: scope);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pregnancy Assessment research consent enabled.'),
          ),
        );
      }
    }
  }

  Future<void> _showWithdrawPregnancyConsentDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => FloraDialog(
        title: 'Withdraw Pregnancy Research Consent?',
        icon: Icons.privacy_tip_outlined,
        content: const Text(
          'Turning this off immediately stops authorizing research use of your Pregnancy Assessment records. Your intercourse, contraception, and pregnancy test records will NOT be deleted.',
        ),
        actions: [
          FloraDialogAction(
            label: 'Cancel',
            style: FloraDialogActionStyle.text,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          FloraDialogAction(
            label: 'Withdraw Pregnancy Consent',
            style: FloraDialogActionStyle.destructive,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref
          .read(pregnancyRepositoryProvider)
          .withdrawPregnancyResearchConsent();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pregnancy research consent withdrawn.'),
          ),
        );
      }
    }
  }

  Future<void> _deleteAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => FloraDialog(
        title: 'Delete All Personal Data?',
        content: const Text(
          'This permanently deletes all local periods, bleeding logs, symptoms, moods, notes, prediction history, PMOS screenings, clinical records, and research consent records on this device. Cloud backups in Google Drive are not automatically deleted.',
        ),
        actions: [
          FloraDialogAction(
            label: 'Cancel',
            style: FloraDialogActionStyle.text,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          FloraDialogAction(
            label: 'Delete Permanently',
            style: FloraDialogActionStyle.destructive,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(appDatabaseProvider).deleteAllPersonalData();
      await ref.read(googleAuthServiceProvider).signOut();
      await ref.read(profileRepositoryProvider).ensureProfile();
      ref.invalidate(googleAccountProvider);
      if (mounted) {
        context.go('/onboarding');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileStreamProvider).asData?.value;
    final syncMeta = ref.watch(syncMetadataStreamProvider).asData?.value;
    final account = ref.watch(googleAccountProvider).asData?.value;
    final themePref = ref.watch(themePreferenceProvider);
    final consent = ref.watch(researchConsentStreamProvider).asData?.value ??
        const ResearchConsentState(
          isConsented: false,
          scope: ResearchConsentScope.futureOnly,
          consentVersion: AppConstants.researchConsentVersion,
        );
    final pregnancyConsent =
        ref.watch(pregnancyConsentStreamProvider).asData?.value ??
            const PregnancyConsentState(
              isConsented: false,
              scope: ResearchConsentScope.futureOnly,
              consentVersion: AppConstants.pregnancyResearchConsentVersion,
            );

    final syncStatus = account == null
        ? SyncStatus.notConnected
        : SyncStatus.fromKey(
            syncMeta?.syncStatus ?? SyncStatus.connected.storageKey,
          );

    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Privacy')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          // Profile
          FloraCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                const FloraBotanicalLogo(size: 32, showBadge: false),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        profile?.displayName ?? 'Flora User',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              height: 1.15,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          if (profile?.preferredCycleLength != null)
                            'Cycle ~${profile!.preferredCycleLength}d',
                          if (profile?.preferredBleedingDuration != null)
                            'Bleeding ~${profile!.preferredBleedingDuration}d',
                          if (profile?.preferredCycleLength == null &&
                              profile?.preferredBleedingDuration == null)
                            'Local-first private profile',
                        ].join(' • '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              height: 1.2,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size.zero,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: _editProfileDialog,
                  child: const Text('Edit'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Unified Google Account & Drive Sync
          FloraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Google Account',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _ConnectionStatusBadge(status: syncStatus),
                  ],
                ),
                const SizedBox(height: 8),
                if (account != null) ...[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: FloraColors.deepViolet,
                      foregroundColor: FloraColors.warmWhite,
                      child: Text(
                        (account.displayName?.trim().isNotEmpty == true
                                ? account.displayName!.trim()[0]
                                : account.email[0])
                            .toUpperCase(),
                      ),
                    ),
                    title: Text(account.displayName ?? 'Google Account'),
                    subtitle: Text(account.email),
                  ),
                  Text(
                    'Google Drive Backup: flora_backup.enc (appDataFolder)',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ] else
                  Text(
                    'Sign in with your Google account to link your identity and back up flora_backup.enc in your private Google Drive appDataFolder.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                if (syncMeta?.lastSuccessfulSync != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Last successful sync: ${syncMeta!.lastSuccessfulSync!.toLocal()}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                if (_syncFeedback != null) ...[
                  const SizedBox(height: 8),
                  Builder(
                    builder: (ctx) {
                      final isDark =
                          Theme.of(ctx).brightness == Brightness.dark;
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _syncFeedbackIsError
                              ? (isDark
                                  ? const Color(0xFF4B2B44)
                                  : FloraColors.blush)
                              : (isDark
                                  ? FloraColors.eveningSurface
                                  : FloraColors.lightLavender
                                      .withValues(alpha: 0.55)),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _syncFeedbackIsError
                                ? (isDark
                                    ? const Color(0xFFF08AA4)
                                    : FloraColors.dustyRose)
                                : (isDark
                                    ? FloraColors.eveningBorder
                                    : FloraColors.lavender),
                          ),
                        ),
                        child: Text(
                          _syncFeedback!,
                          style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                                color: isDark
                                    ? FloraColors.eveningText
                                    : FloraColors.darkText,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      );
                    },
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    if (account == null)
                      FilledButton.icon(
                        onPressed: () => signInWithGoogleAccount(
                          context,
                          ref,
                          updateDisplayNameIfEmpty: true,
                        ),
                        icon: const Icon(Icons.account_circle_outlined),
                        label: const Text('Sign in with Google'),
                      )
                    else ...[
                      FilledButton.icon(
                        onPressed: _syncing ? null : _syncNow,
                        icon: const Icon(Icons.sync_rounded),
                        label: Text(_syncing ? 'Syncing...' : 'Sync Now'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => signOutGoogleAccount(context, ref),
                        icon: const Icon(Icons.logout_rounded),
                        label: const Text('Disconnect'),
                      ),
                    ],
                    OutlinedButton.icon(
                      onPressed: () => showGoogleOAuthSetupDialog(context, ref),
                      icon: const Icon(Icons.vpn_key_outlined),
                      label: const Text('OAuth Setup'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Theme Preferences
          FloraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Theme Preference',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<ThemePreference>(
                  initialValue: themePref,
                  isExpanded: true,
                  dropdownColor: Theme.of(context).brightness == Brightness.dark
                      ? FloraColors.eveningCard
                      : FloraColors.warmWhite,
                  items: ThemePreference.values
                      .map(
                        (t) => DropdownMenuItem(
                          value: t,
                          child: Text(
                            t.label,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      ref
                          .read(profileRepositoryProvider)
                          .updateProfile(themePreference: value);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Period Notifications
          FloraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Period Reminders',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Flora sends daily reminders for 3 days before your predicted period: "Your period will arrive after {number} days."',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    await ref
                        .read(notificationServiceProvider)
                        .showTestReminder(daysRemaining: 3);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Test reminder sent: "Your period will arrive after 3 days."',
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: const Text('Send Test Reminder'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Manual Backup, Restore, Export, Delete
          FloraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Data Control & Portability',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.download_outlined),
                  title: const Text('Export History (JSON)'),
                  subtitle: const Text('Plain JSON export (no encryption)'),
                  onTap: _exportHistoryJson,
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.upload_file_outlined),
                  title: const Text('Import History (JSON)'),
                  subtitle: const Text('Import & merge from plain JSON'),
                  onTap: _importHistoryJson,
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.delete_forever_outlined,
                    color: Color(0xFFB33A5B),
                  ),
                  title: const Text('Delete Personal Data'),
                  subtitle: const Text('Permanently erase local database'),
                  onTap: _deleteAllData,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Research Data Consent (strictly independent & default OFF)
          FloraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Research Data Consent',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _ResearchConsentBadge(isConsented: consent.isConsented),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Voluntary PMOS research participation is completely separate from app usage, assessment access, clinical notes, and Google sign-in.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Allow My PMOS-Related Data to Be Used for Research',
                  ),
                  subtitle: Text(
                    consent.isConsented
                        ? 'Consent active (${consent.consentVersion})'
                        : 'OFF by default — your data is excluded from research',
                  ),
                  value: consent.isConsented,
                  onChanged: (next) =>
                      _handleResearchConsentToggle(next, consent),
                ),
                if (consent.grantedAt != null || consent.withdrawnAt != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    [
                      if (consent.isConsented && consent.grantedAt != null)
                        'Granted: ${consent.grantedAt!.toLocal()}',
                      if (consent.isConsented) 'Scope: ${consent.scope.label}',
                      'Notice version: ${consent.consentVersion}',
                      if (!consent.isConsented && consent.withdrawnAt != null)
                        'Withdrawn: ${consent.withdrawnAt!.toLocal()}',
                    ].join('\n'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _showResearchConsentNoticeDialog(
                        initialScope: consent.scope,
                        readOnlyReview: consent.isConsented,
                      ),
                      icon: const Icon(Icons.policy_outlined),
                      label: const Text('Review Consent Notice'),
                    ),
                    if (consent.isConsented)
                      OutlinedButton.icon(
                        onPressed: _showWithdrawConsentDialog,
                        icon: const Icon(Icons.remove_circle_outline_rounded),
                        label: const Text('Withdraw Research Consent'),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Pregnancy Assessment Research Consent (strictly separate from PMOS consent)
          FloraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Pregnancy Assessment Research Consent',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _ResearchConsentBadge(
                      isConsented: pregnancyConsent.isConsented,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Separate from PMOS consent: PMOS research consent never authorizes pregnancy, intercourse, or contraceptive data.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Allow My Pregnancy Assessment Data to Be Used for Research',
                  ),
                  subtitle: Text(
                    pregnancyConsent.isConsented
                        ? 'Consent active (${pregnancyConsent.consentVersion})'
                        : 'OFF by default — pregnancy & intercourse records excluded',
                  ),
                  value: pregnancyConsent.isConsented,
                  onChanged: (next) =>
                      _handlePregnancyConsentToggle(next, pregnancyConsent),
                ),
                if (pregnancyConsent.grantedAt != null ||
                    pregnancyConsent.withdrawnAt != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    [
                      if (pregnancyConsent.isConsented &&
                          pregnancyConsent.grantedAt != null)
                        'Granted: ${pregnancyConsent.grantedAt!.toLocal()}',
                      if (pregnancyConsent.isConsented)
                        'Scope: ${pregnancyConsent.scope.label}',
                      'Notice version: ${pregnancyConsent.consentVersion}',
                      if (!pregnancyConsent.isConsented &&
                          pregnancyConsent.withdrawnAt != null)
                        'Withdrawn: ${pregnancyConsent.withdrawnAt!.toLocal()}',
                    ].join('\n'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _showPregnancyConsentNoticeDialog(
                        initialScope: pregnancyConsent.scope,
                        readOnlyReview: pregnancyConsent.isConsented,
                      ),
                      icon: const Icon(Icons.policy_outlined),
                      label: const Text('Review Pregnancy Consent Notice'),
                    ),
                    if (pregnancyConsent.isConsented)
                      OutlinedButton.icon(
                        onPressed: _showWithdrawPregnancyConsentDialog,
                        icon: const Icon(Icons.remove_circle_outline_rounded),
                        label: const Text('Withdraw Pregnancy Consent'),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Period / Menstrual Tracking Research Consent (independent of PMOS & Pregnancy)
          Builder(
            builder: (ctx) {
              final allConsents =
                  ref.watch(allCategoryConsentsProvider).asData?.value ??
                      const {};
              final periodConsent = allConsents[ResearchCategory.period] ??
                  const CategoryConsentState(category: ResearchCategory.period);
              return FloraCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Period / Menstrual Tracking Research Consent',
                      style: Theme.of(ctx).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Independently controls whether approved menstrual tracking records may be contributed to Flora\'s Supabase research database. Separate from PMOS, Pregnancy Control, and Google Drive backups.',
                      style: Theme.of(ctx).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Allow My Period Tracking Data to Be Used for Research',
                      ),
                      subtitle: Text(
                        periodConsent.isGranted
                            ? 'Consent active (${periodConsent.consentVersion}) • ${periodConsent.includeHistorical ? 'Future + historical' : 'Future records only'}'
                            : 'OFF by default — no period data is sent to Supabase',
                      ),
                      value: periodConsent.isGranted,
                      onChanged: (next) => _handlePeriodResearchConsentToggle(
                        next,
                        periodConsent,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // About Flora
          FloraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'About Flora',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'About Flora & Your Privacy',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Flora is an independently developed reproductive health tracking application. I am an independent app developer currently conducting research related to PMOS. If you wish, you can support my research by voluntarily contributing relevant health data through Flora. Participation is entirely optional and requires your explicit consent.\n\n'
                  'All menstrual records, symptoms, moods, notes, PMOS assessments and clinical records are stored locally in an on-device SQLite database. Flora works offline and includes no advertising or analytics SDKs.\n\n'
                  'Google Drive backups are optional. Flora requests only the hidden appDataFolder scope and encrypts backups locally using AES-256-GCM before uploading.\n\n'
                  'Disclaimer: Flora is a personal cycle-tracking companion and informational PMOS assessment tool, not a certified medical device or diagnostic service. It does not replace professional medical advice.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                Text(
                  'Flora v${AppConstants.appVersion} • ${AppConstants.tagline}',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ],
            ),
          ),

          if (kDebugMode) ...[
            const SizedBox(height: 16),
            FloraCard(
              backgroundColor: FloraColors.powderBlue.withValues(alpha: 0.4),
              borderColor: FloraColors.periwinkle,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.science_outlined),
                title: const Text('Developer Demo Mode'),
                subtitle: const Text('Seed sample cycles (debug builds only)'),
                trailing: FilledButton.tonal(
                  onPressed: () async {
                    await ref
                        .read(demoDataServiceProvider)
                        .seedDevelopmentDemoData();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Loaded development demo cycle data.'),
                        ),
                      );
                    }
                  },
                  child: const Text('Load Demo'),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ResearchConsentBadge extends StatelessWidget {
  const _ResearchConsentBadge({required this.isConsented});

  final bool isConsented;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isConsented
        ? (isDark ? FloraColors.deepViolet : FloraColors.lightLavender)
        : (isDark ? FloraColors.eveningSurface : FloraColors.warmWhite);
    final border = isConsented
        ? (isDark ? FloraColors.lavender : FloraColors.royalPurple)
        : (isDark ? FloraColors.eveningBorder : FloraColors.lavender);
    final fg = isConsented
        ? (isDark ? Colors.white : FloraColors.deepViolet)
        : (isDark ? FloraColors.eveningText : FloraColors.darkText);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: 1.1),
      ),
      child: Text(
        isConsented ? 'Active' : 'OFF',
        style: TextStyle(
          color: fg,
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          height: 1.1,
        ),
      ),
    );
  }
}

class _ConnectionStatusBadge extends StatelessWidget {
  const _ConnectionStatusBadge({required this.status});

  final SyncStatus status;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isConnected = status == SyncStatus.connected ||
        status == SyncStatus.synced ||
        status == SyncStatus.syncing;
    final isError =
        status == SyncStatus.failed || status == SyncStatus.signInRequired;

    final Color bgColor;
    final Color borderColor;
    final Color textColor;
    final Color iconColor;
    final IconData icon;

    if (isConnected) {
      bgColor = isDark ? FloraColors.deepViolet : FloraColors.lightLavender;
      borderColor = isDark ? FloraColors.lavender : FloraColors.royalPurple;
      textColor = isDark ? Colors.white : FloraColors.deepViolet;
      iconColor = isDark ? FloraColors.paleLilac : FloraColors.deepViolet;
      icon = status == SyncStatus.syncing
          ? Icons.sync_rounded
          : Icons.check_circle_rounded;
    } else if (isError) {
      bgColor = isDark ? const Color(0xFF4B2B44) : FloraColors.blush;
      borderColor = isDark ? const Color(0xFFF08AA4) : FloraColors.dustyRose;
      textColor = isDark ? FloraColors.blush : const Color(0xFF7A1C38);
      iconColor = isDark ? const Color(0xFFF08AA4) : const Color(0xFF9E2B4E);
      icon = Icons.error_outline_rounded;
    } else {
      bgColor = isDark ? FloraColors.eveningSurface : FloraColors.warmWhite;
      borderColor = isDark ? FloraColors.eveningBorder : FloraColors.lavender;
      textColor = isDark ? FloraColors.eveningText : FloraColors.darkText;
      iconColor =
          isDark ? FloraColors.eveningSecondaryText : FloraColors.secondaryText;
      icon = Icons.cloud_off_outlined;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 1.1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: iconColor),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: TextStyle(
              color: textColor,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}
