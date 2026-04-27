import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../models/alert_model.dart';
import '../../providers/sensor_provider.dart';
import '../dashboard/widgets/alert_card.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  AlertLevel? _filter;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final allAlerts = context.watch<SensorProvider>().alerts;
    final filtered = _filter == null
        ? allAlerts
        : allAlerts.where((a) => a.level == _filter).toList();

    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: size.height * 0.3,
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.primaryBlue,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(36),
                  bottomRight: Radius.circular(36),
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Alertes',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${allAlerts.length} total',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ).animate().fadeIn().slideY(begin: -0.3, end: 0),
                ),

                // Filtres
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _filterChip('Tout', null, _filter == null),
                        const SizedBox(width: 8),
                        _filterChip(
                          'Danger',
                          AlertLevel.danger,
                          _filter == AlertLevel.danger,
                        ),
                        const SizedBox(width: 8),
                        _filterChip(
                          'Attention',
                          AlertLevel.warning,
                          _filter == AlertLevel.warning,
                        ),
                        const SizedBox(width: 8),
                        _filterChip(
                          'Info',
                          AlertLevel.info,
                          _filter == AlertLevel.info,
                        ),
                      ],
                    ),
                  ),
                ).animate().fadeIn(delay: 100.ms),

                const SizedBox(height: 12),

                // Liste
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () =>
                        context.read<SensorProvider>().refreshAlerts(),
                    child: filtered.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.notifications_off_outlined,
                                  size: 48,
                                  color: AppColors.textLight,
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Aucune alerte',
                                  style: TextStyle(color: AppColors.textGrey),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 4,
                            ),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, i) => AlertCard(alert: filtered[i])
                                .animate()
                                .fadeIn(delay: Duration(milliseconds: i * 60))
                                .slideX(begin: 0.05, end: 0),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, AlertLevel? level, bool active) {
    Color color;
    switch (level) {
      case AlertLevel.danger:
        color = AppColors.dangerRed;
        break;
      case AlertLevel.warning:
        color = AppColors.warningOrange;
        break;
      case AlertLevel.info:
        color = AppColors.infoBlue;
        break;
      default:
        color = Colors.white;
    }

    return GestureDetector(
      onTap: () => setState(() => _filter = level),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? color.withValues(alpha: level == null ? 0.25 : 0.15)
              : Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active
                ? (level == null ? Colors.white : color)
                : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active
                ? (level == null ? Colors.white : color)
                : Colors.white70,
            fontSize: 12,
            fontWeight: active ? FontWeight.w700 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
