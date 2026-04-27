import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/app_colors.dart';
import '../../../providers/sensor_provider.dart';

class HistoryChart extends StatefulWidget {
  const HistoryChart({super.key});

  @override
  State<HistoryChart> createState() => _HistoryChartState();
}

class _HistoryChartState extends State<HistoryChart> {
  bool _showTemp = true;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SensorProvider>();
    final history = provider.history;

    return Container(
      height: 230,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Historique (24h)',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.textDark,
                ),
              ),
              Row(
                children: [
                  _toggleBtn(
                    'Temp.',
                    AppColors.chartTemp,
                    _showTemp,
                    () => setState(() => _showTemp = true),
                  ),
                  const SizedBox(width: 6),
                  _toggleBtn(
                    'Eau',
                    AppColors.chartWater,
                    !_showTemp,
                    () => setState(() => _showTemp = false),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: provider.loadingHistory
                ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                : history.isEmpty
                ? const Center(
                    child: Text(
                      'Pas de données',
                      style: TextStyle(color: AppColors.textLight),
                    ),
                  )
                : LineChart(_buildChart(history)),
          ),
        ],
      ),
    );
  }

  Widget _toggleBtn(
    String label,
    Color color,
    bool active,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: active ? color.withValues(alpha: 0.15) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: active ? color : Colors.transparent),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? color : AppColors.textGrey,
            fontSize: 11,
            fontWeight: active ? FontWeight.w700 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  LineChartData _buildChart(spots) {
    final color = _showTemp ? AppColors.chartTemp : AppColors.chartWater;
    final points = <FlSpot>[];
    final values = spots as List;

    for (int i = 0; i < values.length; i++) {
      final v = _showTemp ? values[i].temperature : values[i].waterLevel;
      points.add(FlSpot(i.toDouble(), v));
    }

    final yVals = points.map((p) => p.y).toList();
    final minY = (yVals.reduce((a, b) => a < b ? a : b) - 2).clamp(0.0, 100.0);
    final maxY = yVals.reduce((a, b) => a > b ? a : b) + 2;

    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: (maxY - minY) / 4,
        getDrawingHorizontalLine: (v) =>
            FlLine(color: Colors.grey.shade100, strokeWidth: 1),
      ),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 32,
            interval: (maxY - minY) / 4,
            getTitlesWidget: (v, _) => Text(
              v.toStringAsFixed(0),
              style: const TextStyle(fontSize: 9, color: AppColors.textLight),
            ),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: (values.length / 4).toDouble(),
            getTitlesWidget: (v, _) {
              final idx = v.toInt();
              if (idx < 0 || idx >= values.length) return const SizedBox();
              final h = values[idx].timestamp.hour;
              return Text(
                '${h}h',
                style: const TextStyle(fontSize: 9, color: AppColors.textLight),
              );
            },
          ),
        ),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: false),
      minX: 0,
      maxX: (values.length - 1).toDouble(),
      minY: minY,
      maxY: maxY,
      lineBarsData: [
        LineChartBarData(
          spots: points,
          isCurved: true,
          color: color,
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                color.withValues(alpha: 0.25),
                color.withValues(alpha: 0.0),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ],
    );
  }
}
