import 'dart:async';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import '../core/app_constants.dart';

enum MqttConnectionState { disconnected, connecting, connected }

class MqttService {
  MqttServerClient? _client;
  StreamSubscription? _updatesSub;
  final _connectionStateController =
      StreamController<MqttConnectionState>.broadcast();
  final _temperatureController = StreamController<double>.broadcast();
  final _waterLevelController = StreamController<double>.broadcast();

  Stream<MqttConnectionState> get connectionState =>
      _connectionStateController.stream;
  Stream<double> get temperature => _temperatureController.stream;
  Stream<double> get waterLevel => _waterLevelController.stream;

  MqttConnectionState _state = MqttConnectionState.disconnected;
  MqttConnectionState get state => _state;
  bool _isConnecting = false;
  String? _sessionClientId;

  Future<void> connect() async {
    if (_isConnecting || _state == MqttConnectionState.connected) return;
    _isConnecting = true;
    _setState(MqttConnectionState.connecting);

    _sessionClientId ??=
        '${AppConstants.mqttClientId}_${DateTime.now().millisecondsSinceEpoch}';

    _client = MqttServerClient(AppConstants.mqttHost, _sessionClientId!)
      ..port = AppConstants.mqttPort
      ..keepAlivePeriod = 20
      ..onDisconnected = _onDisconnected
      ..onConnected = _onConnected
      ..onSubscribed = _onSubscribed
      ..logging(on: false);

    _client!.connectionMessage = MqttConnectMessage()
        .withClientIdentifier(_sessionClientId!)
        .withWillQos(MqttQos.atLeastOnce)
        .startClean();

    try {
      await _client!.connect();
    } catch (e) {
      _setState(MqttConnectionState.disconnected);
      _client!.disconnect();
      _isConnecting = false;
      _scheduleReconnect();
      return;
    }

    if (_client!.connectionStatus!.state == MqttConnectionState.connected) {
      _subscribeToTopics();
      _listenToMessages();
    } else {
      _setState(MqttConnectionState.disconnected);
      _scheduleReconnect();
    }
    _isConnecting = false;
  }

  void _subscribeToTopics() {
    _client!.subscribe(AppConstants.topicTemperature, MqttQos.atLeastOnce);
    _client!.subscribe(AppConstants.topicWaterLevel, MqttQos.atLeastOnce);
  }

  void _listenToMessages() {
    _updatesSub?.cancel();
    _updatesSub = _client!.updates!.listen((
      List<MqttReceivedMessage<MqttMessage?>>? messages,
    ) {
      if (messages == null) return;
      for (final msg in messages) {
        final recMsg = msg.payload as MqttPublishMessage;
        final payload = MqttPublishPayload.bytesToStringAsString(
          recMsg.payload.message,
        );
        final value = double.tryParse(payload.trim());
        if (value == null) continue;

        if (msg.topic == AppConstants.topicTemperature) {
          _temperatureController.add(value);
        } else if (msg.topic == AppConstants.topicWaterLevel) {
          _waterLevelController.add(value);
        }
      }
    });
  }

  void _onConnected() {
    _setState(MqttConnectionState.connected);
  }

  void _onDisconnected() {
    _setState(MqttConnectionState.disconnected);
    _scheduleReconnect();
  }

  void _onSubscribed(String topic) {}

  void _setState(MqttConnectionState s) {
    _state = s;
    _connectionStateController.add(s);
  }

  void _scheduleReconnect() {
    Future.delayed(AppConstants.reconnectDelay, () {
      if (_state == MqttConnectionState.disconnected && !_isConnecting) {
        connect();
      }
    });
  }

  void disconnect() {
    _client?.disconnect();
  }

  void dispose() {
    disconnect();
    _updatesSub?.cancel();
    _connectionStateController.close();
    _temperatureController.close();
    _waterLevelController.close();
  }
}
