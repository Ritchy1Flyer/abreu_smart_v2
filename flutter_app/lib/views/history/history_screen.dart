import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../models/sensor_model.dart';
import '../../providers/sensor_provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int _selectedHours = 24;
  final _ranges = [6, 12, 24, 48];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final provider = context.watch<SensorProvider>();
    final history = provider.history;

    // Stats
    double avgTemp = 0, minTemp = 0, maxTemp = 0;
    double avgLevel = 0;
    if (history.isNotEmpty) {
      avgTemp =
          history.map((h) => h.temperature).reduce((a, b) => a + b) /
          history.length;
      minTemp = history
          .map((h) => h.temperature)
          .reduce((a, b) => a < b ? a : b);
      maxTemp = history
          .map((h) => h.temperature)
          .reduce((a, b) => a > b ? a : b);
      avgLevel =
          history.map((h) => h.waterLevel).reduce((a, b) => a + b) /
          history.length;
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: size.height * 0.28,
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
                        'Historique',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh, color: Colors.white),
                        onPressed: provider.refreshHistory,
                      ),
                    ],
                  ).animate().fadeIn().slideY(begin: -0.3, end: 0),
                ),

                // Sélecteur période
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: _ranges.map((h) {
                      final active = _selectedHours == h;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedHours = h),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: active
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${h}h',
                              style: TextStyle(
                                color: active
                                    ? AppColors.primaryBlue
                                    : Colors.white,
                                fontWeight: active
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ).animate().fadeIn(delay: 100.ms),

                const SizedBox(height: 14),

                Expanded(
                  child: RefreshIndicator(
                    onRefresh: provider.refreshHistory,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 4,
                      ),
                      child: Column(
                        children: [
                          // Stats row
                          Row(
                            children: [
                              _statCard(
                                'Moy. Temp.',
                                '${avgTemp.toStringAsFixed(1)}°C',
                                AppColors.chartTemp,
                              ),
                              const SizedBox(width: 10),
                              _statCard(
                                'Min/Max',
                                '${minTemp.toStringAsFixed(1)}-${maxTemp.toStringAsFixed(1)}°C',
                                AppColors.warningOrange,
                              ),
                              const SizedBox(width: 10),
                              _statCard(
                                'Moy. Eau',
                                '${avgLevel.toStringAsFixed(0)}%',
                                AppColors.chartWater,
                              ),
                            ],
                          ).animate().fadeIn(delay: 200.ms),

                          const SizedBox(height: 16),

                          // Graphique Température
                          _buildChartCard(
                                title: 'Température (°C)',
                                color: AppColors.chartTemp,
                                history: history,
                                getValue: (h) => h.temperature,
                              )
                              .animate()
                              .fadeIn(delay: 300.ms)
                              .slideY(begin: 0.1, end: 0),

                          const SizedBox(height: 16),

                          // Graphique Niveau eau
                          _buildChartCard(
                                title: "Niveau d'eau (%)",
                                color: AppColors.chartWater,
                                history: history,
                                getValue: (h) => h.waterLevel,
                              )
                              .animate()
                              .fadeIn(delay: 450.ms)
                              .slideY(begin: 0.1, end: 0),

                          const SizedBox(height: 80),
                        ],
                      ),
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

  Widget _statCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textGrey, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartCard({
    required String title,
    required Color color,
    required List<SensorHistory> history,
    required double Function(SensorHistory) getValue,
  }) {
    if (history.isEmpty) {
      return Container(
        height: 180,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(
          child: Text(
            'Pas de données',
            style: TextStyle(color: AppColors.textLight),
          ),
        ),
      );
    }

    final spots = history
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), getValue(e.value)))
        .toList();
    final vals = spots.map((s) => s.y).toList();
    final minY = (vals.reduce((a, b) => a < b ? a : b) - 1).clamp(0.0, 100.0);
    final maxY = vals.reduce((a, b) => a > b ? a : b) + 1;

    return Container(
      height: 180,
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) =>
                      FlLine(color: Colors.grey.shade100, strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (v, _) => Text(
                        v.toStringAsFixed(0),
                        style: const TextStyle(
                          fontSize: 8,
                          color: AppColors.textLight,
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: (history.length / 4).toDouble(),
                      getTitlesWidget: (v, _) {
                        final i = v.toInt();
                        if (i < 0 || i >= history.length)
                          return const SizedBox();
                        return Text(
                          '${history[i].timestamp.hour}h',
                          style: const TextStyle(
                            fontSize: 8,
                            color: AppColors.textLight,
                          ),
                        );
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: (history.length - 1).toDouble(),
                minY: minY,
                maxY: maxY,
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: color,
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          color.withValues(alpha: 0.2),
                          color.withValues(alpha: 0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
