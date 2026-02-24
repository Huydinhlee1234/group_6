import 'dart:convert';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/student.dart'; // Import đúng đường dẫn model Student

class QrUtils {
  /// 1. Tạo chuỗi JSON data cho QR
  /// Dữ liệu bao gồm: ID, MSSV, Tên, Lớp, ID Chiến dịch
  static String generateQrData(Student student) {
    final Map<String, dynamic> data = {
      's_id': student.id,
      'mssv': student.mssv,
      'fullname': student.name,
      'class': student.className,
      'c_id': student.campaignId,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    return jsonEncode(data);
  }

  /// 2. Tạo ảnh QR Code kèm Text (Tên + MSSV + Lớp)
  static Future<Uint8List?> generateQrImageWithText(Student student, {double size = 200}) async {
    final qrData = generateQrData(student);

    // Validate dữ liệu QR
    final qrValidationResult = QrValidator.validate(
      data: qrData,
      version: QrVersions.auto,
      errorCorrectionLevel: QrErrorCorrectLevel.H,
    );

    if (qrValidationResult.status != QrValidationStatus.valid) return null;
    final qrCode = qrValidationResult.qrCode!;

    // Tạo Painter
    final painter = QrPainter.withQr(
      qr: qrCode,
      color: const Color(0xFF000000),
      gapless: true,
      emptyColor: const Color(0xFFFFFFFF),
    );

    // Cấu hình kích thước Canvas
    const double padding = 40.0;
    const double textHeight = 80.0; // Tăng chiều cao để chứa thêm dòng Lớp
    final double totalWidth = size + (padding * 2);
    final double totalHeight = size + (padding * 2) + textHeight;

    // Bắt đầu vẽ
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // a. Vẽ nền trắng
    final bgPaint = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(0, 0, totalWidth, totalHeight), bgPaint);

    // b. Vẽ QR Code vào giữa
    // --- SỬA LỖI TẠI ĐÂY ---
    // Vì painter.paint không nhận Offset, ta phải dịch chuyển Canvas trước
    canvas.save(); // Lưu trạng thái hiện tại (gốc tọa độ 0,0)
    canvas.translate(padding, padding); // Dịch chuyển gốc tọa độ đến điểm bắt đầu vẽ QR
    painter.paint(canvas, Size(size, size)); // Vẽ QR tại gốc mới
    canvas.restore(); // Khôi phục lại gốc tọa độ (0,0) để vẽ Text bên dưới cho đúng

    // c. Vẽ Tên Sinh Viên (Đậm)
    final nameSpan = TextSpan(
      text: student.name,
      style: const TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold),
    );
    final namePainter = TextPainter(
      text: nameSpan,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    namePainter.layout(minWidth: totalWidth, maxWidth: totalWidth);
    namePainter.paint(canvas, Offset(0, size + padding + 15));

    // d. Vẽ MSSV
    final mssvSpan = TextSpan(
      text: "MSSV: ${student.mssv}",
      style: const TextStyle(color: Colors.black, fontSize: 14),
    );
    final mssvPainter = TextPainter(
      text: mssvSpan,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    mssvPainter.layout(minWidth: totalWidth, maxWidth: totalWidth);
    mssvPainter.paint(canvas, Offset(0, size + padding + 38));

    // e. Vẽ Lớp (Mới thêm)
    final classSpan = TextSpan(
      text: "Lớp: ${student.className}",
      style: const TextStyle(color: Colors.black54, fontSize: 13),
    );
    final classPainter = TextPainter(
      text: classSpan,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    classPainter.layout(minWidth: totalWidth, maxWidth: totalWidth);
    classPainter.paint(canvas, Offset(0, size + padding + 58));

    // Kết thúc và chuyển sang Byte (PNG)
    final picture = recorder.endRecording();
    final img = await picture.toImage(totalWidth.toInt(), totalHeight.toInt());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);

    return byteData?.buffer.asUint8List();
  }

  /// 3. Tạo Base64 string (Dùng cho gửi Email)
  static Future<String> generateQrBase64(Student student) async {
    final bytes = await generateQrImageWithText(student, size: 300);
    if (bytes != null) {
      return base64Encode(bytes);
    }
    return '';
  }
}