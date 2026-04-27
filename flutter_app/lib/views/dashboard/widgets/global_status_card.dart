import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../../core/app_colors.dart';
import '../../../models/sensor_model.dart';
import '../../../providers/sensor_provider.dart';

class GlobalStatusCard extends StatelessWidget {
  const GlobalStatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SensorProvider>();
    final status = provider.globalStatus;

    Color color;
    IconData icon;
    String label;

    switch (status) {
      case SensorStatus.normal:
        color = AppColors.successGreen;
        icon = Icons.check_circle_rounded;
        label = 'OK';
        break;
      case SensorStatus.warning:
        color = AppColors.warningOrange;
        icon = Icons.warning_amber_rounded;
        label = 'Attention';
        break;
      case SensorStatus.danger:
        color = AppColors.dangerRed;
        icon = Icons.error_rounded;
        label = 'Critique';
        break;
      case SensorStatus.unknown:
        color = AppColors.textLight;
        icon = Icons.help_outline_rounded;
        label = 'Inconnu';
        break;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 28),
              )
              .animate(
                onPlay: (c) =>
                    status == SensorStatus.danger ? c.repeat() : null,
              )
              .then(delay: 600.ms)
              .shimmer(duration: 600.ms, color: color.withValues(alpha: 0.3)),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'État Global',
                style: TextStyle(color: AppColors.textGrey, fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${provider.tempSensor.displayValue}°C',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              Text(
                '${provider.levelSensor.displayValue}%',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryBlue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
