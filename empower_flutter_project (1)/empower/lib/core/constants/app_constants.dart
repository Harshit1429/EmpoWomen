/// Central place for every constant used across EmpoWer.
class AppConstants {
  AppConstants._();

  static const String appName = 'EmpoWer';
  static const String appVersion = '2.0.0';

  // Emergency numbers (India defaults - editable in Settings)
  static const String policeNumber = '100';
  static const String womenHelpline = '1091';
  static const String ambulanceNumber = '108';
  static const String fireNumber = '101';
  static const String nationalEmergencyNumber = '112';
  static const String childHelpline = '1098';

  static const Map<String, String> emergencyServices = {
    'Police': policeNumber,
    'Women Helpline': womenHelpline,
    'Ambulance': ambulanceNumber,
    'Fire Brigade': fireNumber,
    'National Emergency': nationalEmergencyNumber,
    'Child Helpline': childHelpline,
  };

  // Shake detection
  static const double defaultShakeThreshold = 15.0;
  static const int shakesRequiredToTrigger = 3;
  static const int shakeWindowMillis = 1500;
  static const int sosCountdownSeconds = 5;

  // Location
  static const int locationUpdateIntervalSeconds = 10;
  static const double locationDistanceFilterMeters = 15;
  static const int liveShareDurationMinutesDefault = 30;

  // Firestore collections
  static const String usersCollection = 'users';
  static const String contactsSubcollection = 'trusted_contacts';
  static const String sosAlertsCollection = 'sos_alerts';
  static const String incidentsCollection = 'incident_reports';
  static const String liveLocationCollection = 'live_locations';
  static const String settingsSubcollection = 'settings';

  // Storage paths
  static const String evidenceAudioPath = 'evidence/audio';
  static const String evidenceVideoPath = 'evidence/video';
  static const String profileImagePath = 'profile_images';

  // Voice activation
  static const List<String> defaultVoiceTriggerPhrases = [
    'help me',
    'save me',
    'emergency',
  ];

  // Hive box names
  static const String hiveSettingsBox = 'settings_box';
  static const String hiveContactsCacheBox = 'contacts_cache_box';
}
