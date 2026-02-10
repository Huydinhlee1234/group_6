import 'package:flutter/material.dart';
import '../../../../../models/health_record.dart';
import '../../../../../models/student.dart';

class StudentDetailDialog extends StatelessWidget {
  final Student student;
  final HealthRecord? record;

  const StudentDetailDialog({super.key, required this.student, this.record});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxHeight: 600),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Info
              Row(
                children: [
                  CircleAvatar(child: Text(student.name[0])),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(student.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('${student.mssv} - ${student.className}'),
                    ],
                  )
                ],
              ),
              const Divider(height: 32),

              if (record == null)
                const Center(child: Text('Chưa có dữ liệu khám sức khỏe', style: TextStyle(color: Colors.grey)))
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSection('Thể lực', [
                      _buildRow('Chiều cao', '${record!.height ?? "--"} cm'),
                      _buildRow('Cân nặng', '${record!.weight ?? "--"} kg'),
                    ]),
                    _buildSection('Thị lực', [
                      _buildRow('Mắt trái', '${record!.leftEye ?? "--"}/10'),
                      _buildRow('Mắt phải', '${record!.rightEye ?? "--"}/10'),
                    ]),
                    _buildSection('Huyết áp', [
                      _buildRow('Tâm thu', '${record!.systolic ?? "--"} mmHg'),
                      _buildRow('Tâm trương', '${record!.diastolic ?? "--"} mmHg'),
                    ]),
                    _buildSection('Kết luận', [
                      Text(record!.conclusion ?? "Chưa có kết luận", style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic)),
                    ]),
                  ],
                ),

              const SizedBox(height: 24),
              Center(
                child: TextButton(onPressed: () => Navigator.pop(context), child: const Text('Đóng')),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(8)),
            child: Column(children: children),
          )
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}