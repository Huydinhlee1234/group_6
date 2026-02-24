import 'package:flutter/material.dart';

import '../pages/admin/admin_dashboard.dart';
import 'login_page.dart';

// import '../ui/pages/staff/staff_dashboard.dart'; // Import Staff nếu có

class LogoutHelper {

  static void logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: const Text('Đăng xuất'),
          content: const Text('Bạn có chắc chắn muốn đăng xuất không?'),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop(); // Đóng dialog

                // Xóa stack và chuyển về Login
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => LoginPage(
                      onLoginSuccess: (user) {
                        // --- LOGIC ĐIỀU HƯỚNG SAU KHI ĐĂNG NHẬP LẠI ---
                        if (user.type == 'admin') {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              // Bỏ 'const' vì 'user' là biến động
                              builder: (_) => AdminDashboard(user: user),
                            ),
                          );
                        } else {
                          // Logic cho Staff (nếu có)
                          // Navigator.pushReplacement(
                          //   context,
                          //   MaterialPageRoute(builder: (_) => StaffDashboard(user: user)),
                          // );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Chưa có màn hình Staff')),
                          );
                        }
                      },
                    ),
                  ),
                      (route) => false,
                );
              },
              child: const Text('Đăng xuất', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}