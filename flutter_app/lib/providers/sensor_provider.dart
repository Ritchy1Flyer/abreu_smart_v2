import 'dart:async';
import 'package:flutter/material.dart';
import '../core/app_constants.dart';
import '../models/sensor_model.dart';
import '../models/alert_model.dart';
import '../services/mqtt_service.dart';
import '../services/api_service.dart';

class SensorProvider extends ChangeNotifier {
  final MqttService _mqtt = MqttService();
  final ApiService _api = ApiService();

  // ─── Capteurs live ────────────────────────────────────────────────────────
  SensorModel _tempSensor = SensorModel.initial(SensorType.temperature);
  SensorModel _levelSensor = SensorModel.initial(SensorType.waterLevel);
  SensorModel get tempSensor => _tempSensor;
  SensorModel get levelSensor => _levelSensor;

  // ─── Seuils ───────────────────────────────────────────────────────────────
  double tempMin = AppConstants.defaultTempMin;
  double tempMax = AppConstants.defaultTempMax;
  double levelMin = AppConstants.defaultLevelMin;

  // ─── Connexion MQTT ───────────────────────────────────────────────────────
  MqttConnectionState _mqttState = MqttConnectionState.disconnected;
  MqttConnectionState get mqttState => _mqttState;
  bool get isConnected => _mqttState == MqttConnectionState.connected;

  // ─── Historique ───────────────────────────────────────────────────────────
  List<SensorHistory> _history = [];
  List<SensorHistory> get history => _history;
  bool _loadingHistory = false;
  bool get loadingHistory => _loadingHistory;

  // ─── Alertes ─────────────────────────────────────────────────────────────
  List<AlertModel> _alerts = [];
  List<AlertModel> get alerts => _alerts;
  int get unreadCount => _alerts.where((a) => !a.isRead).length;

  // ─── Subscriptions ────────────────────────────────────────────────────────
  StreamSubscription? _tempSub, _levelSub, _stateSub;
  Timer? _historyTimer;
  Timer? _latestTimer;

  SensorProvider() {
    _init();
  }

  Future<void> _init() async {
    _stateSub = _mqtt.connectionState.listen((s) {
      _mqttState = s;
      notifyListeners();
    });

    _tempSub = _mqtt.temperature.listen((v) {
      _tempSensor = _tempSensor.copyWith(value: v, updatedAt: DateTime.now());
      _checkThresholds();
      notifyListeners();
    });

    _levelSub = _mqtt.waterLevel.listen((v) {
      _levelSensor = _levelSensor.copyWith(value: v, updatedAt: DateTime.now());
      _checkThresholds();
      notifyListeners();
    });

    await refreshLatest();

    await _mqtt.connect();
    await refreshHistory();
    await refreshAlerts();

    _historyTimer = Timer.periodic(AppConstants.historyRefresh, (_) {
      refreshHistory();
    });
    _latestTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      refreshLatest();
    });
  }

  Future<void> refreshLatest() async {
    final latest = await _api.fetchLatest();
    var changed = false;

    if (latest.temperature != null && latest.temperature != _tempSensor.value) {
      _tempSensor = _tempSensor.copyWith(
        value: latest.temperature!,
        updatedAt: DateTime.now(),
      );
      changed = true;
    }

    if (latest.waterLevel != null && latest.waterLevel != _levelSensor.value) {
      _levelSensor = _levelSensor.copyWith(
        value: latest.waterLevel!,
        updatedAt: DateTime.now(),
      );
      changed = true;
    }

    if (changed) {
      _checkThresholds();
      notifyListeners();
    }
  }

  Future<void> refreshHistory() async {
    _loadingHistory = true;
    notifyListeners();
    _history = await _api.fetchHistory();
    _loadingHistory = false;
    notifyListeners();
  }

  Future<void> refreshAlerts() async {
    _alerts = await _api.fetchAlerts();
    notifyListeners();
  }

  Future<bool> saveSettings() async {
    final ok = await _api.saveConfig(
      tempMin: tempMin,
      tempMax: tempMax,
      levelMin: levelMin,
    );
    return ok;
  }

  void _checkThresholds() {
    final tStatus = _tempSensor.statusFor(tempMin: tempMin, tempMax: tempMax);
    final lStatus = _levelSensor.statusFor(levelMin: levelMin);

    if (tStatus == SensorStatus.danger || tStatus == SensorStatus.warning) {
      final alert = AlertModel.threshold(
        sensorName: 'Température',
        value: _tempSensor.value,
        unit: '°C',
        level: tStatus == SensorStatus.danger
            ? AlertLevel.danger
            : AlertLevel.warning,
      );
      _addLocalAlert(alert);
    }

    if (lStatus == SensorStatus.danger || lStatus == SensorStatus.warning) {
      final alert = AlertModel.threshold(
        sensorName: 'Niveau d\'eau',
        value: _levelSensor.value,
        unit: '%',
        level: lStatus == SensorStatus.danger
            ? AlertLevel.danger
            : AlertLevel.warning,
      );
      _addLocalAlert(alert);
    }
  }

  void _addLocalAlert(AlertModel alert) {
    // Évite les doublons dans la même minute
    final recent = _alerts.where(
      (a) =>
          a.title == alert.title &&
          DateTime.now().difference(a.timestamp).inMinutes < 5,
    );
    if (recent.isEmpty) {
      _alerts.insert(0, alert);
      notifyListeners();
    }
  }

  SensorStatus get globalStatus {
    final t = _tempSensor.statusFor(tempMin: tempMin, tempMax: tempMax);
    final l = _levelSensor.statusFor(levelMin: levelMin);
    if (t == SensorStatus.danger || l == SensorStatus.danger)
      return SensorStatus.danger;
    if (t == SensorStatus.warning || l == SensorStatus.warning)
      return SensorStatus.warning;
    return SensorStatus.normal;
  }

  @override
  void dispose() {
    _tempSub?.cancel();
    _levelSub?.cancel();
    _stateSub?.cancel();
    _historyTimer?.cancel();
    _latestTimer?.cancel();
    _mqtt.dispose();
    super.dispose();
  }
}
