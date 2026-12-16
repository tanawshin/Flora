import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure key/value storage backed by FlutterSecureStorage on Android and Windows,
/// with an in-memory fallback for headless unit/widget tests where platform channels
/// are unavailable.
abstract class SecureStorageService {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
  Future<void> deleteAll();
}

class PlatformSecureStorageService implements SecureStorageService {
  PlatformSecureStorageService([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(),
              wOptions: WindowsOptions(),
            );

  final FlutterSecureStorage _storage;
  final Map<String, String> _fallbackMemory = {};

  @override
  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } on MissingPluginException {
      return _fallbackMemory[key];
    } on PlatformException {
      return _fallbackMemory[key];
    }
  }

  @override
  Future<void> write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } on MissingPluginException {
      _fallbackMemory[key] = value;
    } on PlatformException {
      _fallbackMemory[key] = value;
    }
  }

  @override
  Future<void> delete(String key) async {
    try {
      await _storage.delete(key: key);
    } on MissingPluginException {
      _fallbackMemory.remove(key);
    } on PlatformException {
      _fallbackMemory.remove(key);
    }
  }

  @override
  Future<void> deleteAll() async {
    try {
      await _storage.deleteAll();
    } on MissingPluginException {
      _fallbackMemory.clear();
    } on PlatformException {
      _fallbackMemory.clear();
    }
  }
}

class InMemorySecureStorageService implements SecureStorageService {
  final Map<String, String> _store = {};

  @override
  Future<String?> read(String key) async => _store[key];

  @override
  Future<void> write(String key, String value) async => _store[key] = value;

  @override
  Future<void> delete(String key) async => _store.remove(key);

  @override
  Future<void> deleteAll() async => _store.clear();
}

/// Helper to generate cryptographically secure random bytes encoded as base64.
String generateRandomBase64Key(int lengthBytes) {
  final rng = Random.secure();
  final bytes = List<int>.generate(lengthBytes, (_) => rng.nextInt(256));
  return base64Encode(bytes);
}
