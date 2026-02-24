// // import 'package:flutter/material.dart';
// // import 'package:group_6/ui/pages/admin/campaigns/widgets/create_campaign_dialog.dart';
// // import '../../../../database/db_helper.dart';
// // import '../../../../models/campaign.dart';
// // import '../../../../models/health_record.dart';
// // import '../../../../models/student.dart';
// // import '../general/delete_confirm_dialog.dart';
// // import 'widgets/campaign_detail_screen.dart';
// // import 'package:intl/intl.dart'; // Import thư viện định dạng
// //
// //
// // class CampaignsTab extends StatefulWidget {
// //   const CampaignsTab({super.key});
// //
// //   @override
// //   State<CampaignsTab> createState() => _CampaignsTabState();
// // }
// //
// // class _CampaignsTabState extends State<CampaignsTab> {
// //   List<Campaign> _campaigns = [];
// //   List<HealthRecord> _healthRecords = [];
// //   List<Student> _students = [];
// //   bool _isLoading = true;
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadData();
// //   }
// //
// //   Future<void> _loadData() async {
// //     setState(() => _isLoading = true);
// //     final db = DatabaseHelper.instance;
// //     final campaigns = await db.getAllCampaigns();
// //     final records = await db.getAllHealthRecords();
// //     final students = await db.getAllStudents();
// //
// //     if (mounted) {
// //       setState(() {
// //         _campaigns = campaigns;
// //         _healthRecords = records;
// //         _students = students;
// //         _isLoading = false;
// //       });
// //     }
// //   }
// //
// //   Map<String, int> _getCampaignStats(int campaignId) {
// //     final campaignStudents = _students.where((s) => s.campaignId == campaignId).toList();
// //     final total = campaignStudents.length;
// //     int completed = 0;
// //     int inProgress = 0;
// //
// //     for (var student in campaignStudents) {
// //       try {
// //         final record = _healthRecords.firstWhere((r) => r.studentId == student.id);
// //         if (record.completedStations.length >= 4) {
// //           completed++;
// //         } else if (record.completedStations.isNotEmpty) {
// //           inProgress++;
// //         }
// //       } catch (_) {}
// //     }
// //
// //     return {'total': total, 'completed': completed, 'inProgress': inProgress};
// //   }
// //
// //   void _openCreateDialog() {
// //     showDialog(
// //       context: context,
// //       builder: (_) => CreateCampaignDialog(
// //         onSuccess: () {
// //           _loadData();
// //           ScaffoldMessenger.of(context).showSnackBar(
// //             const SnackBar(content: Text('Tạo chiến dịch thành công!'), backgroundColor: Colors.green),
// //           );
// //         },
// //       ),
// //     );
// //   }
// //
// //   void _openEditDialog(Campaign campaign) {
// //     showDialog(
// //       context: context,
// //       builder: (_) => CreateCampaignDialog(
// //         campaign: campaign,
// //         onSuccess: () {
// //           _loadData();
// //           ScaffoldMessenger.of(context).showSnackBar(
// //             const SnackBar(content: Text('Cập nhật thành công!'), backgroundColor: Colors.blue),
// //           );
// //         },
// //       ),
// //     );
// //   }
// //
// //   void _deleteCampaign(Campaign campaign) {
// //     showDialog(
// //       context: context,
// //       builder: (_) => DeleteConfirmDialog(
// //         title: 'Xóa chiến dịch',
// //         content: 'Bạn có chắc chắn muốn xóa chiến dịch "${campaign.name}" không? \nLưu ý: Hành động này không thể hoàn tác.',
// //         onConfirm: () async {
// //           await DatabaseHelper.instance.deleteCampaign(campaign.id);
// //           if (mounted) {
// //             _loadData();
// //             ScaffoldMessenger.of(context).showSnackBar(
// //               const SnackBar(content: Text('Đã xóa chiến dịch'), backgroundColor: Colors.red),
// //             );
// //           }
// //         },
// //       ),
// //     );
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final ongoingCount = _campaigns.where((c) => c.status == 'ongoing').length;
// //     final upcomingCount = _campaigns.where((c) => c.status == 'upcoming').length;
// //
// //     // --- THÊM SafeArea TẠI ĐÂY ---
// //     return SafeArea(
// //       child: SingleChildScrollView(
// //         padding: const EdgeInsets.all(16),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             const Row(
// //               children: [
// //                 CircleAvatar(
// //                   radius: 24,
// //                   backgroundColor: Colors.purple,
// //                   child: Icon(Icons.calendar_today, color: Colors.white),
// //                 ),
// //                 SizedBox(width: 12),
// //                 Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Text('Quản lý', style: TextStyle(color: Colors.grey)),
// //                     Text('Chiến dịch', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
// //                   ],
// //                 )
// //               ],
// //             ),
// //             const SizedBox(height: 24),
// //             Row(
// //               children: [
// //                 _buildOverviewCard('Tổng số', _campaigns.length, Colors.purple, Icons.calendar_today),
// //                 const SizedBox(width: 12),
// //                 _buildOverviewCard('Đang diễn ra', ongoingCount, Colors.green, Icons.check_circle),
// //                 const SizedBox(width: 12),
// //                 _buildOverviewCard('Sắp tới', upcomingCount, Colors.grey, Icons.schedule),
// //               ],
// //             ),
// //             const SizedBox(height: 24),
// //             SizedBox(
// //               width: double.infinity,
// //               height: 50,
// //               child: ElevatedButton.icon(
// //                 onPressed: _openCreateDialog,
// //                 icon: const Icon(Icons.add),
// //                 label: const Text('Tạo chiến dịch mới', style: TextStyle(fontSize: 16)),
// //                 style: ElevatedButton.styleFrom(
// //                   backgroundColor: Colors.purple,
// //                   foregroundColor: Colors.white,
// //                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
// //                 ),
// //               ),
// //             ),
// //             const SizedBox(height: 24),
// //             const Text('Danh sách chiến dịch', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
// //             const SizedBox(height: 12),
// //             if (_isLoading)
// //               const Center(child: CircularProgressIndicator())
// //             else if (_campaigns.isEmpty)
// //               const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('Chưa có chiến dịch nào')))
// //             else
// //               ListView.separated(
// //                 shrinkWrap: true,
// //                 physics: const NeverScrollableScrollPhysics(),
// //                 itemCount: _campaigns.length,
// //                 separatorBuilder: (_, __) => const SizedBox(height: 16),
// //                 itemBuilder: (context, index) {
// //                   final campaign = _campaigns[index];
// //                   final stats = _getCampaignStats(campaign.id);
// //                   return _buildCampaignItem(campaign, stats);
// //                 },
// //               ),
// //             const SizedBox(height: 80),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _buildOverviewCard(String label, int count, Color color, IconData icon) {
// //     return Expanded(
// //       child: Container(
// //         padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
// //         decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
// //         child: Column(
// //           children: [
// //             Container(
// //               padding: const EdgeInsets.all(8),
// //               decoration: BoxDecoration(color: color.withOpacity(0.2), shape: BoxShape.circle),
// //               child: Icon(icon, color: color, size: 20),
// //             ),
// //             const SizedBox(height: 8),
// //             Text('$count', style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
// //             Text(label, style: TextStyle(color: color, fontSize: 12), textAlign: TextAlign.center),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _buildCampaignItem(Campaign campaign, Map<String, int> stats) {
// //     final completionRate = stats['total']! > 0 ? (stats['completed']! / stats['total']!) : 0.0;
// //     return Card(
// //       elevation: 2,
// //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
// //       child: Padding(
// //         padding: const EdgeInsets.all(16),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             Row(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Container(
// //                   width: 48, height: 48,
// //                   decoration: BoxDecoration(
// //                     gradient: const LinearGradient(colors: [Colors.purple, Colors.blue]),
// //                     borderRadius: BorderRadius.circular(12),
// //                   ),
// //                   child: const Icon(Icons.event_note, color: Colors.white),
// //                 ),
// //                 const SizedBox(width: 12),
// //                 Expanded(
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       Text(campaign.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
// //                       const SizedBox(height: 4),
// //                       _buildStatusChip(campaign.status),
// //                     ],
// //                   ),
// //                 ),
// //                 PopupMenuButton<String>(
// //                   onSelected: (value) {
// //                     if (value == 'edit') _openEditDialog(campaign);
// //                     if (value == 'delete') _deleteCampaign(campaign);
// //                   },
// //                   itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
// //                     const PopupMenuItem<String>(
// //                       value: 'edit',
// //                       child: Row(children: [Icon(Icons.edit, size: 20, color: Colors.blue), SizedBox(width: 8), Text('Chỉnh sửa')]),
// //                     ),
// //                     const PopupMenuItem<String>(
// //                       value: 'delete',
// //                       child: Row(children: [Icon(Icons.delete, size: 20, color: Colors.red), SizedBox(width: 8), Text('Xóa')]),
// //                     ),
// //                   ],
// //                   child: const Icon(Icons.more_vert, color: Colors.grey),
// //                 ),
// //               ],
// //             ),
// //             const SizedBox(height: 16),
// //             _buildInfoRow(Icons.calendar_today, '${campaign.startDate} - ${campaign.endDate}'),
// //             const SizedBox(height: 8),
// //             _buildInfoRow(Icons.location_on, campaign.location),
// //             const SizedBox(height: 16),
// //             Row(
// //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //               children: [
// //                 const Text('Tiến độ hoàn thành', style: TextStyle(fontSize: 12, color: Colors.grey)),
// //                 Text('${stats['completed']}/${stats['total']}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.purple)),
// //               ],
// //             ),
// //             const SizedBox(height: 4),
// //             ClipRRect(
// //               borderRadius: BorderRadius.circular(4),
// //               child: LinearProgressIndicator(
// //                 value: completionRate,
// //                 minHeight: 8,
// //                 backgroundColor: Colors.grey.shade100,
// //                 valueColor: const AlwaysStoppedAnimation(Colors.purple),
// //               ),
// //             ),
// //             const SizedBox(height: 16),
// //             SizedBox(
// //               width: double.infinity,
// //               child: OutlinedButton.icon(
// //                 onPressed: () {
// //                   Navigator.push(context, MaterialPageRoute(builder: (_) => CampaignDetailScreen(campaign: campaign)));
// //                 },
// //                 icon: const Icon(Icons.visibility, size: 16),
// //                 label: const Text('Xem chi tiết'),
// //                 style: OutlinedButton.styleFrom(
// //                   foregroundColor: Colors.purple,
// //                   side: const BorderSide(color: Colors.purple),
// //                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
// //                 ),
// //               ),
// //             )
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _buildInfoRow(IconData icon, String text) => Row(
// //     children: [
// //       Icon(icon, size: 16, color: Colors.grey),
// //       const SizedBox(width: 8),
// //       Expanded(child: Text(text, style: const TextStyle(color: Colors.grey, fontSize: 13))),
// //     ],
// //   );
// //
// //   Widget _buildStatusChip(String status) {
// //     Color color;
// //     String text;
// //     switch (status) {
// //       case 'ongoing': color = Colors.green; text = 'Đang diễn ra'; break;
// //       case 'upcoming': color = Colors.blue; text = 'Sắp tới'; break;
// //       default: color = Colors.grey; text = 'Đã kết thúc';
// //     }
// //     return Container(
// //       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
// //       decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
// //       child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
// //     );
// //   }
// // }
//
//
//
//
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart'; // Import thư viện định dạng ngày
//
// // Import các file database và models
// import '../../../../database/db_helper.dart';
// import '../../../../models/campaign.dart';
// import '../../../../models/health_record.dart';
// import '../../../../models/student.dart';
//
// // Import các widget con
// import '../general/delete_confirm_dialog.dart';
// import 'widgets/create_campaign_dialog.dart';
// import 'widgets/campaign_detail_screen.dart';
//
// class CampaignsTab extends StatefulWidget {
//   const CampaignsTab({super.key});
//
//   @override
//   State<CampaignsTab> createState() => _CampaignsTabState();
// }
//
// class _CampaignsTabState extends State<CampaignsTab> {
//   List<Campaign> _campaigns = [];
//   List<HealthRecord> _healthRecords = [];
//   List<Student> _students = [];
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
//     final campaigns = await db.getAllCampaigns();
//     final records = await db.getAllHealthRecords();
//     final students = await db.getAllStudents();
//
//     // Sắp xếp chiến dịch mới nhất lên đầu
//     if (campaigns.isNotEmpty) {
//       campaigns.sort((a, b) => b.id.compareTo(a.id));
//     }
//
//     if (mounted) {
//       setState(() {
//         _campaigns = campaigns;
//         _healthRecords = records;
//         _students = students;
//         _isLoading = false;
//       });
//     }
//   }
//
//   // --- HÀM ĐỊNH DẠNG NGÀY (yyyy-MM-dd -> dd/MM/yyyy) ---
//   String _formatDate(String dateString) {
//     try {
//       if (dateString.isEmpty) return 'N/A';
//       DateTime parsedDate = DateTime.parse(dateString);
//       return DateFormat('dd/MM/yyyy').format(parsedDate);
//     } catch (e) {
//       return dateString; // Trả về nguyên gốc nếu lỗi
//     }
//   }
//
//   // --- HÀM TÍNH TOÁN TIẾN ĐỘ ---
//   Map<String, int> _getCampaignStats(int campaignId) {
//     final campaignStudents = _students.where((s) => s.campaignId == campaignId).toList();
//     final total = campaignStudents.length;
//     int completed = 0;
//     int inProgress = 0;
//
//     for (var student in campaignStudents) {
//       try {
//         // Tìm hồ sơ sức khỏe của sinh viên
//         final record = _healthRecords.firstWhere(
//               (r) => r.studentId == student.id,
//           orElse: () => HealthRecord(id: -1, studentId: -1, completedStations: [], campaignId: 0),
//         );
//
//         if (record.id != -1) {
//           if (record.completedStations.length >= 4) {
//             completed++;
//           } else if (record.completedStations.isNotEmpty) {
//             inProgress++;
//           }
//         }
//       } catch (_) {}
//     }
//
//     return {'total': total, 'completed': completed, 'inProgress': inProgress};
//   }
//
//   // --- XÁC ĐỊNH TRẠNG THÁI DỰA TRÊN NGÀY THÁNG ---
//   String _getCampaignStatus(Campaign c) {
//     try {
//       final start = DateTime.parse(c.startDate);
//       final end = DateTime.parse(c.endDate);
//       final now = DateTime.now();
//
//       if (now.isBefore(start.subtract(const Duration(days: 1)))) {
//         return 'upcoming';
//       } else if (now.isAfter(end.add(const Duration(days: 1)))) {
//         return 'completed';
//       } else {
//         return 'ongoing';
//       }
//     } catch (_) {
//       return 'upcoming';
//     }
//   }
//
//   // --- CÁC HÀM XỬ LÝ SỰ KIỆN ---
//   void _openCreateDialog() {
//     showDialog(
//       context: context,
//       builder: (_) => CreateCampaignDialog(
//         onSuccess: () {
//           _loadData();
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text('Tạo chiến dịch thành công!'), backgroundColor: Colors.green),
//           );
//         },
//       ),
//     );
//   }
//
//   void _openEditDialog(Campaign campaign) {
//     showDialog(
//       context: context,
//       builder: (_) => CreateCampaignDialog(
//         campaign: campaign,
//         onSuccess: () {
//           _loadData();
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text('Cập nhật thành công!'), backgroundColor: Colors.blue),
//           );
//         },
//       ),
//     );
//   }
//
//   void _deleteCampaign(Campaign campaign) {
//     showDialog(
//       context: context,
//       builder: (_) => DeleteConfirmDialog(
//         title: 'Xóa chiến dịch',
//         content: 'Bạn có chắc chắn muốn xóa chiến dịch "${campaign.name}" không? \nLưu ý: Hành động này không thể hoàn tác.',
//         onConfirm: () async {
//           await DatabaseHelper.instance.deleteCampaign(campaign.id);
//           if (mounted) {
//             _loadData();
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(content: Text('Đã xóa chiến dịch'), backgroundColor: Colors.red),
//             );
//           }
//         },
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     // Tính toán số lượng cho các thẻ Overview
//     int ongoingCount = 0;
//     int upcomingCount = 0;
//
//     for (var c in _campaigns) {
//       String status = _getCampaignStatus(c);
//       if (status == 'ongoing') ongoingCount++;
//       if (status == 'upcoming') upcomingCount++;
//     }
//
//     return SafeArea(
//       child: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Header
//             const Row(
//               children: [
//                 CircleAvatar(
//                   radius: 24,
//                   backgroundColor: Colors.purple,
//                   child: Icon(Icons.calendar_today, color: Colors.white),
//                 ),
//                 SizedBox(width: 12),
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text('Quản lý', style: TextStyle(color: Colors.grey)),
//                     Text('Chiến dịch', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//                   ],
//                 )
//               ],
//             ),
//             const SizedBox(height: 24),
//
//             // Overview Cards
//             Row(
//               children: [
//                 _buildOverviewCard('Tổng số', _campaigns.length, Colors.purple, Icons.calendar_today),
//                 const SizedBox(width: 12),
//                 _buildOverviewCard('Đang diễn ra', ongoingCount, Colors.green, Icons.check_circle),
//                 const SizedBox(width: 12),
//                 _buildOverviewCard('Sắp tới', upcomingCount, Colors.grey, Icons.schedule),
//               ],
//             ),
//             const SizedBox(height: 24),
//
//             // Button Tạo mới
//             SizedBox(
//               width: double.infinity,
//               height: 50,
//               child: ElevatedButton.icon(
//                 onPressed: _openCreateDialog,
//                 icon: const Icon(Icons.add),
//                 label: const Text('Tạo chiến dịch mới', style: TextStyle(fontSize: 16)),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.purple,
//                   foregroundColor: Colors.white,
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 24),
//
//             // Danh sách
//             const Text('Danh sách chiến dịch', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//             const SizedBox(height: 12),
//
//             if (_isLoading)
//               const Center(child: CircularProgressIndicator())
//             else if (_campaigns.isEmpty)
//               const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('Chưa có chiến dịch nào')))
//             else
//               ListView.separated(
//                 shrinkWrap: true,
//                 physics: const NeverScrollableScrollPhysics(),
//                 itemCount: _campaigns.length,
//                 separatorBuilder: (_, __) => const SizedBox(height: 16),
//                 itemBuilder: (context, index) {
//                   final campaign = _campaigns[index];
//                   final stats = _getCampaignStats(campaign.id);
//                   return _buildCampaignItem(campaign, stats);
//                 },
//               ),
//             const SizedBox(height: 80),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildOverviewCard(String label, int count, Color color, IconData icon) {
//     return Expanded(
//       child: Container(
//         padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
//         decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
//         child: Column(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(color: color.withOpacity(0.2), shape: BoxShape.circle),
//               child: Icon(icon, color: color, size: 20),
//             ),
//             const SizedBox(height: 8),
//             Text('$count', style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
//             Text(label, style: TextStyle(color: color, fontSize: 12), textAlign: TextAlign.center),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildCampaignItem(Campaign campaign, Map<String, int> stats) {
//     final completionRate = stats['total']! > 0 ? (stats['completed']! / stats['total']!) : 0.0;
//
//     // Tính trạng thái hiển thị
//     String status = _getCampaignStatus(campaign);
//
//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Container(
//                   width: 48, height: 48,
//                   decoration: BoxDecoration(
//                     gradient: const LinearGradient(colors: [Colors.purple, Colors.blue]),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: const Icon(Icons.event_note, color: Colors.white),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(campaign.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//                       const SizedBox(height: 4),
//                       _buildStatusChip(status),
//                     ],
//                   ),
//                 ),
//                 // Menu Edit/Delete
//                 PopupMenuButton<String>(
//                   onSelected: (value) {
//                     if (value == 'edit') _openEditDialog(campaign);
//                     if (value == 'delete') _deleteCampaign(campaign);
//                   },
//                   itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
//                     const PopupMenuItem<String>(
//                       value: 'edit',
//                       child: Row(children: [Icon(Icons.edit, size: 20, color: Colors.blue), SizedBox(width: 8), Text('Chỉnh sửa')]),
//                     ),
//                     const PopupMenuItem<String>(
//                       value: 'delete',
//                       child: Row(children: [Icon(Icons.delete, size: 20, color: Colors.red), SizedBox(width: 8), Text('Xóa')]),
//                     ),
//                   ],
//                   child: const Icon(Icons.more_vert, color: Colors.grey),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//
//             // HIỂN THỊ NGÀY THÁNG ĐÃ ĐỊNH DẠNG (dd/MM/yyyy)
//             _buildInfoRow(
//                 Icons.calendar_today,
//                 '${_formatDate(campaign.startDate)} - ${_formatDate(campaign.endDate)}'
//             ),
//
//             const SizedBox(height: 8),
//             _buildInfoRow(Icons.location_on, campaign.location),
//
//             const SizedBox(height: 16),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text('Tiến độ hoàn thành', style: TextStyle(fontSize: 12, color: Colors.grey)),
//                 Text('${stats['completed']}/${stats['total']}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.purple)),
//               ],
//             ),
//             const SizedBox(height: 4),
//             ClipRRect(
//               borderRadius: BorderRadius.circular(4),
//               child: LinearProgressIndicator(
//                 value: completionRate,
//                 minHeight: 8,
//                 backgroundColor: Colors.grey.shade100,
//                 valueColor: const AlwaysStoppedAnimation(Colors.purple),
//               ),
//             ),
//             const SizedBox(height: 16),
//             SizedBox(
//               width: double.infinity,
//               child: OutlinedButton.icon(
//                 onPressed: () {
//                   Navigator.push(context, MaterialPageRoute(builder: (_) => CampaignDetailScreen(campaign: campaign)));
//                 },
//                 icon: const Icon(Icons.visibility, size: 16),
//                 label: const Text('Xem chi tiết'),
//                 style: OutlinedButton.styleFrom(
//                   foregroundColor: Colors.purple,
//                   side: const BorderSide(color: Colors.purple),
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                 ),
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildInfoRow(IconData icon, String text) => Row(
//     children: [
//       Icon(icon, size: 16, color: Colors.grey),
//       const SizedBox(width: 8),
//       Expanded(child: Text(text, style: const TextStyle(color: Colors.grey, fontSize: 13))),
//     ],
//   );
//
//   Widget _buildStatusChip(String status) {
//     Color color;
//     String text;
//     switch (status) {
//       case 'ongoing': color = Colors.green; text = 'Đang diễn ra'; break;
//       case 'upcoming': color = Colors.blue; text = 'Sắp tới'; break;
//       default: color = Colors.grey; text = 'Đã kết thúc';
//     }
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//       decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
//       child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// Import các file database và models
import '../../../../database/db_helper.dart';
import '../../../../models/campaign.dart';
import '../../../../models/health_record.dart';
import '../../../../models/student.dart';

// Import các widget con
import '../../../widgets/logout_helper.dart';
import '../general/delete_confirm_dialog.dart';
import 'widgets/create_campaign_dialog.dart';
import 'widgets/campaign_detail_screen.dart';

class CampaignsTab extends StatefulWidget {
  const CampaignsTab({super.key});

  @override
  State<CampaignsTab> createState() => _CampaignsTabState();
}

class _CampaignsTabState extends State<CampaignsTab> {
  List<Campaign> _campaigns = [];
  List<HealthRecord> _healthRecords = [];
  List<Student> _students = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final db = DatabaseHelper.instance;

    final campaigns = await db.getAllCampaigns();
    final records = await db.getAllHealthRecords();
    final students = await db.getAllStudents();

    if (campaigns.isNotEmpty) {
      campaigns.sort((a, b) => b.id.compareTo(a.id));
    }

    if (mounted) {
      setState(() {
        _campaigns = campaigns;
        _healthRecords = records;
        _students = students;
        _isLoading = false;
      });
    }
  }

  String _formatDate(String dateString) {
    try {
      if (dateString.isEmpty) return 'N/A';
      DateTime parsedDate = DateTime.parse(dateString);
      return DateFormat('dd/MM/yyyy').format(parsedDate);
    } catch (e) {
      return dateString;
    }
  }

  Map<String, int> _getCampaignStats(int campaignId) {
    final campaignStudents = _students.where((s) => s.campaignId == campaignId).toList();
    final total = campaignStudents.length;
    int completed = 0;
    int inProgress = 0;

    for (var student in campaignStudents) {
      try {
        final record = _healthRecords.firstWhere(
              (r) => r.studentId == student.id,
          orElse: () => HealthRecord(id: -1, studentId: -1, completedStations: [], campaignId: 0),
        );

        if (record.id != -1) {
          if (record.completedStations.length >= 4) {
            completed++;
          } else if (record.completedStations.isNotEmpty) {
            inProgress++;
          }
        }
      } catch (_) {}
    }

    return {'total': total, 'completed': completed, 'inProgress': inProgress};
  }

  String _getCampaignStatus(Campaign c) {
    try {
      final start = DateTime.parse(c.startDate);
      final end = DateTime.parse(c.endDate);
      final now = DateTime.now();

      if (now.isBefore(start.subtract(const Duration(days: 1)))) {
        return 'upcoming';
      } else if (now.isAfter(end.add(const Duration(days: 1)))) {
        return 'completed';
      } else {
        return 'ongoing';
      }
    } catch (_) {
      return 'upcoming';
    }
  }

  void _openCreateDialog() {
    showDialog(
      context: context,
      builder: (_) => CreateCampaignDialog(
        onSuccess: () {
          _loadData();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tạo chiến dịch thành công!'), backgroundColor: Colors.green),
          );
        },
      ),
    );
  }

  void _openEditDialog(Campaign campaign) {
    showDialog(
      context: context,
      builder: (_) => CreateCampaignDialog(
        campaign: campaign,
        onSuccess: () {
          _loadData();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cập nhật thành công!'), backgroundColor: Colors.blue),
          );
        },
      ),
    );
  }

  void _deleteCampaign(Campaign campaign) {
    showDialog(
      context: context,
      builder: (_) => DeleteConfirmDialog(
        title: 'Xóa chiến dịch',
        content: 'Bạn có chắc chắn muốn xóa chiến dịch "${campaign.name}" không? \nLưu ý: Hành động này không thể hoàn tác.',
        onConfirm: () async {
          await DatabaseHelper.instance.deleteCampaign(campaign.id);
          if (mounted) {
            _loadData();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Đã xóa chiến dịch'), backgroundColor: Colors.red),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int ongoingCount = 0;
    int upcomingCount = 0;

    for (var c in _campaigns) {
      String status = _getCampaignStatus(c);
      if (status == 'ongoing') ongoingCount++;
      if (status == 'upcoming') upcomingCount++;
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- HEADER VÀ NÚT LOGOUT ---
            Row(
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.purple,
                  child: Icon(Icons.calendar_today, color: Colors.white),
                ),
                const SizedBox(width: 12),
                const Expanded( // Dùng Expanded để đẩy nút Logout về cuối hàng
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Quản lý', style: TextStyle(color: Colors.grey)),
                      Text('Chiến dịch', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                // 2. THÊM NÚT LOGOUT TẠI ĐÂY
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.grey),
                  tooltip: 'Đăng xuất',
                  onPressed: () {
                    LogoutHelper.logout(context);
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Overview Cards
            Row(
              children: [
                _buildOverviewCard('Tổng số', _campaigns.length, Colors.purple, Icons.calendar_today),
                const SizedBox(width: 12),
                _buildOverviewCard('Đang diễn ra', ongoingCount, Colors.green, Icons.check_circle),
                const SizedBox(width: 12),
                _buildOverviewCard('Sắp tới', upcomingCount, Colors.grey, Icons.schedule),
              ],
            ),
            const SizedBox(height: 24),

            // Button Tạo mới
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _openCreateDialog,
                icon: const Icon(Icons.add),
                label: const Text('Tạo chiến dịch mới', style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Danh sách
            const Text('Danh sách chiến dịch', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_campaigns.isEmpty)
              const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('Chưa có chiến dịch nào')))
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _campaigns.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final campaign = _campaigns[index];
                  final stats = _getCampaignStats(campaign.id);
                  return _buildCampaignItem(campaign, stats);
                },
              ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  // --- UI COMPONENTS GIỮ NGUYÊN ---
  Widget _buildOverviewCard(String label, int count, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withOpacity(0.2), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 8),
            Text('$count', style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
            Text(label, style: TextStyle(color: color, fontSize: 12), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildCampaignItem(Campaign campaign, Map<String, int> stats) {
    final completionRate = stats['total']! > 0 ? (stats['completed']! / stats['total']!) : 0.0;
    String status = _getCampaignStatus(campaign);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Colors.purple, Colors.blue]),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.event_note, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(campaign.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      _buildStatusChip(status),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') _openEditDialog(campaign);
                    if (value == 'delete') _deleteCampaign(campaign);
                  },
                  itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                    const PopupMenuItem<String>(
                      value: 'edit',
                      child: Row(children: [Icon(Icons.edit, size: 20, color: Colors.blue), SizedBox(width: 8), Text('Chỉnh sửa')]),
                    ),
                    const PopupMenuItem<String>(
                      value: 'delete',
                      child: Row(children: [Icon(Icons.delete, size: 20, color: Colors.red), SizedBox(width: 8), Text('Xóa')]),
                    ),
                  ],
                  child: const Icon(Icons.more_vert, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
                Icons.calendar_today,
                '${_formatDate(campaign.startDate)} - ${_formatDate(campaign.endDate)}'
            ),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.location_on, campaign.location),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Tiến độ hoàn thành', style: TextStyle(fontSize: 12, color: Colors.grey)),
                Text('${stats['completed']}/${stats['total']}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.purple)),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: completionRate,
                minHeight: 8,
                backgroundColor: Colors.grey.shade100,
                valueColor: const AlwaysStoppedAnimation(Colors.purple),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => CampaignDetailScreen(campaign: campaign)));
                },
                icon: const Icon(Icons.visibility, size: 16),
                label: const Text('Xem chi tiết'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.purple,
                  side: const BorderSide(color: Colors.purple),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) => Row(
    children: [
      Icon(icon, size: 16, color: Colors.grey),
      const SizedBox(width: 8),
      Expanded(child: Text(text, style: const TextStyle(color: Colors.grey, fontSize: 13))),
    ],
  );

  Widget _buildStatusChip(String status) {
    Color color;
    String text;
    switch (status) {
      case 'ongoing': color = Colors.green; text = 'Đang diễn ra'; break;
      case 'upcoming': color = Colors.blue; text = 'Sắp tới'; break;
      default: color = Colors.grey; text = 'Đã kết thúc';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
      child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}