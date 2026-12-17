import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'package:flora/core/constants/app_constants.dart';
import 'package:flora/core/errors/flora_exceptions.dart';
import 'package:flora/core/security/encryption_service.dart';
import 'package:flora/core/security/secure_storage_service.dart';
import 'package:flora/core/utils/date_utils.dart';
import 'package:flora/data/database/app_database.dart';
import 'package:flora/data/repositories/period_repository.dart';
import 'package:flora/data/repositories/prediction_repository.dart';
import 'package:flora/data/repositories/profile_repository.dart';
import 'package:flora/data/repositories/sync_repository.dart';
import 'package:flora/data/services/auth_service.dart';
import 'package:flora/data/services/drive_sync_service.dart';

void main() {
  test(
      'Test 10: Two-device sync merges parent & child records cleanly, propagates tombstones, and avoids duplicate children',
      () async {
    final dbA = AppDatabase.inMemory();
    final dbB = AppDatabase.inMemory();

    final profileA = ProfileRepository(dbA);
    final predA = PredictionRepository(dbA);
    final periodA = PeriodRepository(dbA, profileA, predA);
    final syncA = SyncRepository(dbA, profileA, predA);

    final profileB = ProfileRepository(dbB);
    final predB = PredictionRepository(dbB);
    final periodB = PeriodRepository(dbB, profileB, predB);
    final syncB = SyncRepository(dbB, profileB, predB);

    try {
      // Device A logs Oct 1-5 and Nov 1-5
      final pOctId = await periodA.logDateRange(
        startDate: DateTime(2026, 10, 1),
        endDate: DateTime(2026, 10, 5),
      );
      await periodA.logDateRange(
        startDate: DateTime(2026, 11, 1),
        endDate: DateTime(2026, 11, 5),
      );

      // Device B logs an independent period in Dec 1-5
      await periodB.logDateRange(
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 5),
      );

      // Sync A -> B
      final payloadFromA = await syncA.buildBackupPayload();
      await syncB.mergeBackupPayload(payloadFromA);

      // Device B should now have Oct, Nov, Dec periods (3 total) and 15 daily records
      expect((await periodB.getAllPeriodsWithDays()).length, 3);
      expect((await periodB.getAllActiveDailyRecords()).length, 15);

      // Device A deletes Oct 1-5 (creates tombstone)
      await periodA.deletePeriod(pOctId);
      final updatedPayloadFromA = await syncA.buildBackupPayload();
      await syncB.mergeBackupPayload(updatedPayloadFromA);

      // Tombstone propagated to Device B; Dec 1-5 on Device B is preserved!
      final periodsB = await periodB.getAllPeriodsWithDays();
      final daysB = await periodB.getAllActiveDailyRecords();
      expect(periodsB.length, 2);
      expect(daysB.length, 10);
      expect(
        periodsB.any((p) => p.startDate == DateTime(2026, 12, 1)),
        isTrue,
      );

      // Sync B -> A so A also receives Dec 1-5
      final payloadFromB = await syncB.buildBackupPayload();
      await syncA.mergeBackupPayload(payloadFromB);
      expect((await periodA.getAllPeriodsWithDays()).length, 2);
      expect((await periodA.getAllActiveDailyRecords()).length, 10);
    } finally {
      await dbA.close();
      await dbB.close();
    }
  });

  test('Test 11: Calendar dates never shift across DST or ISO serialization', () {
    // US DST transition dates in 2026: March 8 (spring forward) and Nov 1 (fall back)
    final springStart = FloraDateUtils.parseIsoDate('2026-03-07');
    final springNext = FloraDateUtils.addDays(springStart, 3);
    expect(FloraDateUtils.toIsoDate(springNext), '2026-03-10');
    expect(FloraDateUtils.daysBetween(springStart, springNext), 3);

    final fallStart = FloraDateUtils.parseIsoDate('2026-10-31');
    final fallNext = FloraDateUtils.addDays(fallStart, 5);
    expect(FloraDateUtils.toIsoDate(fallNext), '2026-11-05');
    expect(FloraDateUtils.daysBetween(fallStart, fallNext), 5);

    final range = FloraDateUtils.inclusiveRange(
      DateTime(2026, 10, 31),
      DateTime(2026, 11, 3),
    );
    expect(range.map(FloraDateUtils.toIsoDate).toList(), [
      '2026-10-31',
      '2026-11-01',
      '2026-11-02',
      '2026-11-03',
    ]);
  });

  test('Test 12: AES-256-GCM encryption verifies tags and rejects wrong keys or tampering',
      () async {
    final storageA = InMemorySecureStorageService();
    final storageB = InMemorySecureStorageService();
    final cryptoA = EncryptionService(storageA);
    final cryptoB = EncryptionService(storageB);

    const secretPayload = '{"periods":[{"id":"abc","startDate":"2026-10-01"}]}';

    // 1. Device-key encryption uses unique nonces and rejects other device keys
    final enc1 = await cryptoA.encryptString(secretPayload);
    final enc2 = await cryptoA.encryptString(secretPayload);
    final map1 = jsonDecode(enc1) as Map<String, dynamic>;
    final map2 = jsonDecode(enc2) as Map<String, dynamic>;
    expect(map1['nonce'], isNot(equals(map2['nonce'])));

    expect(await cryptoA.decryptString(enc1), secretPayload);
    await expectLater(
      () => cryptoB.decryptString(enc1),
      throwsA(isA<DecryptionException>()),
    );

    // 2. Recovery passphrase encryption works cross-device, rejects wrong passphrase
    final encPass = await cryptoA.encryptString(
      secretPayload,
      passphrase: 'lavender-garden-passphrase',
    );
    expect(
      await cryptoB.decryptString(
        encPass,
        passphrase: 'lavender-garden-passphrase',
      ),
      secretPayload,
    );
    await expectLater(
      () => cryptoB.decryptString(encPass, passphrase: 'wrong-passphrase'),
      throwsA(isA<DecryptionException>()),
    );

    // 3. Tampered ciphertext fails AES-GCM authentication tag verification
    final tampered = jsonDecode(encPass) as Map<String, dynamic>;
    final cipherBytes = base64Decode(tampered['ciphertext'] as String);
    cipherBytes[0] = cipherBytes[0] ^ 0xFF;
    tampered['ciphertext'] = base64Encode(cipherBytes);

    await expectLater(
      () => cryptoB.decryptString(
        jsonEncode(tampered),
        passphrase: 'lavender-garden-passphrase',
      ),
      throwsA(isA<DecryptionException>()),
    );
  });

  test('Plain JSON history export and import work without encryption or decryption',
      () async {
    final dbA = AppDatabase.inMemory();
    final dbB = AppDatabase.inMemory();
    final storage = InMemorySecureStorageService();

    final profileA = ProfileRepository(dbA);
    final predA = PredictionRepository(dbA);
    final periodA = PeriodRepository(dbA, profileA, predA);
    final syncA = SyncRepository(dbA, profileA, predA);
    final serviceA = DriveSyncService(
      authService: GoogleAuthService(storage),
      encryptionService: EncryptionService(storage),
      syncRepository: syncA,
    );

    final profileB = ProfileRepository(dbB);
    final predB = PredictionRepository(dbB);
    final periodB = PeriodRepository(dbB, profileB, predB);
    final syncB = SyncRepository(dbB, profileB, predB);
    final serviceB = DriveSyncService(
      authService: GoogleAuthService(storage),
      encryptionService: EncryptionService(storage),
      syncRepository: syncB,
    );

    try {
      await periodA.logDateRange(
        startDate: DateTime(2026, 11, 1),
        endDate: DateTime(2026, 11, 5),
        bloodColor: BloodColor.pink,
      );
      final plainJson = await serviceA.exportPlaintextJson();
      expect(plainJson, contains('"2026-11-01"'));
      expect(plainJson, contains('"pink"'));
      expect(plainJson, isNot(contains('flora_enc_v1')));

      await serviceB.importHistoryJson(plainJson);
      final importedPeriods = await periodB.getAllPeriodsWithDays();
      expect(importedPeriods.length, 1);
      expect(importedPeriods.first.startDate, DateTime(2026, 11, 1));
      final importedDays = await periodB.getAllActiveDailyRecords();
      expect(importedDays.length, 5);
      expect(
        importedDays.every((d) => d.bloodColor == BloodColor.pink.storageKey),
        isTrue,
      );
    } finally {
      await dbA.close();
      await dbB.close();
    }
  });

  test('GoogleAuthService imports installed and web OAuth JSON credentials',
      () async {
    final storage = InMemorySecureStorageService();
    final auth = GoogleAuthService(storage);

    await auth.importOAuthClientJson(
      jsonEncode({
        'installed': {
          'client_id': '123-desktop.apps.googleusercontent.com',
          'client_secret': 'test-secret',
        },
        'web': {
          'client_id': '123-web.apps.googleusercontent.com',
        },
      }),
    );

    expect(
      await auth.getWindowsClientId(),
      '123-desktop.apps.googleusercontent.com',
    );
    expect(await auth.getWindowsClientSecret(), 'test-secret');
    expect(
      await auth.getAndroidServerClientId(),
      '123-web.apps.googleusercontent.com',
    );
  });

  test('Database v1 -> v2 migration preserves existing records and adds bloodColor',
      () async {
    final tempDir = Directory.systemTemp.createTempSync('flora_mig_test_');
    final dbFile = File('${tempDir.path}/flora_v1.sqlite');

    // Create a schema v1 SQLite database WITHOUT blood_color column.
    final rawDb = sqlite.sqlite3.open(dbFile.path);
    rawDb.execute('''
      CREATE TABLE user_profiles (
        id TEXT NOT NULL PRIMARY KEY,
        display_name TEXT,
        email TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        preferred_cycle_length INTEGER,
        preferred_bleeding_duration INTEGER,
        onboarding_completed INTEGER NOT NULL DEFAULT 0,
        theme_preference TEXT NOT NULL DEFAULT 'light'
      );
      CREATE TABLE menstrual_periods (
        id TEXT NOT NULL PRIMARY KEY,
        start_date TEXT NOT NULL,
        end_date TEXT,
        flow_intensity TEXT,
        notes TEXT,
        entry_method TEXT NOT NULL,
        is_ongoing INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER
      );
      CREATE TABLE daily_bleeding_records (
        id TEXT NOT NULL PRIMARY KEY,
        period_id TEXT,
        date TEXT NOT NULL,
        flow_intensity TEXT,
        bleeding_status TEXT NOT NULL,
        notes TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER
      );
      CREATE TABLE daily_symptoms (
        id TEXT NOT NULL PRIMARY KEY,
        date TEXT NOT NULL,
        symptom_type TEXT NOT NULL,
        severity INTEGER NOT NULL DEFAULT 3,
        notes TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER
      );
      CREATE TABLE mood_records (
        id TEXT NOT NULL PRIMARY KEY,
        date TEXT NOT NULL,
        mood TEXT NOT NULL,
        intensity INTEGER NOT NULL DEFAULT 3,
        notes TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER
      );
      CREATE TABLE daily_notes (
        id TEXT NOT NULL PRIMARY KEY,
        date TEXT NOT NULL,
        content TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER
      );
      CREATE TABLE prediction_histories (
        id TEXT NOT NULL PRIMARY KEY,
        generated_at INTEGER NOT NULL,
        predicted_next_period_date TEXT,
        predicted_cycle_length INTEGER,
        predicted_bleeding_duration INTEGER,
        earliest_estimated_date TEXT,
        latest_estimated_date TEXT,
        variability TEXT NOT NULL,
        confidence_level TEXT NOT NULL,
        algorithm_version TEXT NOT NULL,
        valid_cycle_count INTEGER NOT NULL DEFAULT 0
      );
      CREATE TABLE sync_metadata (
        id TEXT NOT NULL PRIMARY KEY,
        device_id TEXT NOT NULL,
        last_successful_sync INTEGER,
        remote_file_id TEXT,
        remote_revision TEXT,
        local_revision INTEGER NOT NULL DEFAULT 0,
        sync_status TEXT NOT NULL,
        updated_at INTEGER NOT NULL
      );
      PRAGMA user_version = 1;
    ''');
    final nowEpoch = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
    rawDb.execute(
      "INSERT INTO menstrual_periods VALUES ('p1', '2026-07-01', '2026-07-03', 'medium', 'Existing v1 note', 'dateRange', 0, $nowEpoch, $nowEpoch, NULL);",
    );
    rawDb.execute(
      "INSERT INTO daily_bleeding_records VALUES ('d1', 'p1', '2026-07-01', 'medium', 'actualBleeding', NULL, $nowEpoch, $nowEpoch, NULL);",
    );
    rawDb.close();

    final upgradedDb = AppDatabase(NativeDatabase(dbFile));
    try {
      final periodRepo = PeriodRepository(
        upgradedDb,
        ProfileRepository(upgradedDb),
        PredictionRepository(upgradedDb),
      );
      final existing = await periodRepo.getAllActiveDailyRecords();
      expect(existing.length, 1);
      expect(existing.first.date, '2026-07-01');
      expect(existing.first.bloodColor, isNull);

      await periodRepo.logIndividualDay(
        date: DateTime(2026, 7, 4),
        bloodColor: BloodColor.darkRed,
      );
      final updated = await periodRepo.getAllActiveDailyRecords();
      expect(updated.length, 2);
      expect(updated.last.bloodColor, BloodColor.darkRed.storageKey);
    } finally {
      await upgradedDb.close();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    }
  });
}
