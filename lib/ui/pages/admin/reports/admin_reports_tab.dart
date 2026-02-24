// import 'package:flutter/material.dart';
// import '../../../../database/db_helper.dart';
// import '../../../../models/health_record.dart';
// import '../../../../models/student.dart';
// import '../../../../models/campaign.dart';
//
// // IMPORT CÁC WIDGET CON
// import 'widgets/report_filter_card.dart';
// import 'widgets/report_summary_section.dart';
// import 'widgets/report_chart_section.dart';
// import 'widgets/report_detail_table.dart';
//
// class ReportsTab extends StatefulWidget {
//   const ReportsTab({super.key});
//
//   @override
//   State<ReportsTab> createState() => _ReportsTabState();
// }
//
// class _ReportsTabState extends State<ReportsTab> {
//   List<Campaign> _campaigns = [];
//   List<Student> _students = [];
//   List<HealthRecord> _healthRecords = [];
//
//   int _selectedCampaignId = 0;
//   String _selectedClass = 'all';
//   bool _isLoading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadData();
//   }
//
//   Future<void> _loadData() async {
//     setState(() => _isLoading = true);
//     final db = DatabaseHelper.instance;
//
//     // Lấy dữ liệu từ DB
//     List<Campaign> campaigns = await db.getAllCampaigns();
//     List<Student> students = await db.getAllStudents();
//     List<HealthRecord> records = await db.getAllHealthRecords();
//
//     if (mounted) {
//       setState(() {
//         _campaigns = campaigns;
//         _students = students;
//         _healthRecords = records;
//
//         // Tự động chọn chiến dịch mới nhất nếu chưa chọn
//         if (_campaigns.isNotEmpty && _selectedCampaignId == 0) {
//           _campaigns.sort((a, b) => b.id.compareTo(a.id)); // Sắp xếp giảm dần theo ID
//           _selectedCampaignId = _campaigns.first.id;
//         }
//
//         _isLoading = false;
//       });
//     }
//   }
//
//   // --- LOGIC TÍNH TOÁN BMI (ĐÃ SỬA LỖI) ---
//   Map<String, dynamic>? _calculateBmiStats() {
//     final completedRecords = _healthRecords.where((r) {
//       // 1. Tìm sinh viên sở hữu hồ sơ này
//       // Dùng orElse để trả về object rỗng nếu không tìm thấy (tránh lỗi crash)
//       final student = _students.firstWhere(
//               (s) => s.id == r.studentId,
//           orElse: () => Student(id: -1, mssv: '', name: '', className: '', email: '', campaignId: 0)
//       );
//
//       // Nếu không tìm thấy sinh viên hoặc sinh viên ID = -1 -> Bỏ qua
//       if (student.id == -1) return false;
//
//       // 2. Lọc theo Chiến dịch đang chọn (QUAN TRỌNG)
//       if (student.campaignId != _selectedCampaignId) return false;
//
//       // 3. Lọc theo Lớp (Nếu có chọn)
//       if (_selectedClass != 'all' && student.className != _selectedClass) return false;
//
//       // 4. ĐIỀU KIỆN QUAN TRỌNG NHẤT:
//       // Chỉ cần có chỉ số BMI hợp lệ là tính vào báo cáo.
//       // KHÔNG bắt buộc phải hoàn thành đủ 4 trạm (length < 4) như trước.
//       if (r.bmi == null || r.bmi! <= 0) return false;
//
//       return true;
//     }).toList();
//
//     final total = completedRecords.length;
//
//     // Nếu không có dữ liệu
//     if (total == 0) return null;
//
//     int underweight = 0;
//     int normal = 0;
//     int overweight = 0;
//     int obese = 0;
//
//     for (var r in completedRecords) {
//       if (r.bmi! < 18.5) {
//         underweight++;
//       } else if (r.bmi! < 23) {
//         normal++; // Chuẩn Châu Á
//       } else if (r.bmi! < 25) {
//         overweight++;
//       } else {
//         obese++;
//       }
//     }
//
//     return {
//       'total': total,
//       'underweight': underweight,
//       'normal': normal,
//       'overweight': overweight,
//       'obese': obese,
//       'underweightPercent': (underweight / total) * 100,
//       'normalPercent': (normal / total) * 100,
//       'overweightPercent': (overweight / total) * 100,
//       'obesePercent': (obese / total) * 100,
//     };
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     // Lấy danh sách lớp unique thuộc chiến dịch đang chọn
//     final classes = _students
//         .where((s) => s.campaignId == _selectedCampaignId)
//         .map((s) => s.className)
//         .toSet()
//         .toList()..sort();
//
//     final bmiStats = _calculateBmiStats();
//
//     return SafeArea(
//       child: SingleChildScrollView(
//         child: Column(
//           children: [
//             // Header
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(colors: [Colors.blueAccent, Colors.blue]),
//               ),
//               child: const Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text('Báo cáo & Thống kê', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
//                   SizedBox(height: 8),
//                   Text('Phân tích sinh viên có dữ liệu đo đạc (BMI)', style: TextStyle(color: Colors.white70)),
//                 ],
//               ),
//             ),
//
//             // Body
//             Padding(
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 children: [
//                   // Filter Card
//                   if (_campaigns.isNotEmpty)
//                     ReportFilterCard(
//                       campaigns: _campaigns,
//                       classes: classes,
//                       selectedCampaignId: _selectedCampaignId,
//                       selectedClass: _selectedClass,
//                       onCampaignChanged: (val) {
//                         if (val != null) {
//                           setState(() {
//                             _selectedCampaignId = val;
//                             _selectedClass = 'all'; // Reset lớp khi đổi chiến dịch
//                           });
//                         }
//                       },
//                       onClassChanged: (val) {
//                         if (val != null) setState(() => _selectedClass = val);
//                       },
//                     ),
//
//                   const SizedBox(height: 24),
//
//                   // Content
//                   if (bmiStats == null)
//                     const Center(
//                       child: Padding(
//                         padding: EdgeInsets.all(32),
//                         child: Column(
//                           children: [
//                             Icon(Icons.bar_chart, size: 64, color: Colors.grey),
//                             SizedBox(height: 16),
//                             Text('Chưa có dữ liệu BMI cho bộ lọc này', style: TextStyle(color: Colors.grey)),
//                           ],
//                         ),
//                       ),
//                     )
//                   else ...[
//                     ReportSummarySection(stats: bmiStats),
//                     const SizedBox(height: 24),
//                     ReportChartSection(stats: bmiStats),
//                     const SizedBox(height: 24),
//                     ReportDetailTable(stats: bmiStats),
//                     const SizedBox(height: 80),
//                   ]
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }



import 'package:flutter/material.dart';
import '../../../../database/db_helper.dart';
import '../../../../models/health_record.dart';
import '../../../../models/student.dart';
import '../../../../models/campaign.dart';

// IMPORT CÁC WIDGET CON
import '../../../widgets/logout_helper.dart';
import 'widgets/report_filter_card.dart';
import 'widgets/report_summary_section.dart';
import 'widgets/report_chart_section.dart';
import 'widgets/report_detail_table.dart';

class ReportsTab extends StatefulWidget {
  const ReportsTab({super.key});

  @override
  State<ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends State<ReportsTab> {
  List<Campaign> _campaigns = [];
  List<Student> _students = [];
  List<HealthRecord> _healthRecords = [];

  int _selectedCampaignId = 0;
  String _selectedClass = 'all';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final db = DatabaseHelper.instance;

    // Lấy dữ liệu từ DB
    List<Campaign> campaigns = await db.getAllCampaigns();
    List<Student> students = await db.getAllStudents();
    List<HealthRecord> records = await db.getAllHealthRecords();

    if (mounted) {
      setState(() {
        _campaigns = campaigns;
        _students = students;
        _healthRecords = records;

        // Tự động chọn chiến dịch mới nhất nếu chưa chọn
        if (_campaigns.isNotEmpty && _selectedCampaignId == 0) {
          _campaigns.sort((a, b) => b.id.compareTo(a.id)); // Sắp xếp giảm dần theo ID
          _selectedCampaignId = _campaigns.first.id;
        }

        _isLoading = false;
      });
    }
  }

  // --- LOGIC TÍNH TOÁN BMI ---
  Map<String, dynamic>? _calculateBmiStats() {
    final completedRecords = _healthRecords.where((r) {
      final student = _students.firstWhere(
              (s) => s.id == r.studentId,
          orElse: () => Student(id: -1, mssv: '', name: '', className: '', email: '', campaignId: 0)
      );

      if (student.id == -1) return false;
      if (student.campaignId != _selectedCampaignId) return false;
      if (_selectedClass != 'all' && student.className != _selectedClass) return false;
      if (r.bmi == null || r.bmi! <= 0) return false;

      return true;
    }).toList();

    final total = completedRecords.length;
    if (total == 0) return null;

    int underweight = 0;
    int normal = 0;
    int overweight = 0;
    int obese = 0;

    for (var r in completedRecords) {
      if (r.bmi! < 18.5) {
        underweight++;
      } else if (r.bmi! < 23) {
        normal++; // Chuẩn Châu Á
      } else if (r.bmi! < 25) {
        overweight++;
      } else {
        obese++;
      }
    }

    return {
      'total': total,
      'underweight': underweight,
      'normal': normal,
      'overweight': overweight,
      'obese': obese,
      'underweightPercent': (underweight / total) * 100,
      'normalPercent': (normal / total) * 100,
      'overweightPercent': (overweight / total) * 100,
      'obesePercent': (obese / total) * 100,
    };
  }

  @override
  Widget build(BuildContext context) {
    // Lấy danh sách lớp unique thuộc chiến dịch đang chọn
    final classes = _students
        .where((s) => s.campaignId == _selectedCampaignId)
        .map((s) => s.className)
        .toSet()
        .toList()..sort();

    final bmiStats = _calculateBmiStats();

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          children: [
            // Header với Gradient
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Colors.blueAccent, Colors.blue]),
              ),
              child: Row( // Sửa Column thành Row để chứa nút Logout
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded( // Nội dung Text bên trái
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Báo cáo & Thống kê', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                        SizedBox(height: 8),
                        Text('Phân tích sinh viên có dữ liệu đo đạc (BMI)', style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),

                  // 2. NÚT LOGOUT ĐƯỢC THÊM TẠI ĐÂY
                  IconButton(
                    icon: const Icon(Icons.logout, color: Colors.white), // Icon màu trắng cho nổi trên nền xanh
                    tooltip: 'Đăng xuất',
                    onPressed: () {
                      LogoutHelper.logout(context);
                    },
                  ),
                ],
              ),
            ),

            // Body
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Filter Card
                  if (_campaigns.isNotEmpty)
                    ReportFilterCard(
                      campaigns: _campaigns,
                      classes: classes,
                      selectedCampaignId: _selectedCampaignId,
                      selectedClass: _selectedClass,
                      onCampaignChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedCampaignId = val;
                            _selectedClass = 'all'; // Reset lớp khi đổi chiến dịch
                          });
                        }
                      },
                      onClassChanged: (val) {
                        if (val != null) setState(() => _selectedClass = val);
                      },
                    ),

                  const SizedBox(height: 24),

                  // Content
                  if (bmiStats == null)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Column(
                          children: [
                            Icon(Icons.bar_chart, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text('Chưa có dữ liệu BMI cho bộ lọc này', style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    ReportSummarySection(stats: bmiStats),
                    const SizedBox(height: 24),

                    // Nếu bạn muốn hiển thị cả biểu đồ cột (đã tạo ở bước trước)
                    // ReportBarChartSection(stats: bmiStats),
                    // const SizedBox(height: 24),

                    ReportChartSection(stats: bmiStats),
                    const SizedBox(height: 24),
                    ReportDetailTable(stats: bmiStats),
                    const SizedBox(height: 80),
                  ]
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}