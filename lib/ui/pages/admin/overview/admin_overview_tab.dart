// import 'package:flutter/material.dart';
//
// // Import các file cần thiết
// import '../../../../database/db_helper.dart';
// import '../../../../data/app_constants.dart'; // Đảm bảo chứa STATIONS (st1, st2...)
// import '../../../../models/student.dart';
// import '../../../../models/campaign.dart';
// import '../../../../models/health_record.dart';
// import '../../../../models/email_models.dart';
// import 'bulk_email/bulk_email_dialog.dart';
// import 'bulk_email/email_success_screen.dart';
//
// class OverviewTab extends StatefulWidget {
//   const OverviewTab({super.key});
//
//   @override
//   State<OverviewTab> createState() => _OverviewTabState();
// }
//
// class _OverviewTabState extends State<OverviewTab> {
//   bool _isLoading = true;
//
//   int _totalStudents = 0;
//   double _completionRate = 0.0;
//   Campaign? _currentCampaign;
//   List<Map<String, dynamic>> _stationStats = [];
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
//     List<Student> students = await db.getAllStudents();
//     List<Campaign> campaigns = await db.getAllCampaigns();
//     List<HealthRecord> records = await db.getAllHealthRecords();
//
//     // // 1. Tìm chiến dịch Active (Đang diễn ra)
//     // Campaign? activeCampaign;
//     // final now = DateTime.now();
//     // for (var c in campaigns) {
//     //   try {
//     //     final start = DateTime.parse(c.startDate);
//     //     final end = DateTime.parse(c.endDate);
//     //     if (now.isAfter(start.subtract(const Duration(days: 1))) &&
//     //         now.isBefore(end.add(const Duration(days: 1)))) {
//     //       activeCampaign = c;
//     //       break;
//     //     }
//     //   } catch (_) {}
//     // }
//     // // Fallback: Nếu không có cái nào khớp ngày, lấy cái mới nhất
//     // if (activeCampaign == null && campaigns.isNotEmpty) {
//     //   activeCampaign = campaigns.last;
//     // }
//
//     // --- 1. SẮP XẾP DANH SÁCH: Mới nhất lên đầu ---
//     // Điều này đảm bảo vòng lặp sẽ kiểm tra chiến dịch mới tạo trước
//     if (campaigns.isNotEmpty) {
//       campaigns.sort((a, b) => b.id.compareTo(a.id));
//     }
//
//     // --- 2. TÌM CHIẾN DỊCH ACTIVE ---
//     Campaign? activeCampaign;
//     final now = DateTime.now();
//
//     for (var c in campaigns) {
//       try {
//         final start = DateTime.parse(c.startDate);
//         // Quan trọng: End date thường là 00:00:00, nên cần lấy hết ngày hôm đó
//         // bằng cách xét nó nhỏ hơn ngày hôm sau hoặc cộng thêm 1 ngày như bạn đã làm
//         final end = DateTime.parse(c.endDate);
//
//         // Kiểm tra xem 'now' có nằm trong khoảng [start, end] không
//         // subtract(Duration(days: 1)) để bao gồm cả ngày bắt đầu
//         // add(Duration(days: 1)) để bao gồm cả ngày kết thúc
//         if (now.isAfter(start.subtract(const Duration(days: 1))) &&
//             now.isBefore(end.add(const Duration(days: 1)))) {
//           activeCampaign = c;
//           break; // Tìm thấy cái mới nhất đang active thì dừng ngay
//         }
//       } catch (_) {
//         // Bỏ qua lỗi parse ngày tháng nếu có
//       }
//     }
//
//     // Fallback: Nếu không tìm thấy cái nào Active theo ngày, lấy cái mới nhất (đã sort ở trên)
//     if (activeCampaign == null && campaigns.isNotEmpty) {
//       activeCampaign = campaigns.first; // Lấy .first vì đã sort giảm dần
//     }
//
//     // 2. Lọc sinh viên thuộc chiến dịch Active này (Quan trọng để tính %)
//     int activeCampaignStudentCount = 0;
//     List<int> activeStudentIds = [];
//
//     if (activeCampaign != null) {
//       final activeStudents = students.where((s) => s.campaignId == activeCampaign!.id).toList();
//       activeCampaignStudentCount = activeStudents.length;
//       activeStudentIds = activeStudents.map((s) => s.id).toList();
//     }
//
//     // 3. Tính tỷ lệ hoàn thành TỔNG (4 trạm = xong)
//     // Chỉ tính cho sinh viên trong chiến dịch Active
//     int completedCount = 0;
//     for (var r in records) {
//       if (activeStudentIds.contains(r.studentId) && r.completedStations.length >= 4) {
//         completedCount++;
//       }
//     }
//
//     // 4. Tính thống kê từng trạm (st1...st4)
//     List<Map<String, dynamic>> stats = [];
//     for (var station in STATIONS) {
//       // Đếm số record thuộc chiến dịch này có chứa trạm đó
//       int count = records.where((r) =>
//       activeStudentIds.contains(r.studentId) &&
//           r.completedStations.contains(station.id)
//       ).length;
//
//       // Tính phần trăm trên tổng số sinh viên CỦA CHIẾN DỊCH ĐÓ
//       double percent = activeCampaignStudentCount > 0
//           ? (count / activeCampaignStudentCount)
//           : 0.0;
//
//       stats.add({
//         'id': station.id,
//         'name': station.name,
//         'count': count,
//         'percent': percent,
//       });
//     }
//
//     if (mounted) {
//       setState(() {
//         _totalStudents = activeCampaignStudentCount; // Hiển thị số SV của chiến dịch active
//         _completionRate = activeCampaignStudentCount > 0 ? (completedCount / activeCampaignStudentCount) : 0.0;
//         _currentCampaign = activeCampaign;
//         _stationStats = stats;
//         _isLoading = false;
//       });
//     }
//   }
//
//   void _openBulkEmailDialog() async {
//     final students = await DatabaseHelper.instance.getAllStudents();
//     if (!mounted) return;
//
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (ctx) => BulkEmailDialog(
//         students: students,
//         campaignId: _currentCampaign?.id.toString() ?? '0',
//         onSend: (EmailData data) {
//           Navigator.pop(ctx);
//           Future.delayed(Duration.zero, () {
//             if (mounted) {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => EmailSuccessScreen(
//                     studentCount: data.recipients.length,
//                     onBackToHome: () => Navigator.pop(context),
//                   ),
//                 ),
//               );
//             }
//           });
//         },
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (_isLoading) return const Center(child: CircularProgressIndicator());
//
//     return SafeArea(
//       child: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _buildHeader(),
//             const SizedBox(height: 24),
//             _buildProgressCard(),
//             const SizedBox(height: 24),
//             Row(
//               children: [
//                 const Text('Các trạm khám', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                 const SizedBox(width: 8),
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//                   decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(12)),
//                   child: Text('${STATIONS.length}', style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
//             ListView.separated(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               itemCount: _stationStats.length,
//               separatorBuilder: (_, __) => const SizedBox(height: 12),
//               itemBuilder: (context, index) => _buildStationCard(index),
//             ),
//             const SizedBox(height: 24),
//             if (_currentCampaign != null) _buildCampaignCard(),
//             const SizedBox(height: 80),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // --- UI WIDGETS GIỮ NGUYÊN NHƯ CŨ ---
//   Widget _buildHeader() {
//     return Row(children: [
//       Container(width: 56, height: 56, decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: [Colors.blue, Colors.purple]), boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))]), child: const Center(child: Text('A', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)))),
//       const SizedBox(width: 16),
//       const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Xin chào!', style: TextStyle(color: Colors.grey, fontSize: 14)), Text('Admin Dashboard', style: TextStyle(color: Colors.black87, fontSize: 20, fontWeight: FontWeight.bold))]),
//     ]);
//   }
//
//   Widget _buildProgressCard() {
//     return Container(
//       decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF9333EA), Color(0xFF3B82F6)], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.purple.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8))]),
//       child: Padding(padding: const EdgeInsets.all(24), child: Row(children: [
//         Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Tiến độ khám hôm nay', style: TextStyle(color: Colors.white70, fontSize: 14)), const SizedBox(height: 4), const Text('Tổng quan', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)), const SizedBox(height: 16), ElevatedButton(onPressed: _openBulkEmailDialog, style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF9333EA), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)), child: const Text('Gửi Email', style: TextStyle(fontWeight: FontWeight.bold)))])),
//         SizedBox(width: 100, height: 100, child: Stack(fit: StackFit.expand, children: [CircularProgressIndicator(value: 1, strokeWidth: 8, color: Colors.white.withOpacity(0.2)), CircularProgressIndicator(value: _completionRate, strokeWidth: 8, color: Colors.white, strokeCap: StrokeCap.round), Center(child: Text('${(_completionRate * 100).toInt()}%', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)))]))
//       ])),
//     );
//   }
//
//   Widget _buildStationCard(int index) {
//     final stat = _stationStats[index];
//     final colors = [{'bg': Colors.pink.shade50, 'icon': Colors.pink, 'ring': Colors.pinkAccent}, {'bg': Colors.purple.shade50, 'icon': Colors.purple, 'ring': Colors.purpleAccent}, {'bg': Colors.orange.shade50, 'icon': Colors.orange, 'ring': Colors.orangeAccent}, {'bg': Colors.blue.shade50, 'icon': Colors.blue, 'ring': Colors.blueAccent}];
//     final colorSet = colors[index % colors.length];
//     IconData iconData = [Icons.flash_on, Icons.check_circle_outline, Icons.trending_up, Icons.people_outline][index % 4];
//
//     return Container(
//       padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))], border: Border.all(color: Colors.grey.shade100)),
//       child: Row(children: [
//         Container(width: 48, height: 48, decoration: BoxDecoration(color: colorSet['bg'] as Color, borderRadius: BorderRadius.circular(12)), child: Icon(iconData, color: colorSet['icon'] as Color, size: 24)),
//         const SizedBox(width: 16),
//         Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(stat['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), Text('${stat['count']} sinh viên', style: const TextStyle(color: Colors.grey, fontSize: 13))])),
//         SizedBox(width: 48, height: 48, child: Stack(fit: StackFit.expand, children: [CircularProgressIndicator(value: 1, strokeWidth: 4, color: Colors.grey.shade200), CircularProgressIndicator(value: stat['percent'], strokeWidth: 4, color: colorSet['ring'] as Color, strokeCap: StrokeCap.round), Center(child: Text('${(stat['percent'] * 100).toInt()}%', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)))]))
//       ]),
//     );
//   }
//
//   Widget _buildCampaignCard() {
//     return Container(
//       padding: const EdgeInsets.all(20), decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.blue.shade50, Colors.purple.shade50]), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)]),
//       child: Column(children: [
//         Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.blue.shade100, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.calendar_today, color: Colors.blue, size: 20)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Chiến dịch hiện tại', style: TextStyle(fontSize: 12, color: Colors.grey)), Text(_currentCampaign!.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))])), Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(20)), child: const Row(children: [Icon(Icons.circle, size: 8, color: Colors.white), SizedBox(width: 6), Text('Active', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))]))]),
//         const SizedBox(height: 12),
//         Row(children: [const Icon(Icons.location_on, size: 16, color: Colors.grey), const SizedBox(width: 4), Text(_currentCampaign!.location, style: const TextStyle(color: Colors.grey, fontSize: 13))]),
//       ]),
//     );
//   }
// }



import 'package:flutter/material.dart';

// Import các file cần thiết
import '../../../../database/db_helper.dart';
import '../../../../data/app_constants.dart';
import '../../../../models/student.dart';
import '../../../../models/campaign.dart';
import '../../../../models/health_record.dart';
import '../../../../models/email_models.dart';

import '../../../widgets/logout_helper.dart';
import 'bulk_email/bulk_email_dialog.dart';
import 'bulk_email/email_success_screen.dart';

class OverviewTab extends StatefulWidget {
  const OverviewTab({super.key});

  @override
  State<OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<OverviewTab> {
  bool _isLoading = true;

  int _totalStudents = 0;
  double _completionRate = 0.0;
  Campaign? _currentCampaign;
  List<Map<String, dynamic>> _stationStats = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final db = DatabaseHelper.instance;

    List<Student> students = await db.getAllStudents();
    List<Campaign> campaigns = await db.getAllCampaigns();
    List<HealthRecord> records = await db.getAllHealthRecords();

    // 1. SẮP XẾP DANH SÁCH: Mới nhất lên đầu
    if (campaigns.isNotEmpty) {
      campaigns.sort((a, b) => b.id.compareTo(a.id));
    }

    // 2. TÌM CHIẾN DỊCH ACTIVE
    Campaign? activeCampaign;
    final now = DateTime.now();

    for (var c in campaigns) {
      try {
        final start = DateTime.parse(c.startDate);
        final end = DateTime.parse(c.endDate);

        if (now.isAfter(start.subtract(const Duration(days: 1))) &&
            now.isBefore(end.add(const Duration(days: 1)))) {
          activeCampaign = c;
          break;
        }
      } catch (_) {}
    }

    // Fallback: Nếu không tìm thấy active theo ngày, lấy cái mới nhất
    if (activeCampaign == null && campaigns.isNotEmpty) {
      activeCampaign = campaigns.first;
    }

    // 2. Lọc sinh viên thuộc chiến dịch Active
    int activeCampaignStudentCount = 0;
    List<int> activeStudentIds = [];

    if (activeCampaign != null) {
      final activeStudents = students.where((s) => s.campaignId == activeCampaign!.id).toList();
      activeCampaignStudentCount = activeStudents.length;
      activeStudentIds = activeStudents.map((s) => s.id).toList();
    }

    // 3. Tính tỷ lệ hoàn thành TỔNG
    int completedCount = 0;
    for (var r in records) {
      if (activeStudentIds.contains(r.studentId) && r.completedStations.length >= 4) {
        completedCount++;
      }
    }

    // 4. Tính thống kê từng trạm
    List<Map<String, dynamic>> stats = [];
    for (var station in STATIONS) {
      int count = records.where((r) =>
      activeStudentIds.contains(r.studentId) &&
          r.completedStations.contains(station.id)
      ).length;

      double percent = activeCampaignStudentCount > 0
          ? (count / activeCampaignStudentCount)
          : 0.0;

      stats.add({
        'id': station.id,
        'name': station.name,
        'count': count,
        'percent': percent,
      });
    }

    if (mounted) {
      setState(() {
        _totalStudents = activeCampaignStudentCount;
        _completionRate = activeCampaignStudentCount > 0 ? (completedCount / activeCampaignStudentCount) : 0.0;
        _currentCampaign = activeCampaign;
        _stationStats = stats;
        _isLoading = false;
      });
    }
  }

  void _openBulkEmailDialog() async {
    final students = await DatabaseHelper.instance.getAllStudents();
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => BulkEmailDialog(
        students: students,
        campaignId: _currentCampaign?.id.toString() ?? '0',
        onSend: (EmailData data) {
          Navigator.pop(ctx);
          Future.delayed(Duration.zero, () {
            if (mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EmailSuccessScreen(
                    studentCount: data.recipients.length,
                    onBackToHome: () => Navigator.pop(context),
                  ),
                ),
              );
            }
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildProgressCard(),
            const SizedBox(height: 24),
            Row(
              children: [
                const Text('Các trạm khám', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(12)),
                  child: Text('${STATIONS.length}', style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _stationStats.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) => _buildStationCard(index),
            ),
            const SizedBox(height: 24),
            if (_currentCampaign != null) _buildCampaignCard(),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  // --- UI WIDGETS ---

  // 2. SỬA HÀM HEADER ĐỂ THÊM NÚT LOGOUT
  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 56, height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(colors: [Colors.blue, Colors.purple]),
            boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: const Center(child: Text('A', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold))),
        ),
        const SizedBox(width: 16),
        const Expanded( // Dùng Expanded để đẩy nội dung sang trái, nhường chỗ cho nút logout
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Xin chào!', style: TextStyle(color: Colors.grey, fontSize: 14)),
              Text('Admin Dashboard', style: TextStyle(color: Colors.black87, fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        // NÚT LOGOUT ĐƯỢC THÊM VÀO ĐÂY
        IconButton(
          icon: const Icon(Icons.logout, color: Colors.grey),
          tooltip: 'Đăng xuất',
          onPressed: () {
            LogoutHelper.logout(context);
          },
        ),
      ],
    );
  }

  Widget _buildProgressCard() {
    return Container(
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF9333EA), Color(0xFF3B82F6)], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.purple.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8))]),
      child: Padding(padding: const EdgeInsets.all(24), child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Tiến độ khám hôm nay', style: TextStyle(color: Colors.white70, fontSize: 14)), const SizedBox(height: 4), const Text('Tổng quan', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)), const SizedBox(height: 16), ElevatedButton(onPressed: _openBulkEmailDialog, style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF9333EA), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)), child: const Text('Gửi Email', style: TextStyle(fontWeight: FontWeight.bold)))])),
        SizedBox(width: 100, height: 100, child: Stack(fit: StackFit.expand, children: [CircularProgressIndicator(value: 1, strokeWidth: 8, color: Colors.white.withOpacity(0.2)), CircularProgressIndicator(value: _completionRate, strokeWidth: 8, color: Colors.white, strokeCap: StrokeCap.round), Center(child: Text('${(_completionRate * 100).toInt()}%', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)))]))
      ])),
    );
  }

  Widget _buildStationCard(int index) {
    final stat = _stationStats[index];
    final colors = [{'bg': Colors.pink.shade50, 'icon': Colors.pink, 'ring': Colors.pinkAccent}, {'bg': Colors.purple.shade50, 'icon': Colors.purple, 'ring': Colors.purpleAccent}, {'bg': Colors.orange.shade50, 'icon': Colors.orange, 'ring': Colors.orangeAccent}, {'bg': Colors.blue.shade50, 'icon': Colors.blue, 'ring': Colors.blueAccent}];
    final colorSet = colors[index % colors.length];
    IconData iconData = [Icons.flash_on, Icons.check_circle_outline, Icons.trending_up, Icons.people_outline][index % 4];

    return Container(
      padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))], border: Border.all(color: Colors.grey.shade100)),
      child: Row(children: [
        Container(width: 48, height: 48, decoration: BoxDecoration(color: colorSet['bg'] as Color, borderRadius: BorderRadius.circular(12)), child: Icon(iconData, color: colorSet['icon'] as Color, size: 24)),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(stat['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), Text('${stat['count']} sinh viên', style: const TextStyle(color: Colors.grey, fontSize: 13))])),
        SizedBox(width: 48, height: 48, child: Stack(fit: StackFit.expand, children: [CircularProgressIndicator(value: 1, strokeWidth: 4, color: Colors.grey.shade200), CircularProgressIndicator(value: stat['percent'], strokeWidth: 4, color: colorSet['ring'] as Color, strokeCap: StrokeCap.round), Center(child: Text('${(stat['percent'] * 100).toInt()}%', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)))]))
      ]),
    );
  }

  Widget _buildCampaignCard() {
    return Container(
      padding: const EdgeInsets.all(20), decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.blue.shade50, Colors.purple.shade50]), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)]),
      child: Column(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.blue.shade100, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.calendar_today, color: Colors.blue, size: 20)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Chiến dịch hiện tại', style: TextStyle(fontSize: 12, color: Colors.grey)), Text(_currentCampaign!.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))])), Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(20)), child: const Row(children: [Icon(Icons.circle, size: 8, color: Colors.white), SizedBox(width: 6), Text('Active', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))]))]),
        const SizedBox(height: 12),
        Row(children: [const Icon(Icons.location_on, size: 16, color: Colors.grey), const SizedBox(width: 4), Text(_currentCampaign!.location, style: const TextStyle(color: Colors.grey, fontSize: 13))]),
      ]),
    );
  }
}