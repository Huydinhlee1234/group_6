import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../models/student.dart'; // Import đúng đường dẫn model
import '../../../utils/qr_utils.dart'; // Import file utils vừa tạo

class StudentQrCard extends StatelessWidget {
  final Student student;
  final double size;
  final bool showDownloadButton;

  const StudentQrCard({
    super.key,
    required this.student,
    this.size = 200,
    this.showDownloadButton = true,
  });

  Future<void> _handleDownload(BuildContext context) async {
    try {
      final bytes = await QrUtils.generateQrImageWithText(
          student,
          size: size
      );

      if (bytes == null) return;

      // Hiện tại chỉ thông báo thành công (cần cài path_provider để lưu file thật)
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã tạo ảnh QR cho ${student.name} (${student.mssv})'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Tạo data từ Utils
    final qrData = QrUtils.generateQrData(student);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Khung hiển thị QR
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: QrImageView(
            data: qrData,
            version: QrVersions.auto,
            size: size,
            backgroundColor: Colors.white,
            // Bạn có thể thêm logo vào giữa QR nếu muốn
            // embeddedImage: const AssetImage('assets/images/logo.png'),
            // embeddedImageStyle: const QrEmbeddedImageStyle(size: Size(30, 30)),
          ),
        ),

        const SizedBox(height: 16),

        // Thông tin Text
        Text(
          student.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          "${student.mssv} • ${student.className}",
          style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
          textAlign: TextAlign.center,
        ),

        // Nút tải xuống
        if (showDownloadButton) ...[
          const SizedBox(height: 16),
          SizedBox(
            width: 200,
            child: OutlinedButton.icon(
              onPressed: () => _handleDownload(context),
              icon: const Icon(Icons.download_rounded, size: 20),
              label: const Text('Tải ảnh QR'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                foregroundColor: Colors.blue,
                side: const BorderSide(color: Colors.blue),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          )
        ]
      ],
    );
  }
}