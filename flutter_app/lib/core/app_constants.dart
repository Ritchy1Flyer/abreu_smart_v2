class AppConstants {
  // ─── MQTT ────────────────────────────────────────────────────────────────
  // En développement local :
  //   - Émulateur Android  → "10.0.2.2"
  //   - Vrai téléphone WiFi → IP locale de ta machine (ex: "192.168.1.10")
  //   - iOS Simulator      → "localhost"
  static const String mqttHost = '10.102.204.248';
  static const int mqttPort = 1883;
  static const String mqttClientId = 'flutter_abreusmart';

  // Topics MQTT
  static const String topicTemperature = 'poulailler/temperature';
  static const String topicWaterLevel = 'poulailler/niveau_eau';
  static const String topicStatus = 'poulailler/status';

  // ─── API REST ─────────────────────────────────────────────────────────────
  static const String apiBaseUrl = 'http://10.102.204.248:8000';
  static const String apiHistory = '/api/history';
  static const String apiAlerts = '/api/alerts';
  static const String apiConfig = '/api/config';
  static const String apiLatest = '/api/latest';

  // ─── SEUILS PAR DÉFAUT ────────────────────────────────────────────────────
  static const double defaultTempMin = 20.0;
  static const double defaultTempMax = 28.0;
  static const double defaultLevelMin = 20.0;

  // ─── TIMING ───────────────────────────────────────────────────────────────
  static const Duration reconnectDelay = Duration(seconds: 5);
  static const Duration historyRefresh = Duration(minutes: 5);
}
