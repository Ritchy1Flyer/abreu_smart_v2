import 'package:flutter/material.dart';
import '../../../core/app_colors.dart';
import '../../../models/alert_model.dart';

class AlertCard extends StatelessWidget {
  final AlertModel alert;
  const AlertCard({super.key, required this.alert});

  @override
  Widget build(BuildContext context) {
    Color borderColor;
    Color iconColor;
    IconData icon;

    switch (alert.level) {
      case AlertLevel.danger:
        borderColor = AppColors.dangerRed;
        iconColor = AppColors.dangerRed;
        icon = Icons.error_rounded;
        break;
      case AlertLevel.info:
        borderColor = AppColors.infoBlue;
        iconColor = AppColors.infoBlue;
        icon = Icons.info_outline_rounded;
        break;
      default:
        borderColor = AppColors.warningOrange;
        iconColor = AppColors.warningOrange;
        icon = Icons.warning_amber_rounded;
    }

    return Opacity(
      opacity: alert.isRead ? 0.6 : 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
          border: Border(left: BorderSide(color: borderColor, width: 4)),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 6,
          ),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          title: Text(
            alert.title,
            style: TextStyle(
              fontWeight: alert.isRead ? FontWeight.normal : FontWeight.bold,
              color: AppColors.textDark,
              fontSize: 14,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              alert.timeLabel,
              style: const TextStyle(color: AppColors.textGrey, fontSize: 12),
            ),
          ),
          trailing: const Icon(
            Icons.chevron_right,
            color: Colors.grey,
            size: 18,
          ),
        ),
      ),
    );
  }
}
