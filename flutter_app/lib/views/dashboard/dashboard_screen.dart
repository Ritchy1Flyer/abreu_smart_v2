import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../models/sensor_model.dart';
import '../../providers/sensor_provider.dart';
import 'widgets/alert_card.dart';
import 'widgets/connection_badge.dart';
import 'widgets/global_status_card.dart';
import 'widgets/sensor_card.dart';
import 'widgets/history_chart.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size    = MediaQuery.of(context).size;
    final alerts  = context.watch<SensorProvider>().alerts;
    final recent  = alerts.take(3).toList();

    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      body: Stack(
        children: [
          // Fond bleu header
          Positioned(
            top: 0, left: 0, right: 0,
            height: size.height * 0.34,
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.primaryBlue,
                borderRadius: BorderRadius.only(
                  bottomLeft:  Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
            ),
          ),

          // Contenu scrollable
          SafeArea(
            bottom: false,
            child: RefreshIndicator(
              onRefresh: () async {
                await context.read<SensorProvider>().refreshHistory();
                await context.read<SensorProvider>().refreshAlerts();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(top: 76, left: 20, right: 20, bottom: 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const GlobalStatusCard()
                        .animate().fadeIn(delay: 150.ms).slideY(begin: 0.2, end: 0),

                    const SizedBox(height: 18),

                    Row(
                      children: [
                        Expanded(child: SensorCard(type: SensorType.temperature)),
                        const SizedBox(width: 14),
                        Expanded(child: SensorCard(type: SensorType.waterLevel)),
                      ],
                    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0),

                    const SizedBox(height: 18),

                    const HistoryChart()
                        .animate().fadeIn(delay: 450.ms).slideY(begin: 0.2, end: 0),

                    const SizedBox(height: 24),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Alertes Récentes',
                          style: TextStyle(
                            fontSize:   17,
                            fontWeight: FontWeight.bold,
                            color:      AppColors.textDark,
                          )),
                        if (alerts.isNotEmpty)
                          Text('${alerts.length} au total',
                            style: const TextStyle(
                              fontSize: 12,
                              color:    AppColors.textGrey,
                            )),
                      ],
                    ).animate().fadeIn(delay: 600.ms),

                    const SizedBox(height: 12),

                    if (recent.isEmpty)
                      Container(
                        padding:    const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color:        Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.check_circle_outline, color: AppColors.successGreen),
                            SizedBox(width: 12),
                            Text('Aucune alerte récente',
                              style: TextStyle(color: AppColors.textGrey)),
                          ],
                        ),
                      ).animate().fadeIn(delay: 700.ms)
                    else
                      ...recent.asMap().entries.map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: AlertCard(alert: e.value),
                      ).animate().fadeIn(delay: Duration(milliseconds: 700 + e.key * 100))
                       .slideX(begin: 0.1, end: 0)),

                    const SizedBox(height: 90),
                  ],
                ),
              ),
            ),
          ),

          // Header fixe
          Positioned(
            top: 0, left: 0, right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.water_drop_rounded, color: Colors.white, size: 28),
                        const SizedBox(width: 8),
                        const Text('AbreuSmart',
                          style: TextStyle(
                            color:       Colors.white,
                            fontSize:    22,
                            fontWeight:  FontWeight.bold,
                          )),
                      ],
                    ),
                    const ConnectionBadge(),
                  ],
                ).animate().fadeIn().slideY(begin: -0.3, end: 0),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
