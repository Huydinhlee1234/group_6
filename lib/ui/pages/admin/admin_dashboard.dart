import 'package:flutter/material.dart';
import '../../../models/user_model.dart';
import '../../../models/email_models.dart';
import '../../../database/db_helper.dart';

// Import các Widget con
import '../../widgets/admin_sidebar.dart';
import 'campaigns/admin_campaigns_tab.dart';
import 'overview/admin_overview_tab.dart';
import 'overview/bulk_email/bulk_email_dialog.dart';
import 'reports/admin_reports_tab.dart' hide OverviewTab;
import 'students/admin_students_tab.dart';


class AdminDashboard extends StatefulWidget {
  final User user;
  final VoidCallback onLogout;

  const AdminDashboard({
    super.key,
    required this.user,
    required this.onLogout,
  });

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  // Thay đổi kiểu dữ liệu phù hợp với enum AdminPage của bạn (nếu có)
  // Nếu chưa có enum, bạn có thể dùng int index hoặc String
  AdminPage _currentPage = AdminPage.overview;

  Future<void> _openBulkEmailDialog() async {
    final students = await DatabaseHelper.instance.getAllStudents();

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => BulkEmailDialog(
        students: students,
        campaignId: 'c1',
        onSend: (EmailData data) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đang gửi email...'), backgroundColor: Colors.blue),
          );

          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Thành công!'), backgroundColor: Colors.green),
              );
            }
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 768;

    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: !isDesktop
          ? FloatingActionButton(
        onPressed: _openBulkEmailDialog,
        shape: const CircleBorder(),
        child: Container(
          width: 60, height: 60,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [Colors.purple, Colors.blue]),
          ),
          child: const Icon(Icons.mail, color: Colors.white),
        ),
      )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: !isDesktop ? _buildMobileBottomNav() : null,

      // --- THÊM SafeArea TẠI ĐÂY ---
      body: SafeArea(
        child: Row(
          children: [
            if (isDesktop)
              AdminSidebar(
                currentPage: _currentPage,
                onPageChanged: (page) => setState(() => _currentPage = page),
                onLogout: widget.onLogout,
              ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.grey.shade50, Colors.blue.shade50.withOpacity(0.3)],
                  ),
                ),
                child: _buildPageContent(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageContent() {
    switch (_currentPage) {
      case AdminPage.overview:
        return const OverviewTab();
      case AdminPage.campaigns:
        return const CampaignsTab();
      case AdminPage.students:
        return const StudentsTab();
      case AdminPage.reports:
        return const ReportsTab();
    }
  }

  Widget _buildMobileBottomNav() {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8.0,
      child: SizedBox(
        height: 60,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _mobileNavItem(AdminPage.overview, Icons.dashboard, "Tổng quan"),
            _mobileNavItem(AdminPage.campaigns, Icons.calendar_today, "Chiến dịch"),
            const SizedBox(width: 40),
            _mobileNavItem(AdminPage.students, Icons.people, "Sinh viên"),
            _mobileNavItem(AdminPage.reports, Icons.bar_chart, "Báo cáo"),
          ],
        ),
      ),
    );
  }

  Widget _mobileNavItem(AdminPage page, IconData icon, String label) {
    final isActive = _currentPage == page;
    return InkWell(
      onTap: () => setState(() => _currentPage = page),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: isActive ? Colors.purple : Colors.grey, size: isActive ? 26 : 24),
          Text(label, style: TextStyle(fontSize: 10, color: isActive ? Colors.purple : Colors.grey)),
        ],
      ),
    );
  }
}