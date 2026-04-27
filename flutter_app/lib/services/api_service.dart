import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/app_constants.dart';
import '../models/sensor_model.dart';
import '../models/alert_model.dart';

class ApiService {
  final _base = AppConstants.apiBaseUrl.trim();

  Future<({double? temperature, double? waterLevel})> fetchLatest() async {
    try {
      final uri = Uri.parse('$_base${AppConstants.apiLatest}');
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) {
        return (temperature: null, waterLevel: null);
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return (
        temperature: (data['temperature'] as num?)?.toDouble(),
        waterLevel: (data['water_level'] as num?)?.toDouble(),
      );
    } catch (_) {
      return (temperature: null, waterLevel: null);
    }
  }

  // ─── Historique capteurs ─────────────────────────────────────────────────
  Future<List<SensorHistory>> fetchHistory({int hours = 24}) async {
    try {
      final uri = Uri.parse('$_base${AppConstants.apiHistory}?hours=$hours');
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return _mockHistory();
      final list = jsonDecode(res.body) as List;
      return list
          .map((e) => SensorHistory.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return _mockHistory();
    }
  }

  // ─── Alertes ─────────────────────────────────────────────────────────────
  Future<List<AlertModel>> fetchAlerts() async {
    try {
      final uri = Uri.parse('$_base${AppConstants.apiAlerts}');
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return _mockAlerts();
      final list = jsonDecode(res.body) as List;
      return list
          .map((e) => AlertModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return _mockAlerts();
    }
  }

  // ─── Sauvegarder config seuils ───────────────────────────────────────────
  Future<bool> saveConfig({
    required double tempMin,
    required double tempMax,
    required double levelMin,
  }) async {
    try {
      final uri = Uri.parse('$_base${AppConstants.apiConfig}');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'temp_min': tempMin,
              'temp_max': tempMax,
              'level_min': levelMin,
            }),
          )
          .timeout(const Duration(seconds: 10));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ─── Données simulées (fallback si backend non démarré) ──────────────────
  List<SensorHistory> _mockHistory() {
    final now = DateTime.now();
    final rng = <SensorHistory>[];
    for (int i = 23; i >= 0; i--) {
      rng.add(
        SensorHistory(
          timestamp: now.subtract(Duration(hours: i)),
          temperature: 22.0 + (i % 5) * 0.8,
          waterLevel: 70.0 - i * 0.5,
        ),
      );
    }
    return rng;
  }

  List<AlertModel> _mockAlerts() => [
    AlertModel(
      id: '1',
      title: 'Température haute (Bâtiment A)',
      message: 'Valeur mesurée : 31.2°C — seuil max : 28°C',
      timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
      level: AlertLevel.warning,
    ),
    AlertModel(
      id: '2',
      title: 'Niveau d\'eau bas (Réservoir)',
      message: 'Valeur mesurée : 15% — seuil min : 20%',
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      level: AlertLevel.danger,
    ),
    AlertModel(
      id: '3',
      title: 'Connexion rétablie',
      message: 'L\'ESP32 s\'est reconnecté au broker MQTT',
      timestamp: DateTime.now().subtract(const Duration(hours: 6)),
      level: AlertLevel.info,
      isRead: true,
    ),
  ];
}
