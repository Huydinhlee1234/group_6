import 'package:flutter/material.dart';
import '../../../../../models/student.dart';


class StepPreview extends StatelessWidget {
  final List<Student> recipients;
  final String subject;
  final String content;
  final bool includeQR;

  const StepPreview({
    super.key,
    required this.recipients,
    required this.subject,
    required this.content,
    required this.includeQR,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Warning Alert
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.orange.shade200)),
            child: Row(
              children: [
                const Icon(Icons.warning_amber, size: 20, color: Colors.orange),
                const SizedBox(width: 8),
                Expanded(child: Text('Vui lòng kiểm tra kỹ. Hành động này sẽ gửi email đến ${recipients.length} sinh viên.', style: TextStyle(color: Colors.orange.shade800, fontSize: 13))),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 2. Recipients Tags
          const Text('Danh sách người nhận:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...recipients.take(10).map((s) => Chip(
                label: Text(s.name, style: const TextStyle(fontSize: 12)),
                backgroundColor: Colors.grey.shade200,
                padding: EdgeInsets.zero,
              )),
              if (recipients.length > 10)
                Chip(label: Text('+${recipients.length - 10} người khác'), backgroundColor: Colors.white, shape: const StadiumBorder(side: BorderSide(color: Colors.grey))),
            ],
          ),
          const SizedBox(height: 24),

          // 3. Email Content Preview
          const Text('Nội dung email:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(subject, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const Divider(height: 24),
                Text(content, style: const TextStyle(height: 1.5)),
                if (includeQR) ...[
                  const SizedBox(height: 20),
                  Container(
                    width: 100, height: 100,
                    color: Colors.black12,
                    child: const Center(child: Icon(Icons.qr_code_2, size: 60, color: Colors.black54)),
                  ),
                  const Text('(Mã QR cá nhân sẽ được đính kèm ở đây)', style: TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic)),
                ]
              ],
            ),
          ),
        ],
      ),
    );
  }
}