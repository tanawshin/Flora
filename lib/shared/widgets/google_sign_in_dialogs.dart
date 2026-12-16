import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/flora_exceptions.dart';
import '../../data/services/auth_service.dart';
import '../providers/app_providers.dart';

/// Prompts the user to import a Google OAuth `client_secret_*.json` file or enter
/// their Client ID(s) when none are configured yet. Returns `true` if updated.
Future<bool> showGoogleOAuthSetupDialog(
  BuildContext context,
  WidgetRef ref,
) async {
  final auth = ref.read(googleAuthServiceProvider);
  final existingLoopbackId = await auth.getWindowsClientId();
  final existingSecret = await auth.getWindowsClientSecret();
  final existingServerId = await auth.getAndroidServerClientId();
  if (!context.mounted) return false;

  final idCtrl = TextEditingController(text: existingLoopbackId ?? '');
  final secretCtrl = TextEditingController(text: existingSecret ?? '');
  final serverIdCtrl = TextEditingController(text: existingServerId ?? '');

  final saved = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Google Account OAuth Setup'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Import a Google Cloud OAuth JSON file (client_secret_*.json) or paste a Client ID below. Credentials stay strictly in your device secure storage.',
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  final picked = await FilePicker.pickFile(
                    dialogTitle: 'Select Google OAuth JSON',
                    type: FileType.custom,
                    allowedExtensions: ['json'],
                  );
                  if (picked == null) return;
                  try {
                    final content = utf8.decode(await picked.readAsBytes());
                    final summary = await auth.importOAuthClientJson(content);
                    idCtrl.text = await auth.getWindowsClientId() ?? '';
                    secretCtrl.text = await auth.getWindowsClientSecret() ?? '';
                    serverIdCtrl.text =
                        await auth.getAndroidServerClientId() ?? '';
                    if (ctx.mounted) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        SnackBar(content: Text(summary)),
                      );
                      Navigator.of(ctx).pop(true);
                    }
                  } on FloraException catch (e) {
                    if (ctx.mounted) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        SnackBar(content: Text(e.message)),
                      );
                    }
                  }
                },
                icon: const Icon(Icons.upload_file_outlined),
                label: const Text('Import OAuth JSON File'),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: serverIdCtrl,
              decoration: const InputDecoration(
                labelText: 'Android Web Client ID (optional)',
                hintText: '...apps.googleusercontent.com',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: idCtrl,
              decoration: const InputDecoration(
                labelText: 'Desktop / Loopback OAuth Client ID',
                hintText: '...apps.googleusercontent.com',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: secretCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Client Secret (optional)',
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
          onPressed: () async {
            await auth.saveWindowsOAuthConfig(
              clientId: idCtrl.text,
              clientSecret: secretCtrl.text,
            );
            await auth.saveAndroidServerClientId(serverIdCtrl.text);
            if (ctx.mounted) Navigator.of(ctx).pop(true);
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );

  idCtrl.dispose();
  secretCtrl.dispose();
  serverIdCtrl.dispose();

  if (saved == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Google OAuth configuration saved.')),
    );
  }
  return saved == true;
}

/// Interactive Google Account sign-in shared by Settings and Onboarding.
/// If OAuth configuration is missing, opens setup first and retries sign-in.
Future<GoogleAccountInfo?> signInWithGoogleAccount(
  BuildContext context,
  WidgetRef ref, {
  bool updateDisplayNameIfEmpty = false,
}) async {
  Future<GoogleAccountInfo> performSignIn() async {
    final acc = await ref.read(googleAuthServiceProvider).signIn();
    final currentProfile =
        await ref.read(profileRepositoryProvider).ensureProfile();
    final shouldUpdateName = updateDisplayNameIfEmpty &&
        (currentProfile.displayName == null ||
            currentProfile.displayName!.trim().isEmpty) &&
        (acc.displayName?.trim().isNotEmpty ?? false);

    await ref.read(profileRepositoryProvider).updateProfile(
          email: acc.email,
          displayName: shouldUpdateName ? acc.displayName : null,
        );
    await ref
        .read(syncRepositoryProvider)
        .updateSyncState(status: SyncStatus.connected);
    ref.invalidate(googleAccountProvider);
    return acc;
  }

  try {
    final acc = await performSignIn();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Signed in with Google as ${acc.email}')),
      );
    }
    return acc;
  } on AuthException catch (e) {
    if (e.needsConfiguration && context.mounted) {
      final configured = await showGoogleOAuthSetupDialog(context, ref);
      if (configured && context.mounted) {
        try {
          final acc = await performSignIn();
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Signed in with Google as ${acc.email}')),
            );
          }
          return acc;
        } on FloraException catch (retryErr) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(retryErr.message)),
            );
          }
        }
      }
      return null;
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
    return null;
  }
}

/// Signs out of the connected Google Account cleanly.
Future<void> signOutGoogleAccount(BuildContext context, WidgetRef ref) async {
  await ref.read(googleAuthServiceProvider).signOut();
  await ref.read(profileRepositoryProvider).updateProfile(clearEmail: true);
  await ref
      .read(syncRepositoryProvider)
      .updateSyncState(status: SyncStatus.notConnected);
  ref.invalidate(googleAccountProvider);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Signed out of Google Account.')),
    );
  }
}
