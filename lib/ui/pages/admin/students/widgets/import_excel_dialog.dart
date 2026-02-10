import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
// Lưu ý: hide Border để tránh xung đột với Flutter
import 'package:excel/excel.dart' hide Border, BorderStyle;
import '../../../../../models/student.dart';

class ImportExcelDialog extends StatefulWidget {
  final Function(List<Student>) onImport;

  const ImportExcelDialog({super.key, required this.onImport});

  @override
  State<ImportExcelDialog> createState() => _ImportExcelDialogState();
}

class _ImportExcelDialogState extends State<ImportExcelDialog> {
  bool _isLoading = false;
  String? _fileName;
  List<Student> _parsedStudents = [];

  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
      );

      if (result != null) {
        setState(() {
          _isLoading = true;
          _fileName = result.files.single.name;
        });

        File file = File(result.files.single.path!);
        var bytes = file.readAsBytesSync();
        var excel = Excel.decodeBytes(bytes);

        List<Student> tempStudents = [];

        // Duyệt qua sheet đầu tiên
        for (var table in excel.tables.keys) {
          var sheet = excel.tables[table];
          if (sheet == null) continue;

          // Bỏ qua dòng tiêu đề (index 0), bắt đầu từ index 1
          for (int i = 1; i < sheet.rows.length; i++) {
            var row = sheet.rows[i];

            // Kiểm tra dòng rỗng
            if (row.isEmpty) continue;

            // Hàm lấy giá trị an toàn
            String getValue(int index) {
              if (index >= row.length) return '';
              return row[index]?.value?.toString() ?? '';
            }

            // Giả định thứ tự cột: MSSV | Tên | Lớp | Email
            String mssv = getValue(0);
            String name = getValue(1);
            String className = getValue(2);
            String email = getValue(3); // Nếu có

            if (mssv.isNotEmpty && name.isNotEmpty) {
              tempStudents.add(Student(
                id: 0, // ID tự tăng
                mssv: mssv,
                name: name,
                className: className,
                email: email,
                campaignId: 1, // Mặc định
              ));
            }
          }
          // Chỉ lấy sheet đầu tiên rồi dừng
          break;
        }

        setState(() {
          _parsedStudents = tempStudents;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi đọc file: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _handleImport() {
    widget.onImport(_parsedStudents);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Import Sinh Viên', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Chọn file Excel (.xlsx) chứa danh sách sinh viên.', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),

            // Khu vực chọn file
            GestureDetector(
              onTap: _pickFile,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 32),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200, style: BorderStyle.solid),
                ),
                child: Column(
                  children: [
                    if (_isLoading)
                      const CircularProgressIndicator()
                    else ...[
                      const Icon(Icons.upload_file, size: 48, color: Colors.blue),
                      const SizedBox(height: 12),
                      Text(
                        _fileName ?? 'Nhấn để chọn file',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                      ),
                    ]
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Thông báo kết quả đọc file
            if (_parsedStudents.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green),
                    const SizedBox(width: 8),
                    Text('Đã tìm thấy ${_parsedStudents.length} sinh viên hợp lệ'),
                  ],
                ),
              ),

            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _parsedStudents.isNotEmpty ? _handleImport : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Import Ngay'),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}