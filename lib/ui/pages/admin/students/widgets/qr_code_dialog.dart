import 'package:flutter/material.dart';
import '../../../../../models/student.dart';

class QrCodeDialog extends StatelessWidget {
  final Student student;
  const QrCodeDialog({super.key, required this.student});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.qr_code_2, size: 200), // Placeholder icon
            const SizedBox(height: 16),
            Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            Text(student.mssv, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}