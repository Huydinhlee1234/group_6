import 'package:flutter/material.dart';
import '../../../../../database/db_helper.dart';
import '../../../../../models/campaign.dart';
import '../../../../../models/student.dart';
import '../../../../../models/health_record.dart';
import '../../../../../data/app_constants.dart'; // Import STATIONS

class CampaignDetailScreen extends StatefulWidget {
  final Campaign campaign;
  const CampaignDetailScreen({super.key, required this.campaign});

  @override
  State<CampaignDetailScreen> createState() => _CampaignDetailScreenState();
}

class _CampaignDetailScreenState extends State<CampaignDetailScreen> {
  List<Student> _students = [];
  List<HealthRecord> _records = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final db = DatabaseHelper.instance;
    final allStudents = await db.getAllStudents();
    final allRecords = await db.getAllHealthRecords();

    if (mounted) {
      setState(() {
        _students = allStudents.where((s) => s.campaignId == widget.campaign.id).toList();
        _records = allRecords;
        _isLoading = false;
      });
    }
  }

  bool _isStationCompleted(int studentId, String stationId) {
    try {
      final record = _records.firstWhere((r) => r.studentId == studentId);
      return record.completedStations.contains(stationId);
    } catch (_) {
      return false;
    }
  }

  String _getOverallStatus(int studentId) {
    try {
      final record = _records.firstWhere((r) => r.studentId == studentId);
      if (record.completedStations.length == STATIONS.length) return 'Hoàn thành';
      if (record.completedStations.isNotEmpty) return 'Đang khám';
      return 'Chưa khám';
    } catch (_) {
      return 'Chưa khám';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(widget.campaign.name, style: const TextStyle(fontSize: 16)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card Thông tin chiến dịch
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildInfoRow('Thời gian', '${widget.campaign.startDate} - ${widget.campaign.endDate}'),
                    const Divider(),
                    _buildInfoRow('Địa điểm', widget.campaign.location),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Text('Danh sách sinh viên', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            // Bảng sinh viên (Cho phép cuộn ngang)
            if (_students.isEmpty)
              const Center(child: Text('Chưa có sinh viên trong chiến dịch này'))
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: MaterialStateProperty.all(Colors.blue.shade50),
                  columns: [
                    const DataColumn(label: Text('Mã SV')),
                    const DataColumn(label: Text('Họ tên')),
                    ...STATIONS.map((s) => DataColumn(label: Text(s.name))),
                    const DataColumn(label: Text('Trạng thái')),
                  ],
                  rows: _students.map((student) {
                    final status = _getOverallStatus(student.id);
                    return DataRow(cells: [
                      DataCell(Text(student.mssv)),
                      DataCell(Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                      ...STATIONS.map((s) => DataCell(
                          _isStationCompleted(student.id, s.id)
                              ? const Icon(Icons.check_circle, color: Colors.green, size: 20)
                              : const Icon(Icons.circle_outlined, color: Colors.grey, size: 20)
                      )),
                      DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: status == 'Hoàn thành' ? Colors.green.shade100 : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(status, style: TextStyle(fontSize: 12, color: status == 'Hoàn thành' ? Colors.green.shade800 : Colors.black)),
                          )
                      ),
                    ]);
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}