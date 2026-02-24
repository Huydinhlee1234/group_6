// import 'package:flutter/material.dart';
// import '../../../../../data/email_constants.dart';
// import '../../../../../models/email_models.dart';
// import '../../../../../models/student.dart';
//
// class StepCompose extends StatelessWidget {
//   final List<Student> recipients;
//   final List<String> classes;
//
//   // State variables passed from parent
//   final FilterType filter;
//   final String? selectedClass;
//   final String selectedTemplateId;
//   final bool includeQR;
//   final TextEditingController subjectController;
//   final TextEditingController contentController;
//
//   // Callbacks
//   final Function(FilterType?) onFilterChanged;
//   final Function(String?) onClassChanged;
//   final Function(String?) onTemplateChanged;
//   final Function(bool?) onIncludeQRChanged;
//
//   const StepCompose({
//     super.key,
//     required this.recipients,
//     required this.classes,
//     required this.filter,
//     required this.selectedClass,
//     required this.selectedTemplateId,
//     required this.includeQR,
//     required this.subjectController,
//     required this.contentController,
//     required this.onFilterChanged,
//     required this.onClassChanged,
//     required this.onTemplateChanged,
//     required this.onIncludeQRChanged,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // 1. Filter Selection
//           const Text('Chọn đối tượng:', style: TextStyle(fontWeight: FontWeight.bold)),
//           const SizedBox(height: 8),
//           DropdownButtonFormField<FilterType>(
//             value: filter,
//             decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)), contentPadding: const EdgeInsets.symmetric(horizontal: 12)),
//             items: const [
//               DropdownMenuItem(value: FilterType.all, child: Text('Tất cả sinh viên')),
//               DropdownMenuItem(value: FilterType.completed, child: Text('Đã hoàn thành khám')),
//               DropdownMenuItem(value: FilterType.inProgress, child: Text('Đang khám')),
//               DropdownMenuItem(value: FilterType.notStarted, child: Text('Chưa bắt đầu')),
//               DropdownMenuItem(value: FilterType.byClass, child: Text('Theo lớp')),
//             ],
//             onChanged: onFilterChanged,
//           ),
//
//           // 2. Class Selector (if 'byClass')
//           if (filter == FilterType.byClass) ...[
//             const SizedBox(height: 12),
//             DropdownButtonFormField<String>(
//               value: selectedClass,
//               hint: const Text("Chọn lớp..."),
//               decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)), contentPadding: const EdgeInsets.symmetric(horizontal: 12)),
//               items: classes.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
//               onChanged: onClassChanged,
//             ),
//           ],
//
//           // 3. Recipient Count Alert
//           const SizedBox(height: 16),
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.blue.shade200)),
//             child: Row(
//               children: [
//                 const Icon(Icons.people, size: 16, color: Colors.blue),
//                 const SizedBox(width: 8),
//                 Text('Số người nhận: ${recipients.length} sinh viên', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
//               ],
//             ),
//           ),
//
//           // 4. Template Selection
//           const SizedBox(height: 16),
//           const Text('Chọn mẫu email:', style: TextStyle(fontWeight: FontWeight.bold)),
//           const SizedBox(height: 8),
//           DropdownButtonFormField<String>(
//             value: selectedTemplateId,
//             decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)), contentPadding: const EdgeInsets.symmetric(horizontal: 12)),
//             items: EMAIL_TEMPLATES.map((t) => DropdownMenuItem(value: t.id, child: Text(t.name))).toList(),
//             onChanged: onTemplateChanged,
//           ),
//
//           // 5. Checkbox QR Code
//           if (selectedTemplateId == 'reminder' || selectedTemplateId == 'schedule') ...[
//             const SizedBox(height: 12),
//             CheckboxListTile(
//               value: includeQR,
//               onChanged: onIncludeQRChanged,
//               title: const Text('Đính kèm mã QR cá nhân'),
//               subtitle: const Text('Mỗi sinh viên sẽ nhận mã QR riêng', style: TextStyle(fontSize: 12)),
//               controlAffinity: ListTileControlAffinity.leading,
//               contentPadding: EdgeInsets.zero,
//               activeColor: Colors.blue,
//             ),
//           ],
//
//           // 6. Subject Input
//           const SizedBox(height: 16),
//           TextField(
//             controller: subjectController,
//             decoration: const InputDecoration(labelText: 'Tiêu đề', border: OutlineInputBorder(), prefixIcon: Icon(Icons.title)),
//           ),
//
//           // 7. Content Input
//           const SizedBox(height: 16),
//           TextField(
//             controller: contentController,
//             maxLines: 8,
//             decoration: const InputDecoration(labelText: 'Nội dung', border: OutlineInputBorder(), alignLabelWithHint: true),
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import '../../../../../data/email_constants.dart';
import '../../../../../models/email_models.dart';
import '../../../../../models/student.dart';

// --- 1. IMPORT WIDGET QR CARD DÙNG CHUNG ---
import '../../../../widgets/student_qr_card.dart';

class StepCompose extends StatelessWidget {
  final List<Student> recipients;
  final List<String> classes;

  // State variables passed from parent
  final FilterType filter;
  final String? selectedClass;
  final String selectedTemplateId;
  final bool includeQR;
  final TextEditingController subjectController;
  final TextEditingController contentController;

  // Callbacks
  final Function(FilterType?) onFilterChanged;
  final Function(String?) onClassChanged;
  final Function(String?) onTemplateChanged;
  final Function(bool?) onIncludeQRChanged;

  const StepCompose({
    super.key,
    required this.recipients,
    required this.classes,
    required this.filter,
    required this.selectedClass,
    required this.selectedTemplateId,
    required this.includeQR,
    required this.subjectController,
    required this.contentController,
    required this.onFilterChanged,
    required this.onClassChanged,
    required this.onTemplateChanged,
    required this.onIncludeQRChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Filter Selection
          const Text('Chọn đối tượng:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          DropdownButtonFormField<FilterType>(
            value: filter,
            decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)), contentPadding: const EdgeInsets.symmetric(horizontal: 12)),
            items: const [
              DropdownMenuItem(value: FilterType.all, child: Text('Tất cả sinh viên')),
              DropdownMenuItem(value: FilterType.completed, child: Text('Đã hoàn thành khám')),
              DropdownMenuItem(value: FilterType.inProgress, child: Text('Đang khám')),
              DropdownMenuItem(value: FilterType.notStarted, child: Text('Chưa bắt đầu')),
              DropdownMenuItem(value: FilterType.byClass, child: Text('Theo lớp')),
            ],
            onChanged: onFilterChanged,
          ),

          // 2. Class Selector (if 'byClass')
          if (filter == FilterType.byClass) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: selectedClass,
              hint: const Text("Chọn lớp..."),
              decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)), contentPadding: const EdgeInsets.symmetric(horizontal: 12)),
              items: classes.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: onClassChanged,
            ),
          ],

          // 3. Recipient Count Alert
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.blue.shade200)),
            child: Row(
              children: [
                const Icon(Icons.people, size: 16, color: Colors.blue),
                const SizedBox(width: 8),
                Text('Số người nhận: ${recipients.length} sinh viên', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
              ],
            ),
          ),

          // 4. Template Selection
          const SizedBox(height: 16),
          const Text('Chọn mẫu email:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: selectedTemplateId,
            decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)), contentPadding: const EdgeInsets.symmetric(horizontal: 12)),
            items: EMAIL_TEMPLATES.map((t) => DropdownMenuItem(value: t.id, child: Text(t.name))).toList(),
            onChanged: onTemplateChanged,
          ),

          // 5. Checkbox QR Code & Preview
          if (selectedTemplateId == 'reminder' || selectedTemplateId == 'schedule') ...[
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  CheckboxListTile(
                    value: includeQR,
                    onChanged: onIncludeQRChanged,
                    title: const Text('Đính kèm mã QR cá nhân'),
                    subtitle: const Text('Mỗi sinh viên sẽ nhận mã QR riêng trong email', style: TextStyle(fontSize: 12)),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    activeColor: Colors.blue,
                  ),

                  // --- HIỂN THỊ PREVIEW NẾU ĐƯỢC CHỌN ---
                  if (includeQR && recipients.isNotEmpty) ...[
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Text(
                            "Xem trước (Sinh viên đầu tiên trong danh sách):",
                            style: TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic),
                          ),
                          const SizedBox(height: 12),
                          // Sử dụng StudentQrCard để hiển thị giống hệt các phần khác của App
                          StudentQrCard(
                            student: recipients.first, // Lấy sinh viên đầu tiên làm mẫu
                            size: 150, // Kích thước nhỏ gọn cho preview
                            showDownloadButton: false, // Không cần nút download ở đây
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],

          // 6. Subject Input
          const SizedBox(height: 16),
          TextField(
            controller: subjectController,
            decoration: const InputDecoration(labelText: 'Tiêu đề', border: OutlineInputBorder(), prefixIcon: Icon(Icons.title)),
          ),

          // 7. Content Input
          const SizedBox(height: 16),
          TextField(
            controller: contentController,
            maxLines: 8,
            decoration: const InputDecoration(labelText: 'Nội dung', border: OutlineInputBorder(), alignLabelWithHint: true),
          ),
        ],
      ),
    );
  }
}