import 'dart:convert';
import 'dart:io';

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

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _syncing = false;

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

  Future<void> _configureWindowsOAuthDialog() async {
    final auth = ref.read(googleAuthServiceProvider);
    final existingId = await auth.getWindowsClientId();
    final existingSecret = await auth.getWindowsClientSecret();
    if (!mounted) return;

    final idCtrl = TextEditingController(text: existingId ?? '');
    final secretCtrl = TextEditingController(text: existingSecret ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Windows Google OAuth Setup'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Provide your own Google Cloud Desktop OAuth 2.0 Client ID (never hardcoded in Flora). Requests only drive.appdata scope.',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: idCtrl,
                decoration: const InputDecoration(
                  labelText: 'Google Desktop OAuth Client ID',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: secretCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Client Secret (if required by your Google client)',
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
      await auth.saveWindowsOAuthConfig(
        clientId: idCtrl.text,
        clientSecret: secretCtrl.text,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OAuth configuration updated.')),
        );
      }
    }
    idCtrl.dispose();
    secretCtrl.dispose();
  }

  Future<void> _syncNow() async {
    final passphrase = await _askPassphraseDialog(
      title: 'Cloud Sync Encryption',
    );
    if (passphrase == null) return;

    setState(() => _syncing = true);
    try {
      await ref.read(driveSyncServiceProvider).syncNow(
            recoveryPassphrase: passphrase.isEmpty ? null : passphrase,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Encrypted backup synced with Google Drive.'),
          ),
        );
      }
    } on FloraException catch (e) {
      if (mounted) {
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Profile', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const FloraBotanicalLogo(size: 36, showBadge: false),
                  title: Text(profile?.displayName ?? 'Flora User'),
                  subtitle: Text(
                    [
                      if (profile?.preferredCycleLength != null)
                        'Cycle ~${profile!.preferredCycleLength}d',
                      if (profile?.preferredBleedingDuration != null)
                        'Bleeding ~${profile!.preferredBleedingDuration}d',
                      if (profile?.preferredCycleLength == null &&
                          profile?.preferredBleedingDuration == null)
                        'Local-first private profile',
                    ].join(' • '),
                  ),
                  trailing: OutlinedButton(
                    onPressed: _editProfileDialog,
                    child: const Text('Edit'),
                  ),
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

          // Google Drive Cloud Sync
          FloraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Google Drive Sync',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Chip(label: Text(syncStatus.label)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  account != null
                      ? 'Signed in as ${account.email}'
                      : 'Optional: sign in to back up flora_backup.enc in your private Drive appDataFolder.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (syncMeta?.lastSuccessfulSync != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Last successful sync: ${syncMeta!.lastSuccessfulSync!.toLocal()}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    if (account == null)
                      FilledButton.icon(
                        onPressed: () async {
                          try {
                            final acc = await ref
                                .read(googleAuthServiceProvider)
                                .signIn();
                            await ref
                                .read(profileRepositoryProvider)
                                .updateProfile(email: acc.email);
                            await ref
                                .read(syncRepositoryProvider)
                                .updateSyncState(status: SyncStatus.connected);
                            ref.invalidate(googleAccountProvider);
                          } on FloraException catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(e.message)),
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.login_rounded),
                        label: const Text('Connect Google'),
                      )
                    else ...[
                      FilledButton.icon(
                        onPressed: _syncing ? null : _syncNow,
                        icon: const Icon(Icons.sync_rounded),
                        label: Text(_syncing ? 'Syncing...' : 'Sync Now'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          await ref.read(googleAuthServiceProvider).signOut();
                          await ref
                              .read(profileRepositoryProvider)
                              .updateProfile(clearEmail: true);
                          await ref
                              .read(syncRepositoryProvider)
                              .updateSyncState(status: SyncStatus.notConnected);
                          ref.invalidate(googleAccountProvider);
                        },
                        icon: const Icon(Icons.logout_rounded),
                        label: const Text('Disconnect'),
                      ),
                    ],
                    if (!kIsWeb && Platform.isWindows)
                      OutlinedButton.icon(
                        onPressed: _configureWindowsOAuthDialog,
                        icon: const Icon(Icons.vpn_key_outlined),
                        label: const Text('OAuth Client ID'),
                      ),
                  ],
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
