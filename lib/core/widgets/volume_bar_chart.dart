import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class VolumeBarChart extends StatelessWidget {
  final Map<String, double> dailyVolume;

  const VolumeBarChart({super.key, required this.dailyVolume});

  @override
  Widget build(BuildContext context) {
    // Sắp xếp key ngày theo thứ tự tăng dần
    final sortedKeys = dailyVolume.keys.toList()..sort();

    // Tìm giá trị max để scale chart
    final maxVolume = dailyVolume.values.fold<double>(0, (prev, e) => e > prev ? e : prev);

    return BarChart(
      BarChartData(
        maxY: maxVolume * 1.1, // Thêm 10% padding trên max volume
        barGroups: List.generate(sortedKeys.length, (index) {
          final key = sortedKeys[index];
          final volume = dailyVolume[key] ?? 0;
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: volume,
                width: 14,
                color: Colors.blue,
                borderRadius: BorderRadius.circular(4),
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: maxVolume * 1.1,
                  color: Colors.grey[300],
                ),
              ),
            ],
          );
        }),

        gridData: FlGridData(
          show: true,
          horizontalInterval: maxVolume / 5,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Colors.grey.withOpacity(0.3),
            strokeWidth: 1,
          ),
          drawVerticalLine: false,
        ),

        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 42,
              interval: maxVolume / 5,
              getTitlesWidget: (value, meta) {
                TextStyle style = const TextStyle(color: Colors.black54, fontSize: 10);
                if (value >= 1000000) {
                  return Text('${(value / 1000000).toStringAsFixed(1)}M', style: style);
                } else if (value >= 1000) {
                  return Text('${(value / 1000).toStringAsFixed(1)}k', style: style);
                }
                return Text(value.toStringAsFixed(0), style: style);
              },
            ),
          ),
          rightTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 42,
              interval: maxVolume / 5,
              getTitlesWidget: (value, meta) {
                TextStyle style = const TextStyle(color: Colors.black54, fontSize: 10);
                if (value >= 1000000) {
                  return Text('${(value / 1000000).toStringAsFixed(1)}M', style: style);
                } else if (value >= 1000) {
                  return Text('${(value / 1000).toStringAsFixed(1)}k', style: style);
                }
                return Text(value.toStringAsFixed(0), style: style);
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= sortedKeys.length) return const SizedBox.shrink();

                // Nếu dữ liệu nhiều, giảm số nhãn để tránh chồng chữ
                if (sortedKeys.length > 15 && index % 3 != 0) return const SizedBox.shrink();
                else if (sortedKeys.length > 8 && index % 2 != 0) return const SizedBox.shrink();

                final key = sortedKeys[index];
                final parts = key.split('-');
                if (parts.length == 3) {
                  // Hiển thị ngày theo định dạng dd/MM
                  return Text('${parts[2]}/${parts[1]}', style: const TextStyle(fontSize: 10));
                }
                return Text(key);
              },
            ),
          ),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),


        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            tooltipBgColor: Colors.blueAccent,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final key = sortedKeys[group.x.toInt()];
              return BarTooltipItem(
                '$key\n${rod.toY.toStringAsFixed(1)} kg',
                const TextStyle(color: Colors.white),
              );
            },
          ),
        ),
      ),
    );
  }
}
