import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/flora_colors.dart';
import '../../core/errors/flora_exceptions.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/flora_botanical_art.dart';
import '../../shared/widgets/flora_card.dart';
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
      builder: (ctx) => AlertDialog(
        title: Text(title),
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
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(null),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: const Text('Continue'),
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
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profile'),
        content: SingleChildScrollView(
          child: Column(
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
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Save'),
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

  Future<void> _deleteAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete All Personal Data?'),
        content: const Text(
          'This permanently deletes all local periods, bleeding logs, symptoms, moods, notes, and prediction history on this device. Cloud backups in Google Drive are not automatically deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete Permanently'),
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

          // Privacy & About Flora
          FloraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Privacy & About Flora',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Flora is local-first: all menstrual records, symptoms, moods, and notes are stored in an on-device SQLite database and work completely offline. No advertising or analytics SDKs are included.\n\nWhen you choose to connect Google Drive, Flora requests only the hidden appDataFolder scope and encrypts your backup locally with AES-256-GCM before upload.\n\nDisclaimer: Flora is a personal cycle tracking companion and is not a certified medical device or diagnostic tool.',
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
