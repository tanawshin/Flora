/// Core constants and domain enums for Flora.
abstract final class AppConstants {
  static const String appName = 'Flora';
  static const String tagline = 'Grow with your rhythm.';
  static const String appVersion = '1.0.0';
  static const int backupSchemaVersion = 1;
  static const String predictionAlgorithmVersion = 'wma-v1.0';

  // Google Drive synchronization constants
  static const String driveAppDataScope =
      'https://www.googleapis.com/auth/drive.appdata';
  static const String backupFileName = 'flora_backup.enc';

  // Optional build-time OAuth client IDs (never hardcode client secrets).
  // Users or packagers can pass via --dart-define or configure in Settings.
  static const String windowsOAuthClientId = String.fromEnvironment(
    'FLORA_WINDOWS_OAUTH_CLIENT_ID',
  );
  static const String windowsOAuthClientSecret = String.fromEnvironment(
    'FLORA_WINDOWS_OAUTH_CLIENT_SECRET',
  );
  static const String androidServerClientId = String.fromEnvironment(
    'FLORA_ANDROID_SERVER_CLIENT_ID',
  );

  // Prediction bounds
  static const int minPlausibleCycleDays = 15;
  static const int maxPlausibleCycleDays = 65;
  static const List<double> wmaWeights = [0.05, 0.10, 0.15, 0.20, 0.22, 0.28];
}

enum EntryMethod {
  individual('individual', 'Individual Days'),
  dateRange('dateRange', 'Date Range');

  const EntryMethod(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static EntryMethod fromKey(String key) {
    return EntryMethod.values.firstWhere(
      (e) => e.storageKey == key,
      orElse: () => EntryMethod.individual,
    );
  }
}

enum BleedingStatus {
  actualBleeding('actualBleeding', 'Actual Bleeding'),
  spotting('spotting', 'Spotting');

  const BleedingStatus(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static BleedingStatus fromKey(String key) {
    return BleedingStatus.values.firstWhere(
      (e) => e.storageKey == key,
      orElse: () => BleedingStatus.actualBleeding,
    );
  }
}

enum FlowIntensity {
  light('light', 'Light'),
  medium('medium', 'Medium'),
  heavy('heavy', 'Heavy');

  const FlowIntensity(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static FlowIntensity? fromKey(String? key) {
    if (key == null) return null;
    for (final value in FlowIntensity.values) {
      if (value.storageKey == key) return value;
    }
    return null;
  }
}

enum SymptomType {
  cramps('cramps', 'Cramps'),
  headache('headache', 'Headache'),
  bloating('bloating', 'Bloating'),
  breastTenderness('breastTenderness', 'Breast tenderness'),
  fatigue('fatigue', 'Fatigue'),
  acne('acne', 'Acne'),
  backPain('backPain', 'Back pain'),
  nausea('nausea', 'Nausea'),
  moodChanges('moodChanges', 'Mood changes'),
  foodCravings('foodCravings', 'Food cravings'),
  other('other', 'Other');

  const SymptomType(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static SymptomType fromKey(String key) {
    return SymptomType.values.firstWhere(
      (e) => e.storageKey == key,
      orElse: () => SymptomType.other,
    );
  }
}

enum MoodType {
  happy('happy', 'Happy'),
  calm('calm', 'Calm'),
  energetic('energetic', 'Energetic'),
  sad('sad', 'Sad'),
  anxious('anxious', 'Anxious'),
  irritated('irritated', 'Irritated'),
  sensitive('sensitive', 'Sensitive'),
  tired('tired', 'Tired'),
  other('other', 'Other');

  const MoodType(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static MoodType fromKey(String key) {
    return MoodType.values.firstWhere(
      (e) => e.storageKey == key,
      orElse: () => MoodType.calm,
    );
  }
}

enum SyncStatus {
  notConnected('notConnected', 'Not connected'),
  connected('connected', 'Connected'),
  syncing('syncing', 'Syncing'),
  synced('synced', 'Synced successfully'),
  failed('failed', 'Sync failed'),
  signInRequired('signInRequired', 'Sign-in required');

  const SyncStatus(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static SyncStatus fromKey(String key) {
    return SyncStatus.values.firstWhere(
      (e) => e.storageKey == key,
      orElse: () => SyncStatus.notConnected,
    );
  }
}

enum ThemePreference {
  light('light', 'Warm Lavender (Light)'),
  dark('dark', 'Twilight Violet (Dark)'),
  system('system', 'Follow System');

  const ThemePreference(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static ThemePreference fromKey(String? key) {
    for (final value in ThemePreference.values) {
      if (value.storageKey == key) return value;
    }
    return ThemePreference.light;
  }
}
