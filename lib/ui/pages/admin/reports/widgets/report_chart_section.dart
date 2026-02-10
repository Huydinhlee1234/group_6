// import 'package:flutter/material.dart';
// import 'package:fl_chart/fl_chart.dart';
//
// class ReportChartSection extends StatelessWidget {
//   final Map<String, dynamic> stats;
//
//   const ReportChartSection({super.key, required this.stats});
//
//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             const Text('Biểu đồ phân bố BMI', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//             const SizedBox(height: 24),
//             SizedBox(
//               height: 250,
//               child: PieChart(
//                 PieChartData(
//                   sections: [
//                     _buildPieSection(stats['underweight'], Colors.orange, 'Gầy'),
//                     _buildPieSection(stats['normal'], Colors.green, 'Bình thường'),
//                     _buildPieSection(stats['overweight'], Colors.yellow.shade700, 'Thừa'),
//                     _buildPieSection(stats['obese'], Colors.red, 'Béo'),
//                   ],
//                   centerSpaceRadius: 40,
//                   sectionsSpace: 2,
//                 ),
//               ),
//             ),
//             const SizedBox(height: 16),
//             Wrap(
//               spacing: 16,
//               children: [
//                 _buildLegendItem('Gầy', Colors.orange),
//                 _buildLegendItem('Bình thường', Colors.green),
//                 _buildLegendItem('Thừa cân', Colors.yellow.shade700),
//                 _buildLegendItem('Béo phì', Colors.red),
//               ],
//             )
//           ],
//         ),
//       ),
//     );
//   }
//
//   PieChartSectionData _buildPieSection(int value, Color color, String title) {
//     if (value == 0) return PieChartSectionData(value: 0, title: '', radius: 0);
//     return PieChartSectionData(
//       color: color,
//       value: value.toDouble(),
//       title: '$value',
//       radius: 50,
//       titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
//     );
//   }
//
//   Widget _buildLegendItem(String text, Color color) {
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
//         const SizedBox(width: 6),
//         Text(text, style: const TextStyle(fontSize: 12, color: Colors.grey)),
//       ],
//     );
//   }
// }


// File: lib/ui/pages/admin/reports/widgets/report_chart_section.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class ReportChartSection extends StatelessWidget {
  final Map<String, dynamic> stats;

  const ReportChartSection({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // --- PHẦN 1: BIỂU ĐỒ TRÒN ---
            const Text('Tỷ lệ phân bố BMI (%)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: [
                    _buildPieSection(stats['underweight'], Colors.orange),
                    _buildPieSection(stats['normal'], Colors.green),
                    _buildPieSection(stats['overweight'], Colors.yellow.shade700),
                    _buildPieSection(stats['obese'], Colors.red),
                  ],
                  centerSpaceRadius: 40,
                  sectionsSpace: 2,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              children: [
                _buildLegendItem('Gầy', Colors.orange),
                _buildLegendItem('Bình thường', Colors.green),
                _buildLegendItem('Thừa cân', Colors.yellow.shade700),
                _buildLegendItem('Béo phì', Colors.red),
              ],
            ),

            const Divider(height: 40, thickness: 1),

            // --- PHẦN 2: BIỂU ĐỒ CỘT (Đã sửa lỗi SideTitleWidget) ---
            const Text('Số lượng sinh viên', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            SizedBox(
              height: 250,
              child: _buildBarChart(),
            ),
          ],
        ),
      ),
    );
  }

  // Hàm vẽ PieChart
  PieChartSectionData _buildPieSection(dynamic value, Color color) {
    int val = (value is int) ? value : (value as double).toInt();
    if (val == 0) return PieChartSectionData(value: 0, title: '', radius: 0);
    return PieChartSectionData(
      color: color,
      value: val.toDouble(),
      title: '$val',
      radius: 50,
      titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
    );
  }

  // Hàm vẽ BarChart (ĐÃ FIX LỖI)
  Widget _buildBarChart() {
    int underweight = stats['underweight'] ?? 0;
    int normal = stats['normal'] ?? 0;
    int overweight = stats['overweight'] ?? 0;
    int obese = stats['obese'] ?? 0;

    double maxY = [underweight, normal, overweight, obese].reduce((curr, next) => curr > next ? curr : next).toDouble();
    maxY = maxY == 0 ? 10 : maxY + 2;

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => Colors.blueGrey,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                rod.toY.round().toString(),
                const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (double value, TitleMeta meta) {
                const style = TextStyle(color: Colors.black54, fontWeight: FontWeight.bold, fontSize: 10);
                String text;
                switch (value.toInt()) {
                  case 0: text = 'Gầy'; break;
                  case 1: text = 'Bình\nthường'; break;
                  case 2: text = 'Thừa\ncân'; break;
                  case 3: text = 'Béo\nphì'; break;
                  default: text = '';
                }
                // --- ĐÂY LÀ CHỖ SỬA LỖI ---
                return SideTitleWidget(
                  meta: meta, // Dùng 'meta' thay vì 'axisSide'
                  space: 4,
                  child: Text(text, style: style, textAlign: TextAlign.center),
                );
                // --------------------------
              },
              reservedSize: 40,
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                if (value == 0) return const SizedBox.shrink();
                return Text(value.toInt().toString(), style: const TextStyle(color: Colors.grey, fontSize: 10));
              },
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 1,
          getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey.shade200, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        barGroups: [
          _makeBarGroup(0, underweight.toDouble(), Colors.orange),
          _makeBarGroup(1, normal.toDouble(), Colors.green),
          _makeBarGroup(2, overweight.toDouble(), Colors.yellow.shade700),
          _makeBarGroup(3, obese.toDouble(), Colors.red),
        ],
      ),
    );
  }

  BarChartGroupData _makeBarGroup(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 22,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(6), topRight: Radius.circular(6)),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: y == 0 ? 10 : (y * 1.2),
            color: Colors.grey.shade100,
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem(String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}