import 'package:flutter/material.dart';

class ReportSummarySection extends StatelessWidget {
  final Map<String, dynamic> stats;

  const ReportSummarySection({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140, // TĂNG TỪ 120 LÊN 140 ĐỂ TRÁNH LỖI OVERFLOW
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildStatCard('Tổng số', stats['total'], Colors.blue, Icons.people),
          const SizedBox(width: 12),
          _buildStatCard('Gầy', stats['underweight'], Colors.orange, Icons.trending_down),
          const SizedBox(width: 12),
          _buildStatCard('Bình thường', stats['normal'], Colors.green, Icons.check_circle),
          const SizedBox(width: 12),
          _buildStatCard('Thừa cân', stats['overweight'], Colors.yellow.shade800, Icons.trending_up),
          const SizedBox(width: 12),
          _buildStatCard('Béo phì', stats['obese'], Colors.red, Icons.warning),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, int value, Color color, IconData icon) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          // Dùng FittedBox để số liệu tự thu nhỏ nếu quá dài hoặc font quá to
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$value',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
            ),
          ),
          Text(
            title,
            style: TextStyle(fontSize: 12, color: color.withOpacity(0.8)),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}