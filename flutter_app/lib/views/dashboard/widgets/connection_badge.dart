import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../../core/app_colors.dart';
import '../../../services/mqtt_service.dart';
import '../../../providers/sensor_provider.dart';

class ConnectionBadge extends StatelessWidget {
  const ConnectionBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SensorProvider>().mqttState;

    Color color;
    String label;
    bool pulse = false;

    switch (state) {
      case MqttConnectionState.connected:
        color = AppColors.connected;
        label = 'En ligne';
        pulse = true;
        break;
      case MqttConnectionState.connecting:
        color = AppColors.connecting;
        label = 'Connexion...';
        break;
      case MqttConnectionState.disconnected:
        color = AppColors.disconnected;
        label = 'Hors ligne';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              )
              .animate(onPlay: (c) => pulse ? c.repeat() : null)
              .then(delay: 800.ms)
              .fadeOut(duration: 400.ms)
              .then()
              .fadeIn(duration: 400.ms),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
