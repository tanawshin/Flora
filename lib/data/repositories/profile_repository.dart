import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../database/app_database.dart';

class ProfileRepository {
  ProfileRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();
  static const String defaultProfileId = 'primary_profile';

  Stream<UserProfile?> watchProfile() {
    return (_db.select(_db.userProfiles)..limit(1)).watchSingleOrNull();
  }

  Future<UserProfile?> getProfile() {
    return (_db.select(_db.userProfiles)..limit(1)).getSingleOrNull();
  }

  Future<UserProfile> ensureProfile() async {
    final existing = await getProfile();
    if (existing != null) return existing;

    final now = DateTime.now().toUtc();
    final id = defaultProfileId;
    await _db.into(_db.userProfiles).insert(
          UserProfilesCompanion.insert(
            id: id,
            createdAt: now,
            updatedAt: now,
            onboardingCompleted: const Value(false),
            themePreference: Value(ThemePreference.light.storageKey),
          ),
        );
    return (await getProfile())!;
  }

  Future<void> updateProfile({
    String? displayName,
    String? email,
    int? preferredCycleLength,
    int? preferredBleedingDuration,
    bool? onboardingCompleted,
    ThemePreference? themePreference,
    bool clearEmail = false,
  }) async {
    final current = await ensureProfile();
    final now = DateTime.now().toUtc();
    await (_db.update(_db.userProfiles)..where((t) => t.id.equals(current.id)))
        .write(
      UserProfilesCompanion(
        displayName:
            displayName != null ? Value(displayName) : const Value.absent(),
        email: clearEmail
            ? const Value(null)
            : (email != null ? Value(email) : const Value.absent()),
        preferredCycleLength: preferredCycleLength != null
            ? Value(preferredCycleLength)
            : const Value.absent(),
        preferredBleedingDuration: preferredBleedingDuration != null
            ? Value(preferredBleedingDuration)
            : const Value.absent(),
        onboardingCompleted: onboardingCompleted != null
            ? Value(onboardingCompleted)
            : const Value.absent(),
        themePreference: themePreference != null
            ? Value(themePreference.storageKey)
            : const Value.absent(),
        updatedAt: Value(now),
      ),
    );
  }

  /// Ensures a sync metadata row exists with a persistent deviceId.
  Future<SyncMetadataTableData> ensureSyncMetadata() async {
    final existing = await (_db.select(_db.syncMetadataTable)..limit(1))
        .getSingleOrNull();
    if (existing != null) return existing;

    final now = DateTime.now().toUtc();
    final row = SyncMetadataTableCompanion.insert(
      id: 'primary_sync',
      deviceId: _uuid.v4(),
      localRevision: const Value(0),
      syncStatus: SyncStatus.notConnected.storageKey,
      updatedAt: now,
    );
    await _db.into(_db.syncMetadataTable).insert(row);
    return (await (_db.select(_db.syncMetadataTable)..limit(1))
        .getSingle());
  }

  Future<void> bumpLocalRevision() async {
    final meta = await ensureSyncMetadata();
    await (_db.update(_db.syncMetadataTable)..where((t) => t.id.equals(meta.id)))
        .write(
      SyncMetadataTableCompanion(
        localRevision: Value(meta.localRevision + 1),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }
}
