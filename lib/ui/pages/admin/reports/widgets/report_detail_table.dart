import 'package:flutter/material.dart';

class ReportDetailTable extends StatelessWidget {
  final Map<String, dynamic> stats;

  const ReportDetailTable({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Bảng tổng hợp chi tiết', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildDetailRow('Gầy', stats['underweight'], stats['underweightPercent'], Colors.orange),
            _buildDetailRow('Bình thường', stats['normal'], stats['normalPercent'], Colors.green),
            _buildDetailRow('Thừa cân', stats['overweight'], stats['overweightPercent'], Colors.yellow.shade700),
            _buildDetailRow('Béo phì', stats['obese'], stats['obesePercent'], Colors.red),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Tổng cộng', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text('${stats['total']} sinh viên', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue)),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, int count, double percent, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
              Row(
                children: [
                  Text('$count ', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('(${percent.toStringAsFixed(1)}%)', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent / 100,
              minHeight: 8,
              backgroundColor: color.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ],
      ),
    );
  }
}