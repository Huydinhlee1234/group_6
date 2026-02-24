import 'package:flutter/material.dart';
import 'package:group_6/ui/pages/admin/students/widgets/student_detail_dialog.dart';
import 'package:group_6/ui/pages/admin/students/widgets/student_form_dialog.dart';
import '../../../../data/app_constants.dart';
import '../../../../database/db_helper.dart';
import '../../../../models/health_record.dart';
import '../../../../models/student.dart';
import '../general/delete_confirm_dialog.dart';
import 'widgets/qr_code_dialog.dart';
import 'widgets/import_excel_dialog.dart';

class StudentsTab extends StatefulWidget {
  const StudentsTab({super.key});

  @override
  State<StudentsTab> createState() => _StudentsTabState();
}

class _StudentsTabState extends State<StudentsTab> {
  List<Student> _allStudents = [];
  List<Student> _filteredStudents = [];
  List<HealthRecord> _healthRecords = [];
  String _searchTerm = '';
  String _classFilter = 'all';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final db = DatabaseHelper.instance;
    final students = await db.getAllStudents();
    final records = await db.getAllHealthRecords();

    if (mounted) {
      setState(() {
        _allStudents = students;
        _healthRecords = records;
        _filterStudents();
        _isLoading = false;
      });
    }
  }

  void _filterStudents() {
    setState(() {
      _filteredStudents = _allStudents.where((s) {
        final matchesSearch = s.name.toLowerCase().contains(_searchTerm.toLowerCase()) ||
            s.mssv.toLowerCase().contains(_searchTerm.toLowerCase());
        final matchesClass = _classFilter == 'all' || s.className == _classFilter;
        return matchesSearch && matchesClass;
      }).toList();
    });
  }

  String _getStudentStatus(Student student) {
    try {
      final record = _healthRecords.firstWhere((r) => r.studentId == student.id);
      if (record.completedStations.length == STATIONS.length) return 'completed';
      if (record.completedStations.isNotEmpty) return 'in_progress';
      return 'not_started';
    } catch (e) {
      return 'not_started';
    }
  }

  void _openAddEditForm([Student? student]) {
    showDialog(
      context: context,
      builder: (_) => StudentFormDialog(
        student: student,
        onSave: (newStudentData) async {
          if (student == null) {
            await DatabaseHelper.instance.insertBulkStudents([newStudentData]);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Thêm mới thành công!'), backgroundColor: Colors.green));
            }
          } else {
            await DatabaseHelper.instance.updateStudent(newStudentData);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cập nhật thành công!'), backgroundColor: Colors.blue));
            }
          }
          _loadData();
        },
      ),
    );
  }

  void _deleteStudent(Student student) {
    showDialog(
      context: context,
      builder: (_) => DeleteConfirmDialog(
        title: 'Xóa sinh viên',
        content: 'Bạn có chắc chắn muốn xóa sinh viên "${student.name}" không?',
        onConfirm: () async {
          await DatabaseHelper.instance.deleteStudent(student.id);
          if (mounted) {
            _loadData();
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xóa sinh viên'), backgroundColor: Colors.red));
          }
        },
      ),
    );
  }

  void _openImportDialog() {
    showDialog(
      context: context,
      builder: (_) => ImportExcelDialog(
        onImport: (students) async {
          await DatabaseHelper.instance.insertBulkStudents(students);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Đã import thành công ${students.length} sinh viên!'), backgroundColor: Colors.green));
          }
          _loadData();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _allStudents.length;
    final completed = _allStudents.where((s) => _getStudentStatus(s) == 'completed').length;
    final inProgress = _allStudents.where((s) => _getStudentStatus(s) == 'in_progress').length;
    final notStarted = total - completed - inProgress;
    final rate = total > 0 ? (completed / total * 100).toInt() : 0;
    final classes = _allStudents.map((s) => s.className).toSet().toList()..sort();

    String dropdownValue = _classFilter;
    if (dropdownValue != 'all' && !classes.contains(dropdownValue)) {
      dropdownValue = 'all';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _classFilter = 'all';
            _filterStudents();
          });
        }
      });
    }

    // --- THÊM SafeArea TẠI ĐÂY ---
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                CircleAvatar(radius: 24, backgroundColor: Colors.blue, child: Icon(Icons.people, color: Colors.white)),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Quản lý', style: TextStyle(color: Colors.grey)),
                    Text('Sinh viên', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                )
              ],
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [Colors.teal, Colors.blue]), borderRadius: BorderRadius.circular(20)),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Tổng số sinh viên', style: TextStyle(color: Colors.white70)),
                        Text('$total', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => _openImportDialog(),
                              icon: const Icon(Icons.upload_file, size: 16),
                              label: const Text('Import'),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.white.withOpacity(0.2), foregroundColor: Colors.white, elevation: 0),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: () => _openAddEditForm(),
                              icon: const Icon(Icons.add, size: 16),
                              label: const Text('Thêm'),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.teal),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                  SizedBox(width: 80, height: 80, child: Stack(fit: StackFit.expand, children: [CircularProgressIndicator(value: 1, color: Colors.white24, strokeWidth: 8), CircularProgressIndicator(value: rate / 100, color: Colors.white, strokeWidth: 8), Center(child: Text('$rate%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))])),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      decoration: InputDecoration(hintText: 'Tìm theo tên hoặc MSSV...', prefixIcon: const Icon(Icons.search), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none), filled: true, fillColor: Colors.grey.shade100),
                      onChanged: (val) {
                        _searchTerm = val;
                        _filterStudents();
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: dropdownValue,
                      decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none), filled: true, fillColor: Colors.grey.shade100, contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0)),
                      items: [const DropdownMenuItem(value: 'all', child: Text('Tất cả lớp')), ...classes.map((c) => DropdownMenuItem(value: c, child: Text(c)))],
                      onChanged: (val) {
                        setState(() {
                          _classFilter = val!;
                          _filterStudents();
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(children: [_buildStatCard('Hoàn thành', completed, Colors.green, Icons.check_circle), const SizedBox(width: 8), _buildStatCard('Đang khám', inProgress, Colors.orange, Icons.timelapse), const SizedBox(width: 8), _buildStatCard('Chưa khám', notStarted, Colors.grey, Icons.schedule)]),
            const SizedBox(height: 24),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Danh sách (${_filteredStudents.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))]),
            const SizedBox(height: 12),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_filteredStudents.isEmpty)
              const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('Không tìm thấy sinh viên')))
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _filteredStudents.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final student = _filteredStudents[index];
                  final status = _getStudentStatus(student);
                  return _buildStudentItem(student, status);
                },
              ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, int count, Color color, IconData icon) {
    return Expanded(child: Container(padding: const EdgeInsets.symmetric(vertical: 16), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16)), child: Column(children: [Icon(icon, color: color, size: 20), const SizedBox(height: 4), Text('$count', style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)), Text(label, style: TextStyle(color: color, fontSize: 10))])));
  }

  Widget _buildStudentItem(Student student, String status) {
    HealthRecord? record;
    try { record = _healthRecords.firstWhere((r) => r.studentId == student.id); } catch (_) {}
    final completedCount = record?.completedStations.length ?? 0;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(children: [CircleAvatar(backgroundColor: Colors.purple.shade50, child: Text(student.name.isNotEmpty ? student.name[0] : '?', style: TextStyle(color: Colors.purple.shade700))), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), Text('${student.mssv} • ${student.className}', style: const TextStyle(color: Colors.grey, fontSize: 12))])), _buildStatusBadge(status)]),
            const SizedBox(height: 12),
            Row(children: [const Text('Tiến độ', style: TextStyle(fontSize: 10, color: Colors.grey)), const Spacer(), Text('$completedCount/4', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.purple))]),
            const SizedBox(height: 4),
            LinearProgressIndicator(value: completedCount / 4, backgroundColor: Colors.grey.shade100, color: Colors.purple, borderRadius: BorderRadius.circular(4), minHeight: 6),
            const SizedBox(height: 12),
            Row(children: [Expanded(child: OutlinedButton.icon(onPressed: () { showDialog(context: context, builder: (_) => StudentDetailDialog(student: student, record: record)); }, icon: const Icon(Icons.visibility, size: 14), label: const Text('Chi tiết', style: TextStyle(fontSize: 12)))), const SizedBox(width: 8), IconButton(onPressed: () { showDialog(context: context, builder: (_) => QrCodeDialog(student: student)); }, icon: const Icon(Icons.qr_code, size: 20, color: Colors.purple), style: IconButton.styleFrom(backgroundColor: Colors.purple.shade50)), const SizedBox(width: 8), IconButton(onPressed: () => _openAddEditForm(student), icon: const Icon(Icons.edit, size: 20, color: Colors.grey), style: IconButton.styleFrom(backgroundColor: Colors.grey.shade100)), const SizedBox(width: 8), IconButton(onPressed: () => _deleteStudent(student), icon: const Icon(Icons.delete, size: 20, color: Colors.red), style: IconButton.styleFrom(backgroundColor: Colors.red.shade50))]),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color; String text;
    switch (status) { case 'completed': color = Colors.green; text = 'Hoàn thành'; break; case 'in_progress': color = Colors.orange; text = 'Đang khám'; break; default: color = Colors.grey; text = 'Chưa khám'; }
    return Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)), child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)));
  }
}


// import 'package:flutter/material.dart';
//
// // --- IMPORT CÁC FILE CẦN THIẾT ---
// import '../../../../data/app_constants.dart';
// import '../../../../database/db_helper.dart';
// import '../../../../models/health_record.dart';
// import '../../../../models/student.dart';
//
// // Import widgets con
// import '../../../widgets/logout_helper.dart';
// import '../../../widgets/student_qr_card.dart';
// import '../general/delete_confirm_dialog.dart';
// import 'widgets/student_detail_dialog.dart';
// import 'widgets/student_form_dialog.dart';
// //import 'widgets/qr_code_dialog.dart';
// import 'widgets/import_excel_dialog.dart';
//
// class StudentsTab extends StatefulWidget {
//   const StudentsTab({super.key});
//
//   @override
//   State<StudentsTab> createState() => _StudentsTabState();
// }
//
// class _StudentsTabState extends State<StudentsTab> {
//   List<Student> _allStudents = [];
//   List<Student> _filteredStudents = [];
//   List<HealthRecord> _healthRecords = [];
//
//   String _searchTerm = '';
//   String _classFilter = 'all';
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
//     final students = await db.getAllStudents();
//     final records = await db.getAllHealthRecords();
//
//     if (mounted) {
//       setState(() {
//         _allStudents = students;
//         _healthRecords = records;
//         _filterStudents();
//         _isLoading = false;
//       });
//     }
//   }
//
//   void _filterStudents() {
//     setState(() {
//       _filteredStudents = _allStudents.where((s) {
//         final matchesSearch = s.name.toLowerCase().contains(_searchTerm.toLowerCase()) ||
//             s.mssv.toLowerCase().contains(_searchTerm.toLowerCase());
//         final matchesClass = _classFilter == 'all' || s.className == _classFilter;
//         return matchesSearch && matchesClass;
//       }).toList();
//     });
//   }
//
//   String _getStudentStatus(Student student) {
//     try {
//       final record = _healthRecords.firstWhere(
//               (r) => r.studentId == student.id,
//           orElse: () => HealthRecord(id: -1, studentId: -1, completedStations: [], campaignId: 0)
//       );
//
//       if (record.id == -1) return 'not_started';
//
//       if (record.completedStations.length >= 4) return 'completed'; // Giả sử 4 trạm là xong
//       if (record.completedStations.isNotEmpty) return 'in_progress';
//       return 'not_started';
//     } catch (e) {
//       return 'not_started';
//     }
//   }
//
//   // --- CÁC HÀM XỬ LÝ SỰ KIỆN ---
//   void _openAddEditForm([Student? student]) {
//     showDialog(
//       context: context,
//       builder: (_) => StudentFormDialog(
//         student: student,
//         onSave: (newStudentData) async {
//           if (student == null) {
//             await DatabaseHelper.instance.insertBulkStudents([newStudentData]);
//             if (mounted) {
//               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Thêm mới thành công!'), backgroundColor: Colors.green));
//             }
//           } else {
//             await DatabaseHelper.instance.updateStudent(newStudentData);
//             if (mounted) {
//               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cập nhật thành công!'), backgroundColor: Colors.blue));
//             }
//           }
//           _loadData();
//         },
//       ),
//     );
//   }
//
//   void _deleteStudent(Student student) {
//     showDialog(
//       context: context,
//       builder: (_) => DeleteConfirmDialog(
//         title: 'Xóa sinh viên',
//         content: 'Bạn có chắc chắn muốn xóa sinh viên "${student.name}" không?',
//         onConfirm: () async {
//           await DatabaseHelper.instance.deleteStudent(student.id);
//           if (mounted) {
//             _loadData();
//             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xóa sinh viên'), backgroundColor: Colors.red));
//           }
//         },
//       ),
//     );
//   }
//
//   void _openImportDialog() {
//     showDialog(
//       context: context,
//       builder: (_) => ImportExcelDialog(
//         onImport: (students) async {
//           await DatabaseHelper.instance.insertBulkStudents(students);
//           if (mounted) {
//             ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Đã import thành công ${students.length} sinh viên!'), backgroundColor: Colors.green));
//           }
//           _loadData();
//         },
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     // Tính toán thống kê
//     final total = _allStudents.length;
//     final completed = _allStudents.where((s) => _getStudentStatus(s) == 'completed').length;
//     final inProgress = _allStudents.where((s) => _getStudentStatus(s) == 'in_progress').length;
//     final notStarted = total - completed - inProgress;
//     final rate = total > 0 ? (completed / total * 100).toInt() : 0;
//
//     // Lấy danh sách lớp unique
//     final classes = _allStudents.map((s) => s.className).toSet().toList()..sort();
//
//     // Xử lý dropdown value an toàn
//     String dropdownValue = _classFilter;
//     if (dropdownValue != 'all' && !classes.contains(dropdownValue)) {
//       dropdownValue = 'all';
//       // Dùng postFrameCallback để tránh lỗi setState khi đang build
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (mounted) {
//           setState(() {
//             _classFilter = 'all';
//             _filterStudents();
//           });
//         }
//       });
//     }
//
//     return SafeArea(
//       child: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // --- HEADER VÀ LOGOUT BUTTON ---
//             Row(
//               children: [
//                 const CircleAvatar(
//                     radius: 24,
//                     backgroundColor: Colors.blue,
//                     child: Icon(Icons.people, color: Colors.white)
//                 ),
//                 const SizedBox(width: 12),
//                 const Expanded( // Dùng Expanded để đẩy nút Logout sang phải
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text('Quản lý', style: TextStyle(color: Colors.grey)),
//                       Text('Sinh viên', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//                     ],
//                   ),
//                 ),
//                 // 2. NÚT LOGOUT ĐƯỢC THÊM TẠI ĐÂY
//                 IconButton(
//                   icon: const Icon(Icons.logout, color: Colors.grey),
//                   tooltip: 'Đăng xuất',
//                   onPressed: () {
//                     LogoutHelper.logout(context);
//                   },
//                 ),
//               ],
//             ),
//             const SizedBox(height: 24),
//
//             // --- THẺ THỐNG KÊ (Gradient Card) ---
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                   gradient: const LinearGradient(colors: [Colors.teal, Colors.blue]),
//                   borderRadius: BorderRadius.circular(20)
//               ),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const Text('Tổng số sinh viên', style: TextStyle(color: Colors.white70)),
//                         Text('$total', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
//                         const SizedBox(height: 12),
//                         Row(
//                           children: [
//                             ElevatedButton.icon(
//                               onPressed: _openImportDialog,
//                               icon: const Icon(Icons.upload_file, size: 16),
//                               label: const Text('Import'),
//                               style: ElevatedButton.styleFrom(
//                                   backgroundColor: Colors.white.withOpacity(0.2),
//                                   foregroundColor: Colors.white,
//                                   elevation: 0
//                               ),
//                             ),
//                             const SizedBox(width: 8),
//                             ElevatedButton.icon(
//                               onPressed: () => _openAddEditForm(),
//                               icon: const Icon(Icons.add, size: 16),
//                               label: const Text('Thêm'),
//                               style: ElevatedButton.styleFrom(
//                                   backgroundColor: Colors.white,
//                                   foregroundColor: Colors.teal
//                               ),
//                             ),
//                           ],
//                         )
//                       ],
//                     ),
//                   ),
//                   SizedBox(
//                       width: 80, height: 80,
//                       child: Stack(
//                           fit: StackFit.expand,
//                           children: [
//                             const CircularProgressIndicator(value: 1, color: Colors.white24, strokeWidth: 8),
//                             CircularProgressIndicator(value: rate / 100, color: Colors.white, strokeWidth: 8),
//                             Center(child: Text('$rate%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))
//                           ]
//                       )
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 24),
//
//             // --- THANH TÌM KIẾM VÀ LỌC ---
//             Card(
//               elevation: 2,
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   children: [
//                     TextField(
//                       decoration: InputDecoration(
//                           hintText: 'Tìm theo tên hoặc MSSV...',
//                           prefixIcon: const Icon(Icons.search),
//                           border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
//                           filled: true,
//                           fillColor: Colors.grey.shade100
//                       ),
//                       onChanged: (val) {
//                         _searchTerm = val;
//                         _filterStudents();
//                       },
//                     ),
//                     const SizedBox(height: 12),
//                     DropdownButtonFormField<String>(
//                       value: dropdownValue,
//                       decoration: InputDecoration(
//                           border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
//                           filled: true,
//                           fillColor: Colors.grey.shade100,
//                           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0)
//                       ),
//                       items: [
//                         const DropdownMenuItem(value: 'all', child: Text('Tất cả lớp')),
//                         ...classes.map((c) => DropdownMenuItem(value: c, child: Text(c)))
//                       ],
//                       onChanged: (val) {
//                         setState(() {
//                           _classFilter = val!;
//                           _filterStudents();
//                         });
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 24),
//
//             // --- CÁC THẺ THỐNG KÊ NHỎ ---
//             Row(
//                 children: [
//                   _buildStatCard('Hoàn thành', completed, Colors.green, Icons.check_circle),
//                   const SizedBox(width: 8),
//                   _buildStatCard('Đang khám', inProgress, Colors.orange, Icons.timelapse),
//                   const SizedBox(width: 8),
//                   _buildStatCard('Chưa khám', notStarted, Colors.grey, Icons.schedule)
//                 ]
//             ),
//             const SizedBox(height: 24),
//
//             // --- DANH SÁCH SINH VIÊN ---
//             Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [Text('Danh sách (${_filteredStudents.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))]
//             ),
//             const SizedBox(height: 12),
//
//             if (_isLoading)
//               const Center(child: CircularProgressIndicator())
//             else if (_filteredStudents.isEmpty)
//               const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('Không tìm thấy sinh viên')))
//             else
//               ListView.separated(
//                 shrinkWrap: true,
//                 physics: const NeverScrollableScrollPhysics(),
//                 itemCount: _filteredStudents.length,
//                 separatorBuilder: (_, __) => const SizedBox(height: 12),
//                 itemBuilder: (context, index) {
//                   final student = _filteredStudents[index];
//                   final status = _getStudentStatus(student);
//                   return _buildStudentItem(student, status);
//                 },
//               ),
//             const SizedBox(height: 80),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildStatCard(String label, int count, Color color, IconData icon) {
//     return Expanded(
//         child: Container(
//             padding: const EdgeInsets.symmetric(vertical: 16),
//             decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
//             child: Column(
//                 children: [
//                   Icon(icon, color: color, size: 20),
//                   const SizedBox(height: 4),
//                   Text('$count', style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
//                   Text(label, style: TextStyle(color: color, fontSize: 10))
//                 ]
//             )
//         )
//     );
//   }
//
//   Widget _buildStudentItem(Student student, String status) {
//     HealthRecord? record;
//     try { record = _healthRecords.firstWhere((r) => r.studentId == student.id); } catch (_) {}
//     final completedCount = record?.completedStations.length ?? 0;
//
//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             Row(
//                 children: [
//                   CircleAvatar(
//                       backgroundColor: Colors.purple.shade50,
//                       child: Text(student.name.isNotEmpty ? student.name[0] : '?', style: TextStyle(color: Colors.purple.shade700))
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                       child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//                             Text('${student.mssv} • ${student.className}', style: const TextStyle(color: Colors.grey, fontSize: 12))
//                           ]
//                       )
//                   ),
//                   _buildStatusBadge(status)
//                 ]
//             ),
//             const SizedBox(height: 12),
//             Row(
//                 children: [
//                   const Text('Tiến độ', style: TextStyle(fontSize: 10, color: Colors.grey)),
//                   const Spacer(),
//                   Text('$completedCount/4', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.purple))
//                 ]
//             ),
//             const SizedBox(height: 4),
//             LinearProgressIndicator(value: completedCount / 4, backgroundColor: Colors.grey.shade100, color: Colors.purple, borderRadius: BorderRadius.circular(4), minHeight: 6),
//             const SizedBox(height: 12),
//             Row(
//                 children: [
//                   Expanded(
//                       child: OutlinedButton.icon(
//                           onPressed: () { showDialog(context: context, builder: (_) => StudentDetailDialog(student: student, record: record)); },
//                           icon: const Icon(Icons.visibility, size: 14),
//                           label: const Text('Chi tiết', style: TextStyle(fontSize: 12))
//                       )
//                   ),
//                   // const SizedBox(width: 8),
//                   // IconButton(
//                   //     onPressed: () { showDialog(context: context, builder: (_) => QrCodeDialog(student: student)); },
//                   //     icon: const Icon(Icons.qr_code, size: 20, color: Colors.purple),
//                   //     style: IconButton.styleFrom(backgroundColor: Colors.purple.shade50)
//                   // ),
//                   const SizedBox(width: 8),
//                   IconButton(
//                     onPressed: () {
//                       showDialog(
//                         context: context,
//                         builder: (_) => AlertDialog(
//                           contentPadding: const EdgeInsets.all(24), // Tạo khoảng cách đẹp
//                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//                           content: Column(
//                             mainAxisSize: MainAxisSize.min, // Dialog co giãn theo nội dung
//                             children: [
//                               // Tiêu đề nhỏ (Tùy chọn)
//                               Row(
//                                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   const Text('Mã QR Cá Nhân', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//                                   IconButton(
//                                     icon: const Icon(Icons.close, color: Colors.grey, size: 20),
//                                     padding: EdgeInsets.zero,
//                                     constraints: const BoxConstraints(),
//                                     onPressed: () => Navigator.of(context).pop(),
//                                   ),
//                                 ],
//                               ),
//                               const SizedBox(height: 16),
//
//                               // --- SỬ DỤNG WIDGET MỚI TẠI ĐÂY ---
//                               StudentQrCard(
//                                 student: student,
//                                 size: 220, // Kích thước QR code
//                                 showDownloadButton: true, // Hiển thị nút tải về
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     },
//                     icon: const Icon(Icons.qr_code, size: 20, color: Colors.purple),
//                     style: IconButton.styleFrom(backgroundColor: Colors.purple.shade50),
//                   ),
//                   const SizedBox(width: 8),
//                   IconButton(
//                       onPressed: () => _openAddEditForm(student),
//                       icon: const Icon(Icons.edit, size: 20, color: Colors.grey),
//                       style: IconButton.styleFrom(backgroundColor: Colors.grey.shade100)
//                   ),
//                   const SizedBox(width: 8),
//                   IconButton(
//                       onPressed: () => _deleteStudent(student),
//                       icon: const Icon(Icons.delete, size: 20, color: Colors.red),
//                       style: IconButton.styleFrom(backgroundColor: Colors.red.shade50)
//                   )
//                 ]
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildStatusBadge(String status) {
//     Color color; String text;
//     switch (status) { case 'completed': color = Colors.green; text = 'Hoàn thành'; break; case 'in_progress': color = Colors.orange; text = 'Đang khám'; break; default: color = Colors.grey; text = 'Chưa khám'; }
//     return Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)), child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)));
//   }
//}


// import 'package:flutter/material.dart';
//
// // --- IMPORT CÁC FILE CẦN THIẾT ---
// import '../../../../data/app_constants.dart';
// import '../../../../database/db_helper.dart';
// import '../../../../models/health_record.dart';
// import '../../../../models/student.dart';
//
// // Import widgets con
// import '../../../widgets/logout_helper.dart';
// import '../../../widgets/student_qr_card.dart';
// import '../general/delete_confirm_dialog.dart';
// import 'widgets/student_detail_dialog.dart';
// import 'widgets/student_form_dialog.dart';
// import 'widgets/import_excel_dialog.dart';
//
//
// class StudentsTab extends StatefulWidget {
//   const StudentsTab({super.key});
//
//   @override
//   State<StudentsTab> createState() => _StudentsTabState();
// }
//
// class _StudentsTabState extends State<StudentsTab> {
//   List<Student> _allStudents = [];
//   List<Student> _filteredStudents = [];
//   List<HealthRecord> _healthRecords = [];
//
//   String _searchTerm = '';
//   String _classFilter = 'all';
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
//     final students = await db.getAllStudents();
//     final records = await db.getAllHealthRecords();
//
//     if (mounted) {
//       setState(() {
//         _allStudents = students;
//         _healthRecords = records;
//         _filterStudents();
//         _isLoading = false;
//       });
//     }
//   }
//
//   void _filterStudents() {
//     setState(() {
//       _filteredStudents = _allStudents.where((s) {
//         final matchesSearch = s.name.toLowerCase().contains(_searchTerm.toLowerCase()) ||
//             s.mssv.toLowerCase().contains(_searchTerm.toLowerCase());
//         final matchesClass = _classFilter == 'all' || s.className == _classFilter;
//         return matchesSearch && matchesClass;
//       }).toList();
//     });
//   }
//
//   String _getStudentStatus(Student student) {
//     try {
//       final record = _healthRecords.firstWhere(
//               (r) => r.studentId == student.id,
//           orElse: () => HealthRecord(id: -1, studentId: -1, completedStations: [], campaignId: 0)
//       );
//
//       if (record.id == -1) return 'not_started';
//
//       if (record.completedStations.length >= 4) return 'completed';
//       if (record.completedStations.isNotEmpty) return 'in_progress';
//       return 'not_started';
//     } catch (e) {
//       return 'not_started';
//     }
//   }
//
//
//
//   // --- CÁC HÀM XỬ LÝ SỰ KIỆN ---
//   void _openAddEditForm([Student? student]) {
//     showDialog(
//       context: context,
//       builder: (_) => StudentFormDialog(
//         student: student,
//         onSave: (newStudentData) async {
//           if (student == null) {
//             await DatabaseHelper.instance.insertBulkStudents([newStudentData]);
//             if (mounted) {
//               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Thêm mới thành công!'), backgroundColor: Colors.green));
//             }
//           } else {
//             await DatabaseHelper.instance.updateStudent(newStudentData);
//             if (mounted) {
//               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cập nhật thành công!'), backgroundColor: Colors.blue));
//             }
//           }
//           _loadData();
//         },
//       ),
//     );
//   }
//
//   void _deleteStudent(Student student) {
//     showDialog(
//       context: context,
//       builder: (_) => DeleteConfirmDialog(
//         title: 'Xóa sinh viên',
//         content: 'Bạn có chắc chắn muốn xóa sinh viên "${student.name}" không?',
//         onConfirm: () async {
//           await DatabaseHelper.instance.deleteStudent(student.id);
//           if (mounted) {
//             _loadData();
//             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xóa sinh viên'), backgroundColor: Colors.red));
//           }
//         },
//       ),
//     );
//   }
//
//   void _openImportDialog() {
//     showDialog(
//       context: context,
//       builder: (_) => ImportExcelDialog(
//         onImport: (students) async {
//           await DatabaseHelper.instance.insertBulkStudents(students);
//           if (mounted) {
//             ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Đã import thành công ${students.length} sinh viên!'), backgroundColor: Colors.green));
//           }
//           _loadData();
//         },
//       ),
//     );
//   }
//
//   // --- HÀM MỞ DIALOG QR CODE ---
//   void _showQrDialog(Student student) {
//     showDialog(
//       context: context,
//       builder: (context) { // Đổi '_' thành 'context' để an toàn hơn
//         return AlertDialog(
//           backgroundColor: Colors.white,
//           surfaceTintColor: Colors.white,
//           contentPadding: const EdgeInsets.all(24),
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               // Header
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   const Text('Mã QR Cá Nhân', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
//                   IconButton(
//                     icon: const Icon(Icons.close, color: Colors.grey),
//                     padding: EdgeInsets.zero,
//                     constraints: const BoxConstraints(),
//                     onPressed: () => Navigator.of(context).pop(),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 20),
//
//               // Widget QR
//               StudentQrCard(
//                 student: student,
//                 size: 200,
//                 showDownloadButton: true,
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final total = _allStudents.length;
//     final completed = _allStudents.where((s) => _getStudentStatus(s) == 'completed').length;
//     final inProgress = _allStudents.where((s) => _getStudentStatus(s) == 'in_progress').length;
//     final notStarted = total - completed - inProgress;
//     final rate = total > 0 ? (completed / total * 100).toInt() : 0;
//
//     final classes = _allStudents.map((s) => s.className).toSet().toList()..sort();
//
//     String dropdownValue = _classFilter;
//     if (dropdownValue != 'all' && !classes.contains(dropdownValue)) {
//       dropdownValue = 'all';
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (mounted) {
//           setState(() {
//             _classFilter = 'all';
//             _filterStudents();
//           });
//         }
//       });
//     }
//
//     return SafeArea(
//       child: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Header
//             Row(
//               children: [
//                 const CircleAvatar(
//                     radius: 24,
//                     backgroundColor: Colors.blue,
//                     child: Icon(Icons.people, color: Colors.white)
//                 ),
//                 const SizedBox(width: 12),
//                 const Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text('Quản lý', style: TextStyle(color: Colors.grey)),
//                       Text('Sinh viên', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//                     ],
//                   ),
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.logout, color: Colors.grey),
//                   tooltip: 'Đăng xuất',
//                   onPressed: () {
//                     LogoutHelper.logout(context);
//                   },
//                 ),
//               ],
//             ),
//             const SizedBox(height: 24),
//
//             // Stats Card
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                   gradient: const LinearGradient(colors: [Colors.teal, Colors.blue]),
//                   borderRadius: BorderRadius.circular(20)
//               ),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const Text('Tổng số sinh viên', style: TextStyle(color: Colors.white70)),
//                         Text('$total', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
//                         const SizedBox(height: 12),
//                         Row(
//                           children: [
//                             ElevatedButton.icon(
//                               onPressed: _openImportDialog,
//                               icon: const Icon(Icons.upload_file, size: 16),
//                               label: const Text('Import'),
//                               style: ElevatedButton.styleFrom(
//                                   backgroundColor: Colors.white.withOpacity(0.2),
//                                   foregroundColor: Colors.white,
//                                   elevation: 0
//                               ),
//                             ),
//                             const SizedBox(width: 8),
//                             ElevatedButton.icon(
//                               onPressed: () => _openAddEditForm(),
//                               icon: const Icon(Icons.add, size: 16),
//                               label: const Text('Thêm'),
//                               style: ElevatedButton.styleFrom(
//                                   backgroundColor: Colors.white,
//                                   foregroundColor: Colors.teal
//                               ),
//                             ),
//                           ],
//                         )
//                       ],
//                     ),
//                   ),
//                   SizedBox(
//                       width: 80, height: 80,
//                       child: Stack(
//                           fit: StackFit.expand,
//                           children: [
//                             const CircularProgressIndicator(value: 1, color: Colors.white24, strokeWidth: 8),
//                             CircularProgressIndicator(value: rate / 100, color: Colors.white, strokeWidth: 8),
//                             Center(child: Text('$rate%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))
//                           ]
//                       )
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 24),
//
//             // Search & Filter
//             Card(
//               elevation: 2,
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   children: [
//                     TextField(
//                       decoration: InputDecoration(
//                           hintText: 'Tìm theo tên hoặc MSSV...',
//                           prefixIcon: const Icon(Icons.search),
//                           border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
//                           filled: true,
//                           fillColor: Colors.grey.shade100
//                       ),
//                       onChanged: (val) {
//                         _searchTerm = val;
//                         _filterStudents();
//                       },
//                     ),
//                     const SizedBox(height: 12),
//                     DropdownButtonFormField<String>(
//                       value: dropdownValue,
//                       decoration: InputDecoration(
//                           border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
//                           filled: true,
//                           fillColor: Colors.grey.shade100,
//                           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0)
//                       ),
//                       items: [
//                         const DropdownMenuItem(value: 'all', child: Text('Tất cả lớp')),
//                         ...classes.map((c) => DropdownMenuItem(value: c, child: Text(c)))
//                       ],
//                       onChanged: (val) {
//                         setState(() {
//                           _classFilter = val!;
//                           _filterStudents();
//                         });
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 24),
//
//             // Mini Stats
//             Row(
//                 children: [
//                   _buildStatCard('Hoàn thành', completed, Colors.green, Icons.check_circle),
//                   const SizedBox(width: 8),
//                   _buildStatCard('Đang khám', inProgress, Colors.orange, Icons.timelapse),
//                   const SizedBox(width: 8),
//                   _buildStatCard('Chưa khám', notStarted, Colors.grey, Icons.schedule)
//                 ]
//             ),
//             const SizedBox(height: 24),
//
//             // Student List
//             Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [Text('Danh sách (${_filteredStudents.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))]
//             ),
//             const SizedBox(height: 12),
//
//             if (_isLoading)
//               const Center(child: CircularProgressIndicator())
//             else if (_filteredStudents.isEmpty)
//               const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('Không tìm thấy sinh viên')))
//             else
//               ListView.separated(
//                 shrinkWrap: true,
//                 physics: const NeverScrollableScrollPhysics(),
//                 itemCount: _filteredStudents.length,
//                 separatorBuilder: (_, __) => const SizedBox(height: 12),
//                 itemBuilder: (context, index) {
//                   final student = _filteredStudents[index];
//                   final status = _getStudentStatus(student);
//                   return _buildStudentItem(student, status);
//                 },
//               ),
//             const SizedBox(height: 80),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildStatCard(String label, int count, Color color, IconData icon) {
//     return Expanded(
//         child: Container(
//             padding: const EdgeInsets.symmetric(vertical: 16),
//             decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
//             child: Column(
//                 children: [
//                   Icon(icon, color: color, size: 20),
//                   const SizedBox(height: 4),
//                   Text('$count', style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
//                   Text(label, style: TextStyle(color: color, fontSize: 10))
//                 ]
//             )
//         )
//     );
//   }
//
//   Widget _buildStudentItem(Student student, String status) {
//     HealthRecord? record;
//     try { record = _healthRecords.firstWhere((r) => r.studentId == student.id); } catch (_) {}
//     final completedCount = record?.completedStations.length ?? 0;
//
//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             Row(
//                 children: [
//                   CircleAvatar(
//                       backgroundColor: Colors.purple.shade50,
//                       child: Text(student.name.isNotEmpty ? student.name[0] : '?', style: TextStyle(color: Colors.purple.shade700))
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                       child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//                             Text('${student.mssv} • ${student.className}', style: const TextStyle(color: Colors.grey, fontSize: 12))
//                           ]
//                       )
//                   ),
//                   _buildStatusBadge(status)
//                 ]
//             ),
//             const SizedBox(height: 12),
//             Row(
//                 children: [
//                   const Text('Tiến độ', style: TextStyle(fontSize: 10, color: Colors.grey)),
//                   const Spacer(),
//                   Text('$completedCount/4', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.purple))
//                 ]
//             ),
//             const SizedBox(height: 4),
//             LinearProgressIndicator(value: completedCount / 4, backgroundColor: Colors.grey.shade100, color: Colors.purple, borderRadius: BorderRadius.circular(4), minHeight: 6),
//             const SizedBox(height: 12),
//             Row(
//                 children: [
//                   Expanded(
//                       child: OutlinedButton.icon(
//                           onPressed: () { showDialog(context: context, builder: (_) => StudentDetailDialog(student: student, record: record)); },
//                           icon: const Icon(Icons.visibility, size: 14),
//                           label: const Text('Chi tiết', style: TextStyle(fontSize: 12))
//                       )
//                   ),
//                   const SizedBox(width: 8),
//
//                   // --- NÚT QR CODE ---
//                   // IconButton(
//                   //   onPressed: () => _showQrDialog(student), // Gọi hàm mở Dialog QR
//                   //   icon: const Icon(Icons.qr_code, size: 20, color: Colors.purple),
//                   //   style: IconButton.styleFrom(backgroundColor: Colors.purple.shade50),
//                   // ),
//
//                   IconButton(
//                     onPressed: () => _showQrDialog(student), // Gọi hàm _showQrDialog
//                     icon: const Icon(Icons.qr_code_2, size: 24, color: Colors.purple), // Thử đổi icon thành qr_code_2 cho đẹp
//                     style: IconButton.styleFrom(
//                       backgroundColor: Colors.purple.shade50,
//                       padding: const EdgeInsets.all(8), // Thêm padding để dễ bấm
//                     ),
//                   ),
//
//                   const SizedBox(width: 8),
//                   IconButton(
//                       onPressed: () => _openAddEditForm(student),
//                       icon: const Icon(Icons.edit, size: 20, color: Colors.grey),
//                       style: IconButton.styleFrom(backgroundColor: Colors.grey.shade100)
//                   ),
//                   const SizedBox(width: 8),
//                   IconButton(
//                       onPressed: () => _deleteStudent(student),
//                       icon: const Icon(Icons.delete, size: 20, color: Colors.red),
//                       style: IconButton.styleFrom(backgroundColor: Colors.red.shade50)
//                   )
//                 ]
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildStatusBadge(String status) {
//     Color color; String text;
//     switch (status) { case 'completed': color = Colors.green; text = 'Hoàn thành'; break; case 'in_progress': color = Colors.orange; text = 'Đang khám'; break; default: color = Colors.grey; text = 'Chưa khám'; }
//     return Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)), child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)));
//   }
//}