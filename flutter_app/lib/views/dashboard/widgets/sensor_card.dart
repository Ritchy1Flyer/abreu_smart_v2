import 'package:flutter/material.dart';
import 'package:liquid_progress_indicator_v2/liquid_progress_indicator.dart';
import 'package:provider/provider.dart';
import '../../../core/app_colors.dart';
import '../../../models/sensor_model.dart';
import '../../../providers/sensor_provider.dart';
import 'wave_clipper.dart';

class SensorCard extends StatelessWidget {
  final SensorType type;
  const SensorCard({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SensorProvider>();
    final data = type == SensorType.temperature
        ? provider.tempSensor
        : provider.levelSensor;
    final status = type == SensorType.temperature
        ? data.statusFor(tempMin: provider.tempMin, tempMax: provider.tempMax)
        : data.statusFor(levelMin: provider.levelMin);
    final isTemp = type == SensorType.temperature;

    Color statusColor;
    switch (status) {
      case SensorStatus.warning:
        statusColor = AppColors.warningOrange;
        break;
      case SensorStatus.danger:
        statusColor = AppColors.dangerRed;
        break;
      default:
        statusColor = AppColors.successGreen;
    }

    return Container(
      height: 185,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Fond vague température
            if (isTemp)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 70,
                child: ClipPath(
                  clipper: WaveClipper(),
                  child: Container(
                    color: AppColors.primaryBlue.withValues(alpha: 0.15),
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  // Titre + badge statut
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        data.title,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          data.statusTextFor(
                            tempMin: provider.tempMin,
                            tempMax: provider.tempMax,
                            levelMin: provider.levelMin,
                          ),
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Center(
                      child: isTemp
                          ? _buildTempContent(data, statusColor)
                          : _buildLevelContent(data, statusColor),
                    ),
                  ),
                  // Horodatage
                  Text(
                    _formatTime(data.updatedAt),
                    style: const TextStyle(
                      color: AppColors.textLight,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTempContent(SensorModel data, Color statusColor) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.thermostat_rounded, color: statusColor, size: 26),
        const SizedBox(height: 4),
        RichText(
          text: TextSpan(
            style: const TextStyle(color: AppColors.textDark),
            children: [
              TextSpan(
                text: data.displayValue,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const TextSpan(
                text: '°C',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  height: 1.8,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLevelContent(SensorModel data, Color statusColor) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: 82,
          width: 82,
          child: LiquidCircularProgressIndicator(
            value: data.levelPercentage ?? 0.0,
            valueColor: AlwaysStoppedAnimation(statusColor),
            backgroundColor: Colors.white,
            borderColor: Colors.grey.shade200,
            borderWidth: 3.5,
            direction: Axis.vertical,
            center: Text(
              '${data.displayValue}%',
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 10) return 'À l\'instant';
    if (diff.inSeconds < 60) return 'Il y a ${diff.inSeconds}s';
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
