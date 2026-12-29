/// Core constants and domain enums for Flora.
abstract final class AppConstants {
  static const String appName = 'Flora';
  static const String tagline = 'Grow with your rhythm.';
  static const String appVersion = '3.1.0';
  static const int backupSchemaVersion = 6;
  static const String predictionAlgorithmVersion = 'wma-v1.0';
  static const String periodResearchConsentVersion = 'period-consent-v1.0';
  static const String researchConsentVersion = 'pmos-consent-v1.0';
  static const String pregnancyResearchConsentVersion =
      'pregnancy-consent-v1.0';

  // Optional Supabase Research Database configuration (anon key only;
  // NEVER embed a service-role key in Flutter).
  static const String supabaseUrl = String.fromEnvironment(
    'FLORA_SUPABASE_URL',
  );
  static const String supabaseAnonKey = String.fromEnvironment(
    'FLORA_SUPABASE_ANON_KEY',
  );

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

enum BloodColor {
  brightRed('brightRed', 'Bright Red', 'Fresh-looking red'),
  darkRed('darkRed', 'Dark Red', 'Deep or darker red'),
  pink('pink', 'Pink', 'Light pink or diluted-looking blood'),
  brown('brown', 'Brown', 'Brown or rust-coloured blood'),
  darkBrown('darkBrown', 'Dark Brown', 'Very dark brown'),
  orange('orange', 'Orange', 'Orange or orange-tinted blood'),
  grey('grey', 'Grey', 'Greyish discharge'),
  other(
    'other',
    'Other / Not Sure',
    'For colours that do not fit the options or when uncertain',
  ),
  notSure(
    'notSure',
    'Other / Not Sure',
    'For colours that do not fit the options or when uncertain',
  );

  const BloodColor(this.storageKey, this.label, this.description);
  final String storageKey;
  final String label;
  final String description;

  /// The 8 user-facing blood colour options in display order.
  static const List<BloodColor> selectableOptions = [
    brightRed,
    darkRed,
    pink,
    brown,
    darkBrown,
    orange,
    grey,
    other,
  ];

  /// Treats `other` and `notSure` as matching the "Other / Not Sure" option.
  bool matchesOption(BloodColor option) {
    if (this == option) return true;
    return (this == BloodColor.other || this == BloodColor.notSure) &&
        (option == BloodColor.other || option == BloodColor.notSure);
  }

  static BloodColor? fromKey(String? key) {
    if (key == null) return null;
    for (final value in BloodColor.values) {
      if (value.storageKey == key) return value;
    }
    return null;
  }
}

const String bloodColorHealthNote =
    'Menstrual blood can vary in colour throughout a period. Colour alone '
    'cannot determine whether something is medically wrong. If you experience '
    'unusual discharge, persistent changes, a strong unpleasant odour, severe '
    'pain, unusually heavy bleeding, or other concerning symptoms, consider '
    'speaking with a qualified healthcare professional.';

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

  /// Core symptoms shown in the Calendar Quick Logging sheet.
  static const List<SymptomType> quickLogOptions = [
    cramps,
    headache,
    bloating,
    acne,
    breastTenderness,
    backPain,
    fatigue,
    nausea,
    other,
  ];

  static SymptomType fromKey(String key) {
    return SymptomType.values.firstWhere(
      (e) => e.storageKey == key,
      orElse: () => SymptomType.other,
    );
  }
}

enum MoodType {
  happy('happy', 'Happy'),
  good('good', 'Good'),
  neutral('neutral', 'Neutral'),
  calm('calm', 'Calm'),
  energetic('energetic', 'Energetic'),
  sad('sad', 'Sad'),
  anxious('anxious', 'Anxious'),
  irritated('irritated', 'Irritated'),
  stressed('stressed', 'Stressed'),
  lowEnergy('lowEnergy', 'Low energy'),
  sensitive('sensitive', 'Sensitive'),
  tired('tired', 'Tired'),
  other('other', 'Other');

  const MoodType(this.storageKey, this.label);
  final String storageKey;
  final String label;

  /// Core moods shown in the Calendar Quick Logging sheet.
  static const List<MoodType> quickLogOptions = [
    happy,
    good,
    neutral,
    sad,
    anxious,
    irritated,
    stressed,
    lowEnergy,
  ];

  /// Label displayed in quick-logging interfaces.
  String get quickLogLabel =>
      this == MoodType.irritated ? 'Irritable' : label;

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
