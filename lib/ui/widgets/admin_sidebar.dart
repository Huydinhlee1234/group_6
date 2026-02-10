import 'package:flutter/material.dart';

// Enum để định danh các trang
enum AdminPage { overview, campaigns, students, reports }

class AdminSidebar extends StatelessWidget {
  final AdminPage currentPage;
  final Function(AdminPage) onPageChanged;
  final VoidCallback onLogout;

  const AdminSidebar({
    super.key,
    required this.currentPage,
    required this.onPageChanged,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: Colors.grey.shade200)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildNavItem(AdminPage.overview, 'Tổng quan', Icons.dashboard, Colors.blue),
                const SizedBox(height: 8),
                _buildNavItem(AdminPage.campaigns, 'Chiến dịch', Icons.calendar_today, Colors.purple),
                const SizedBox(height: 8),
                _buildNavItem(AdminPage.students, 'Sinh viên', Icons.people, Colors.green),
                const SizedBox(height: 8),
                _buildNavItem(AdminPage.reports, 'Báo cáo', Icons.bar_chart, Colors.orange),
              ],
            ),
          ),
          _buildLogoutButton(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFF2563EB), Color(0xFF9333EA)]),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Health Check', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
          SizedBox(height: 4),
          Text('Admin Dashboard', style: TextStyle(fontSize: 14, color: Color(0xFFDBEAFE))),
        ],
      ),
    );
  }

  Widget _buildNavItem(AdminPage page, String label, IconData icon, MaterialColor color) {
    final isActive = currentPage == page;
    return InkWell(
      onTap: () => onPageChanged(page),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: isActive ? LinearGradient(colors: [color.shade500, color.shade600]) : null,
          color: isActive ? null : Colors.transparent,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: isActive ? Colors.white : Colors.grey.shade600),
            const SizedBox(width: 16),
            Text(label, style: TextStyle(fontWeight: FontWeight.w500, color: isActive ? Colors.white : Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: OutlinedButton.icon(
        onPressed: onLogout,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 50),
          side: BorderSide(color: Colors.grey.shade200),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          foregroundColor: Colors.grey.shade700,
        ),
        icon: const Icon(Icons.logout, size: 20),
        label: const Text('Đăng xuất'),
      ),
    );
  }
}