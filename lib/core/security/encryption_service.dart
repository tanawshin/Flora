import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../errors/flora_exceptions.dart';
import 'secure_storage_service.dart';

/// Encrypted envelope format (JSON UTF-8) stored in flora_backup.enc or local exports.
/// Uses AES-256-GCM with a unique 96-bit nonce per encryption and PBKDF2-HMAC-SHA256
/// when derived from a user recovery passphrase.
class EncryptionService {
  EncryptionService(this._secureStorage);

  final SecureStorageService _secureStorage;

  static const String _localMasterKeyStorageKey = 'flora_local_master_key_v1';
  static const int _pbkdf2Iterations = 120000;
  static const int _saltLengthBytes = 16;

  final AesGcm _aesGcm = AesGcm.with256bits();

  /// Returns or creates the 256-bit device-local key stored in secure storage.
  Future<SecretKey> getOrCreateDeviceKey() async {
    final existing = await _secureStorage.read(_localMasterKeyStorageKey);
    if (existing != null && existing.isNotEmpty) {
      final bytes = base64Decode(existing);
      if (bytes.length == 32) {
        return SecretKey(bytes);
      }
    }
    final generated = generateRandomBase64Key(32);
    await _secureStorage.write(_localMasterKeyStorageKey, generated);
    return SecretKey(base64Decode(generated));
  }

  /// Derives a 256-bit key from a user recovery passphrase and salt using PBKDF2-HMAC-SHA256.
  /// Never stores the passphrase in plaintext.
  Future<SecretKey> deriveKeyFromPassphrase({
    required String passphrase,
    required List<int> salt,
  }) async {
    if (passphrase.isEmpty) {
      throw const DecryptionException('Recovery passphrase cannot be empty.');
    }
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: _pbkdf2Iterations,
      bits: 256,
    );
    return pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(passphrase)),
      nonce: salt,
    );
  }

  /// Encrypts [plaintext] using AES-256-GCM with a unique nonce.
  /// If [passphrase] is supplied, derives the key using PBKDF2 + fresh random salt
  /// for cross-device restoration. Otherwise uses the device-local master key.
  Future<String> encryptString(
    String plaintext, {
    String? passphrase,
    SecretKey? overrideKey,
  }) async {
    final SecretKey key;
    String kdfMode;
    List<int>? salt;

    if (overrideKey != null) {
      key = overrideKey;
      kdfMode = 'direct_key_v1';
    } else if (passphrase != null && passphrase.isNotEmpty) {
      salt = _randomBytes(_saltLengthBytes);
      key = await deriveKeyFromPassphrase(passphrase: passphrase, salt: salt);
      kdfMode = 'pbkdf2_hmac_sha256_v1';
    } else {
      key = await getOrCreateDeviceKey();
      kdfMode = 'device_key_v1';
    }

    final nonce = _aesGcm.newNonce();
    final secretBox = await _aesGcm.encrypt(
      utf8.encode(plaintext),
      secretKey: key,
      nonce: nonce,
    );

    final envelope = <String, dynamic>{
      'format': 'flora_enc_v1',
      'cipher': 'AES-256-GCM',
      'kdf': kdfMode,
      if (salt != null) 'salt': base64Encode(salt),
      if (salt != null) 'iterations': _pbkdf2Iterations,
      'nonce': base64Encode(secretBox.nonce),
      'ciphertext': base64Encode(secretBox.cipherText),
      'mac': base64Encode(secretBox.mac.bytes),
    };
    return jsonEncode(envelope);
  }

  /// Decrypts an encrypted envelope produced by [encryptString].
  /// Verifies the AES-256-GCM authentication tag before returning plaintext.
  /// Throws [DecryptionException] if the key/passphrase is wrong or data was tampered.
  Future<String> decryptString(
    String encryptedEnvelopeJson, {
    String? passphrase,
    SecretKey? overrideKey,
  }) async {
    try {
      final dynamic decoded = jsonDecode(encryptedEnvelopeJson);
      if (decoded is! Map<String, dynamic>) {
        throw const DecryptionException('Corrupted backup envelope structure.');
      }

      if (decoded['format'] != 'flora_enc_v1' ||
          decoded['cipher'] != 'AES-256-GCM') {
        throw const DecryptionException('Unsupported backup encryption format.');
      }

      final kdfMode = decoded['kdf'] as String?;
      final nonceB64 = decoded['nonce'] as String?;
      final cipherB64 = decoded['ciphertext'] as String?;
      final macB64 = decoded['mac'] as String?;

      if (nonceB64 == null || cipherB64 == null || macB64 == null) {
        throw const DecryptionException('Backup is missing required fields.');
      }

      final SecretKey key;
      if (overrideKey != null) {
        key = overrideKey;
      } else if (kdfMode == 'pbkdf2_hmac_sha256_v1') {
        if (passphrase == null || passphrase.isEmpty) {
          throw const DecryptionException(
            'A recovery passphrase is required to decrypt this backup.',
          );
        }
        final saltB64 = decoded['salt'] as String?;
        if (saltB64 == null) {
          throw const DecryptionException('Backup is missing KDF salt.');
        }
        final iterations = decoded['iterations'] as int? ?? _pbkdf2Iterations;
        final pbkdf2 = Pbkdf2(
          macAlgorithm: Hmac.sha256(),
          iterations: iterations,
          bits: 256,
        );
        key = await pbkdf2.deriveKey(
          secretKey: SecretKey(utf8.encode(passphrase)),
          nonce: base64Decode(saltB64),
        );
      } else if (kdfMode == 'device_key_v1') {
        key = await getOrCreateDeviceKey();
      } else {
        throw const DecryptionException('Unknown key derivation mode.');
      }

      final secretBox = SecretBox(
        base64Decode(cipherB64),
        nonce: base64Decode(nonceB64),
        mac: Mac(base64Decode(macB64)),
      );

      final clearBytes = await _aesGcm.decrypt(
        secretBox,
        secretKey: key,
      );
      return utf8.decode(clearBytes);
    } on DecryptionException {
      rethrow;
    } on SecretBoxAuthenticationError {
      throw const DecryptionException(
        'Authentication tag verification failed. Incorrect passphrase/key or tampered backup.',
      );
    } catch (e) {
      throw DecryptionException('Failed to decrypt backup: $e');
    }
  }

  Uint8List _randomBytes(int count) {
    final rng = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(count, (_) => rng.nextInt(256)),
    );
  }
}
