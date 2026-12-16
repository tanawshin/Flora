import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';
import '../../core/errors/flora_exceptions.dart';
import '../../core/security/encryption_service.dart';
import '../models/backup_payload.dart';
import '../repositories/sync_repository.dart';
import 'auth_service.dart';

class _BearerAuthClient extends http.BaseClient {
  _BearerAuthClient(this._accessToken, this._inner);

  final String _accessToken;
  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers['Authorization'] = 'Bearer $_accessToken';
    return _inner.send(request);
  }
}

/// Google Drive API v3 encrypted cloud synchronization service.
/// Stores `flora_backup.enc` exclusively in Google Drive `appDataFolder`.
class DriveSyncService {
  DriveSyncService({
    required this._authService,
    required this._encryptionService,
    required SyncRepository syncRepository,
    Connectivity? connectivity,
  })  : _syncRepo = syncRepository,
        _connectivity = connectivity ?? Connectivity();

  final GoogleAuthService _authService;
  final EncryptionService _encryptionService;
  final SyncRepository _syncRepo;
  final Connectivity _connectivity;

  /// Full 10-step encrypted sync workflow:
  /// 1. Auth check -> 2. Connectivity check -> 3. Remote backup retrieval ->
  /// 4. Decryption -> 5. Validation -> 6. Record-level UUID merge ->
  /// 7. Conflict resolution -> 8. Re-encryption -> 9. Upload -> 10. Revision update.
  Future<void> syncNow({
    String? recoveryPassphrase,
    bool promptIfUnauthorized = true,
  }) async {
    await _syncRepo.updateSyncState(status: SyncStatus.syncing);
    String? token;

    try {
      // 1. Authentication check
      final account = await _authService.getCurrentAccount();
      if (account == null) {
        await _syncRepo.updateSyncState(status: SyncStatus.signInRequired);
        throw const AuthException(
          'Sign in to Google to enable cloud sync.',
          requiresReauth: true,
        );
      }

      // 2. Connectivity check
      final connectivity = await _connectivity.checkConnectivity();
      if (connectivity.every((c) => c == ConnectivityResult.none)) {
        await _syncRepo.updateSyncState(status: SyncStatus.failed);
        throw const SyncException(
          'No internet connection. Your local data remains safely stored offline.',
          isOffline: true,
        );
      }

      token = await _authService.getValidAccessToken(
        promptIfUnauthorized: promptIfUnauthorized,
      );

      final httpClient = _BearerAuthClient(token, http.Client());
      try {
        final driveApi = drive.DriveApi(httpClient);

        // 3. Remote backup retrieval in appDataFolder
        final listResp = await driveApi.files.list(
          spaces: 'appDataFolder',
          q: "name = '${AppConstants.backupFileName}' and trashed = false",
          $fields: 'files(id, name, modifiedTime, version, md5Checksum)',
          pageSize: 5,
        );

        final remoteFile = (listResp.files?.isNotEmpty ?? false)
            ? listResp.files!.first
            : null;

        if (remoteFile != null && remoteFile.id != null) {
          final media = await driveApi.files.get(
            remoteFile.id!,
            downloadOptions: drive.DownloadOptions.fullMedia,
          ) as drive.Media;

          final bytes = <int>[];
          await for (final chunk in media.stream) {
            bytes.addAll(chunk);
          }

          if (bytes.isNotEmpty) {
            final encryptedText = utf8.decode(bytes);
            // 4. Decryption + tag verification
            final decryptedJson = await _encryptionService.decryptString(
              encryptedText,
              passphrase: recoveryPassphrase,
            );
            // 5. Validation
            final remotePayload = BackupPayload.fromJsonString(decryptedJson);
            // 6 & 7. Record-level UUID merge + conflict resolution
            await _syncRepo.mergeBackupPayload(remotePayload);
          }
        }

        // 8. Build merged payload and re-encrypt with a fresh nonce
        final mergedPayload = await _syncRepo.buildBackupPayload();
        final encryptedUpload = await _encryptionService.encryptString(
          mergedPayload.toJsonString(),
          passphrase: recoveryPassphrase,
        );
        final uploadBytes = utf8.encode(encryptedUpload);
        final mediaStream = drive.Media(
          Stream<List<int>>.value(uploadBytes),
          uploadBytes.length,
          contentType: 'application/octet-stream',
        );

        // 9. Upload to appDataFolder
        drive.File savedFile;
        if (remoteFile != null && remoteFile.id != null) {
          savedFile = await driveApi.files.update(
            drive.File()..name = AppConstants.backupFileName,
            remoteFile.id!,
            uploadMedia: mediaStream,
            $fields: 'id, version, modifiedTime',
          );
        } else {
          savedFile = await driveApi.files.create(
            drive.File()
              ..name = AppConstants.backupFileName
              ..parents = ['appDataFolder'],
            uploadMedia: mediaStream,
            $fields: 'id, version, modifiedTime',
          );
        }

        // 10. Revision update
        await _syncRepo.updateSyncState(
          status: SyncStatus.synced,
          remoteFileId: savedFile.id,
          remoteRevision: savedFile.version?.toString(),
          lastSuccessfulSync: DateTime.now().toUtc(),
        );
      } finally {
        httpClient.close();
      }
    } on AuthException catch (e) {
      if (token != null) {
        await _authService.clearInvalidAccessToken(token);
      }
      await _syncRepo.updateSyncState(
        status: e.requiresReauth ? SyncStatus.signInRequired : SyncStatus.failed,
      );
      rethrow;
    } on drive.DetailedApiRequestError catch (e) {
      if (e.status == 401 && token != null) {
        await _authService.clearInvalidAccessToken(token);
        await _syncRepo.updateSyncState(status: SyncStatus.signInRequired);
        throw const AuthException(
          'Google authorization expired. Please sign in again.',
          requiresReauth: true,
        );
      }
      await _syncRepo.updateSyncState(status: SyncStatus.failed);
      throw SyncException('Google Drive API error (${e.status}): ${e.message}');
    } on SocketException catch (e) {
      await _syncRepo.updateSyncState(status: SyncStatus.failed);
      throw SyncException(
        'Network unavailable during sync: ${e.message}',
        isOffline: true,
      );
    } on DecryptionException {
      await _syncRepo.updateSyncState(status: SyncStatus.failed);
      rethrow;
    } catch (e) {
      await _syncRepo.updateSyncState(status: SyncStatus.failed);
      throw SyncException('Sync failed: $e');
    }
  }

  /// Creates an encrypted backup string (`flora_backup.enc`) for manual local backup.
  Future<String> exportEncryptedBackup({String? passphrase}) async {
    final payload = await _syncRepo.buildBackupPayload();
    return _encryptionService.encryptString(
      payload.toJsonString(),
      passphrase: passphrase,
    );
  }

  /// Restores and merges a local encrypted backup (`flora_backup.enc`).
  Future<void> restoreEncryptedBackup(
    String encryptedContent, {
    String? passphrase,
  }) async {
    final decrypted = await _encryptionService.decryptString(
      encryptedContent,
      passphrase: passphrase,
    );
    final payload = BackupPayload.fromJsonString(decrypted);
    await _syncRepo.mergeBackupPayload(payload);
  }

  /// Exports human-readable personal history JSON (unencrypted).
  Future<String> exportPlaintextJson() async {
    final payload = await _syncRepo.buildBackupPayload();
    return const JsonEncoder.withIndent('  ').convert(payload.toJson());
  }

  /// Imports and merges personal history from a plain JSON export (no decryption).
  Future<void> importHistoryJson(String jsonContent) async {
    try {
      final payload = BackupPayload.fromJsonString(jsonContent);
      await _syncRepo.mergeBackupPayload(payload);
    } catch (e) {
      throw SyncException('Failed to import history JSON: $e');
    }
  }
}
