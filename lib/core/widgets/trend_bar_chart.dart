import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class TrendBarChart extends StatelessWidget {
  final Map<String, double> groupedVolume;

  const TrendBarChart({super.key, required this.groupedVolume});

  @override
  Widget build(BuildContext context) {
    if (groupedVolume.isEmpty) {
      return const Center(child: Text("No data"));
    }

    final sortedKeys = groupedVolume.keys.toList()..sort();
    final maxVolume = groupedVolume.values.fold<double>(0, (prev, e) => e > prev ? e : prev);
    final roundedMax = (maxVolume / 10).ceil() * 10; // làm tròn lên bội số 10
    final interval = (roundedMax / 5).ceilToDouble(); // chia 5 đoạn, tròn

    return BarChart(
      BarChartData(
        maxY: roundedMax.toDouble(),
        barGroups: List.generate(sortedKeys.length, (index) {
          final key = sortedKeys[index];
          final rawValue = groupedVolume[key]!;
          final value = (rawValue / 10).round() * 10; // làm tròn giá trị cột tới bội số 10
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: value.toDouble(),
                width: 16,
                color: Colors.blueAccent,
                borderRadius: BorderRadius.circular(4),
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: roundedMax.toDouble(),
                  color: Colors.grey[200],
                ),
              ),
            ],
          );
        }),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: interval,
              getTitlesWidget: (value, meta) => Text(
                value.toInt().toString(),
                style: const TextStyle(fontSize: 10, color: Colors.black54),
              ),
            ),
          ),
          rightTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: interval,
              getTitlesWidget: (value, meta) => Text(
                value.toInt().toString(),
                style: const TextStyle(fontSize: 10, color: Colors.black54),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= sortedKeys.length) return const SizedBox.shrink();
                final key = sortedKeys[index];
                return Text(
                  key.replaceAll("W", "\nW"),
                  style: const TextStyle(fontSize: 10),
                  textAlign: TextAlign.center,
                );
              },
            ),
          ),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(
          show: true,
          drawHorizontalLine: true,
          horizontalInterval: interval,
          getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey[300]!, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
      ),
    );
  }
}
