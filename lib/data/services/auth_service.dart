import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/flora_exceptions.dart';
import '../../core/security/secure_storage_service.dart';

class GoogleAccountInfo {
  const GoogleAccountInfo({
    required this.email,
    this.displayName,
  });

  final String email;
  final String? displayName;
}

/// Platform-aware Google OAuth 2.0 service.
/// - Android: uses `google_sign_in` v7 API.
/// - Windows: uses RFC 8252 loopback OAuth 2.0 + PKCE with `url_launcher` and `HttpServer`.
/// Requesting only `https://www.googleapis.com/auth/drive.appdata`.
class GoogleAuthService {
  GoogleAuthService(this._secureStorage, {http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  final SecureStorageService _secureStorage;
  final http.Client _httpClient;

  static const _keyAccessToken = 'flora_oauth_access_token';
  static const _keyRefreshToken = 'flora_oauth_refresh_token';
  static const _keyTokenExpiry = 'flora_oauth_token_expiry';
  static const _keyEmail = 'flora_oauth_email';
  static const _keyDisplayName = 'flora_oauth_display_name';
  static const _keyCustomClientId = 'flora_windows_oauth_client_id';
  static const _keyCustomClientSecret = 'flora_windows_oauth_client_secret';
  static const _keyAndroidServerClientId = 'flora_android_server_client_id';

  bool _androidInitialized = false;
  GoogleSignInAccount? _androidAccount;

  /// Returns the Web/Server OAuth Client ID used by Android Credential Manager.
  Future<String?> getAndroidServerClientId() async {
    final stored = await _secureStorage.read(_keyAndroidServerClientId);
    if (stored != null && stored.trim().isNotEmpty) return stored.trim();
    if (AppConstants.androidServerClientId.isNotEmpty) {
      return AppConstants.androidServerClientId;
    }
    return null;
  }

  Future<void> saveAndroidServerClientId(String? serverClientId) async {
    final trimmed = serverClientId?.trim() ?? '';
    if (trimmed.isEmpty) {
      await _secureStorage.delete(_keyAndroidServerClientId);
      return;
    }
    await _secureStorage.write(_keyAndroidServerClientId, trimmed);
  }

  Future<void> _ensureAndroidInitialized({String? serverClientId}) async {
    if (_androidInitialized) return;
    final resolved = (serverClientId != null && serverClientId.trim().isNotEmpty)
        ? serverClientId.trim()
        : await getAndroidServerClientId();
    await GoogleSignIn.instance.initialize(serverClientId: resolved);
    _androidInitialized = true;
  }

  /// Imports a downloaded Google Cloud `client_secret_*.json` (`installed` or `web`)
  /// into local secure storage so Google sign-in works without bundling secrets.
  Future<String> importOAuthClientJson(String jsonContent) async {
    final dynamic decoded;
    try {
      decoded = jsonDecode(jsonContent);
    } catch (e) {
      throw AuthException('Invalid OAuth JSON file: $e');
    }
    if (decoded is! Map<String, dynamic>) {
      throw const AuthException('Expected a Google OAuth JSON object.');
    }

    final installed = decoded['installed'];
    final web = decoded['web'];
    var imported = <String>[];

    if (installed is Map<String, dynamic>) {
      final clientId = (installed['client_id'] as String?)?.trim() ?? '';
      final clientSecret = (installed['client_secret'] as String?)?.trim();
      if (clientId.isEmpty) {
        throw const AuthException('OAuth JSON is missing installed.client_id.');
      }
      await saveWindowsOAuthConfig(
        clientId: clientId,
        clientSecret: clientSecret,
      );
      imported.add('Desktop/Loopback OAuth client');
    }

    if (web is Map<String, dynamic>) {
      final webClientId = (web['client_id'] as String?)?.trim() ?? '';
      if (webClientId.isEmpty) {
        throw const AuthException('OAuth JSON is missing web.client_id.');
      }
      await saveAndroidServerClientId(webClientId);
      imported.add('Android Web Server Client ID');
    }

    if (imported.isEmpty) {
      throw const AuthException(
        'OAuth JSON must contain an "installed" or "web" client section.',
      );
    }

    return 'Configured ${imported.join(' and ')}.';
  }

  /// Returns the Windows OAuth Client ID (build-time define or user-configured).
  Future<String?> getWindowsClientId() async {
    final stored = await _secureStorage.read(_keyCustomClientId);
    if (stored != null && stored.trim().isNotEmpty) return stored.trim();
    if (AppConstants.windowsOAuthClientId.isNotEmpty) {
      return AppConstants.windowsOAuthClientId;
    }
    return null;
  }

  Future<String?> getWindowsClientSecret() async {
    final stored = await _secureStorage.read(_keyCustomClientSecret);
    if (stored != null && stored.trim().isNotEmpty) return stored.trim();
    if (AppConstants.windowsOAuthClientSecret.isNotEmpty) {
      return AppConstants.windowsOAuthClientSecret;
    }
    return null;
  }

  Future<void> saveWindowsOAuthConfig({
    required String clientId,
    String? clientSecret,
  }) async {
    if (clientId.trim().isEmpty) {
      await _secureStorage.delete(_keyCustomClientId);
      await _secureStorage.delete(_keyCustomClientSecret);
      return;
    }
    await _secureStorage.write(_keyCustomClientId, clientId.trim());
    if (clientSecret != null && clientSecret.trim().isNotEmpty) {
      await _secureStorage.write(_keyCustomClientSecret, clientSecret.trim());
    } else {
      await _secureStorage.delete(_keyCustomClientSecret);
    }
  }

  Future<GoogleAccountInfo?> getCurrentAccount() async {
    final email = await _secureStorage.read(_keyEmail);
    if (email == null || email.isEmpty) return null;
    final name = await _secureStorage.read(_keyDisplayName);
    return GoogleAccountInfo(email: email, displayName: name);
  }

  Future<bool> isSignedIn() async => (await getCurrentAccount()) != null;

  /// Attempts lightweight silent sign-in on startup when previously connected.
  Future<GoogleAccountInfo?> restoreSessionIfAvailable() async {
    if (!kIsWeb && Platform.isAndroid) {
      try {
        final serverClientId = await getAndroidServerClientId();
        if (serverClientId != null && serverClientId.isNotEmpty) {
          await _ensureAndroidInitialized(serverClientId: serverClientId);
          final account =
              await GoogleSignIn.instance.attemptLightweightAuthentication();
          if (account != null) {
            _androidAccount = account;
            await _secureStorage.write(_keyEmail, account.email);
            if (account.displayName != null) {
              await _secureStorage.write(
                _keyDisplayName,
                account.displayName!,
              );
            }
            return GoogleAccountInfo(
              email: account.email,
              displayName: account.displayName,
            );
          }
        }
      } catch (_) {
        // Offline or lightweight sign-in unavailable; keep stored identity metadata.
      }
    }
    return getCurrentAccount();
  }

  Future<GoogleAccountInfo> signIn() async {
    if (!kIsWeb && Platform.isAndroid) {
      return _signInAndroid();
    }
    if (!kIsWeb && Platform.isWindows) {
      return _signInViaLoopbackBrowser();
    }
    throw const AuthException(
      'Google sign-in is configured for Android and Windows desktop.',
    );
  }

  Future<GoogleAccountInfo> _signInAndroid() async {
    final serverClientId = await getAndroidServerClientId();
    final loopbackClientId = await getWindowsClientId();

    // If only an `installed` OAuth client is configured (no Web Client ID), use
    // RFC 8252 loopback OAuth in the browser so Google Account sign-in works cleanly.
    if ((serverClientId == null || serverClientId.isEmpty) &&
        loopbackClientId != null &&
        loopbackClientId.isNotEmpty) {
      return _signInViaLoopbackBrowser();
    }

    try {
      await _ensureAndroidInitialized(serverClientId: serverClientId);
      final account = await GoogleSignIn.instance.authenticate(
        scopeHint: const ['email', 'profile', AppConstants.driveAppDataScope],
      );
      _androidAccount = account;

      await _secureStorage.write(_keyEmail, account.email);
      if (account.displayName != null) {
        await _secureStorage.write(_keyDisplayName, account.displayName!);
      }

      // Best-effort Drive AppData authorization; Sync Now re-prompts if needed.
      try {
        await account.authorizationClient.authorizeScopes(
          const [AppConstants.driveAppDataScope],
        );
      } catch (_) {}

      return GoogleAccountInfo(
        email: account.email,
        displayName: account.displayName,
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthException('Google sign-in was cancelled.');
      }
      final desc = (e.description ?? '${e.code}').toLowerCase();
      if (e.code == GoogleSignInExceptionCode.clientConfigurationError ||
          desc.contains('serverclientid')) {
        throw const AuthException(
          'Google Sign-In needs a Web Client ID (or an imported Google OAuth client_secret JSON file).',
          needsConfiguration: true,
        );
      }
      throw AuthException('Google sign-in failed: ${e.description ?? e.code}');
    } catch (e) {
      throw AuthException('Google sign-in failed: $e');
    }
  }

  Future<GoogleAccountInfo> _signInViaLoopbackBrowser() async {
    final clientId = await getWindowsClientId();
    if (clientId == null || clientId.isEmpty) {
      throw const AuthException(
        'Google OAuth Client ID is not configured yet. Import your Google OAuth JSON or enter a Client ID.',
        needsConfiguration: true,
      );
    }
    final clientSecret = await getWindowsClientSecret();

    final verifier = _generateCodeVerifier();
    final challenge = base64UrlEncode(
      sha256.convert(utf8.encode(verifier)).bytes,
    ).replaceAll('=', '');
    final state = _generateCodeVerifier().substring(0, 24);

    HttpServer? server;
    try {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final redirectUri = 'http://127.0.0.1:${server.port}/oauth2callback';

      final authUri = Uri.https('accounts.google.com', '/o/oauth2/v2/auth', {
        'client_id': clientId,
        'redirect_uri': redirectUri,
        'response_type': 'code',
        'scope': 'openid email profile ${AppConstants.driveAppDataScope}',
        'code_challenge': challenge,
        'code_challenge_method': 'S256',
        'access_type': 'offline',
        'prompt': 'consent',
        'state': state,
      });

      final launched = await launchUrl(
        authUri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        throw const AuthException('Could not open browser for Google sign-in.');
      }

      final request = await server.first.timeout(
        const Duration(minutes: 3),
        onTimeout: () => throw const AuthException(
          'Google sign-in timed out waiting for browser authorization.',
        ),
      );

      final params = request.uri.queryParameters;
      final error = params['error'];
      final returnedState = params['state'];
      final code = params['code'];

      request.response.statusCode = error == null ? 200 : 400;
      request.response.headers.contentType = ContentType.html;
      request.response.write(
        error == null
            ? '<html><body style="font-family:sans-serif;text-align:center;padding:48px;color:#54247A;"><h2>Flora Connected</h2><p>You can close this window and return to Flora.</p></body></html>'
            : '<html><body style="font-family:sans-serif;text-align:center;padding:48px;"><h2>Authorization Cancelled</h2><p>$error</p></body></html>',
      );
      await request.response.close();

      if (error != null) {
        throw AuthException('Google authorization denied: $error');
      }
      if (returnedState != state || code == null || code.isEmpty) {
        throw const AuthException('Invalid OAuth callback state or code.');
      }

      // Exchange authorization code for tokens.
      final tokenBody = <String, String>{
        'client_id': clientId,
        'code': code,
        'code_verifier': verifier,
        'redirect_uri': redirectUri,
        'grant_type': 'authorization_code',
      };
      if (clientSecret != null && clientSecret.isNotEmpty) {
        tokenBody['client_secret'] = clientSecret;
      }

      final tokenResponse = await _httpClient.post(
        Uri.https('oauth2.googleapis.com', '/token'),
        body: tokenBody,
      );

      if (tokenResponse.statusCode != 200) {
        throw AuthException(
          'Token exchange failed (${tokenResponse.statusCode}): ${tokenResponse.body}',
        );
      }

      final tokenJson =
          jsonDecode(tokenResponse.body) as Map<String, dynamic>;
      final accessToken = tokenJson['access_token'] as String?;
      final refreshToken = tokenJson['refresh_token'] as String?;
      final expiresIn = tokenJson['expires_in'] as int? ?? 3600;
      if (accessToken == null) {
        throw const AuthException('OAuth response did not include an access token.');
      }

      final expiry =
          DateTime.now().toUtc().add(Duration(seconds: expiresIn - 60));
      await _secureStorage.write(_keyAccessToken, accessToken);
      await _secureStorage.write(_keyTokenExpiry, expiry.toIso8601String());
      if (refreshToken != null) {
        await _secureStorage.write(_keyRefreshToken, refreshToken);
      }

      // Fetch minimal account profile (email + display name).
      var email = 'google-user@connected';
      String? displayName;
      final userInfoResp = await _httpClient.get(
        Uri.https('www.googleapis.com', '/oauth2/v3/userinfo'),
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (userInfoResp.statusCode == 200) {
        final info = jsonDecode(userInfoResp.body) as Map<String, dynamic>;
        email = (info['email'] as String?) ?? email;
        displayName = info['name'] as String?;
      }

      await _secureStorage.write(_keyEmail, email);
      if (displayName != null) {
        await _secureStorage.write(_keyDisplayName, displayName);
      }

      return GoogleAccountInfo(email: email, displayName: displayName);
    } finally {
      await server?.close(force: true);
    }
  }

  /// Returns a valid OAuth bearer token for Drive AppData access, refreshing
  /// automatically when expired.
  Future<String> getValidAccessToken({bool promptIfUnauthorized = false}) async {
    if (!kIsWeb && Platform.isAndroid) {
      final serverClientId = await getAndroidServerClientId();
      if (_androidAccount == null &&
          serverClientId != null &&
          serverClientId.isNotEmpty) {
        await _ensureAndroidInitialized(serverClientId: serverClientId);
        _androidAccount =
            await GoogleSignIn.instance.attemptLightweightAuthentication();
      }
      if (_androidAccount != null) {
        final authz = await _androidAccount!.authorizationClient
                .authorizationForScopes(
              const [AppConstants.driveAppDataScope],
            ) ??
            (promptIfUnauthorized
                ? await _androidAccount!.authorizationClient.authorizeScopes(
                    const [AppConstants.driveAppDataScope],
                  )
                : null);

        if (authz == null) {
          throw const AuthException(
            'Google Drive authorization required. Please sign in again.',
            requiresReauth: true,
          );
        }
        return authz.accessToken;
      }
    }

    // Stored OAuth bearer check + refresh (Windows or Android loopback fallback)
    final accessToken = await _secureStorage.read(_keyAccessToken);
    final expiryStr = await _secureStorage.read(_keyTokenExpiry);
    final expiry = expiryStr != null ? DateTime.tryParse(expiryStr) : null;

    if (accessToken != null &&
        expiry != null &&
        DateTime.now().toUtc().isBefore(expiry)) {
      return accessToken;
    }

    final refreshToken = await _secureStorage.read(_keyRefreshToken);
    final clientId = await getWindowsClientId();
    if (refreshToken != null && clientId != null) {
      final clientSecret = await getWindowsClientSecret();
      final body = <String, String>{
        'client_id': clientId,
        'refresh_token': refreshToken,
        'grant_type': 'refresh_token',
      };
      if (clientSecret != null && clientSecret.isNotEmpty) {
        body['client_secret'] = clientSecret;
      }

      final response = await _httpClient.post(
        Uri.https('oauth2.googleapis.com', '/token'),
        body: body,
      );
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final newToken = json['access_token'] as String?;
        final expiresIn = json['expires_in'] as int? ?? 3600;
        if (newToken != null) {
          final newExpiry =
              DateTime.now().toUtc().add(Duration(seconds: expiresIn - 60));
          await _secureStorage.write(_keyAccessToken, newToken);
          await _secureStorage.write(
            _keyTokenExpiry,
            newExpiry.toIso8601String(),
          );
          return newToken;
        }
      }
    }

    throw const AuthException(
      'Session expired. Please sign in to Google again.',
      requiresReauth: true,
    );
  }

  Future<void> clearInvalidAccessToken(String token) async {
    await _secureStorage.delete(_keyAccessToken);
    await _secureStorage.delete(_keyTokenExpiry);
    if (!kIsWeb && Platform.isAndroid && _androidAccount != null) {
      await _androidAccount!.authorizationClient
          .clearAuthorizationToken(accessToken: token);
    }
  }

  Future<void> signOut() async {
    if (!kIsWeb && Platform.isAndroid) {
      try {
        await _ensureAndroidInitialized();
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
      _androidAccount = null;
    }
    await _secureStorage.delete(_keyAccessToken);
    await _secureStorage.delete(_keyRefreshToken);
    await _secureStorage.delete(_keyTokenExpiry);
    await _secureStorage.delete(_keyEmail);
    await _secureStorage.delete(_keyDisplayName);
  }

  String _generateCodeVerifier() {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';
    final rng = Random.secure();
    return List<String>.generate(
      64,
      (_) => chars[rng.nextInt(chars.length)],
    ).join();
  }
}
