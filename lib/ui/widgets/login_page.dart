// import 'package:flutter/material.dart';
// import '../../database/db_helper.dart';
// import '../../models/user_model.dart';
// import 'floating_icon.dart'; // File widget icon bay bay bạn đã tạo
//
// class LoginPage extends StatefulWidget {
//   final Function(User) onLoginSuccess;
//
//   const LoginPage({super.key, required this.onLoginSuccess});
//
//   @override
//   State<LoginPage> createState() => _LoginPageState();
// }
//
// class _LoginPageState extends State<LoginPage> {
//   final TextEditingController _usernameController = TextEditingController();
//   // Mặc định login mẫu: admin / 123
//   String _selectedType = 'admin';
//   bool _isLoading = false;
//
//   Future<void> _handleLogin() async {
//     final username = _usernameController.text;
//     // Lưu ý: Trong ảnh demo không có ô nhập password, nhưng DB cần password.
//     // Tôi sẽ mặc định password là '123' nếu giao diện không có ô nhập,
//     // hoặc bạn có thể thêm ô nhập password vào nếu muốn.
//     // Ở đây tôi giả định dùng password mặc định '123' cho tiện test giao diện giống ảnh.
//     const password = '123';
//
//     if (username.isEmpty) {
//       _showError('Vui lòng nhập tên đăng nhập');
//       return;
//     }
//
//     setState(() => _isLoading = true);
//
//     try {
//       // Gọi SQLite
//       User? user = await DatabaseHelper.instance.login(username, password);
//
//       if (user != null) {
//         if (user.type == _selectedType) {
//           widget.onLoginSuccess(user);
//         } else {
//           _showError('Sai vai trò. Tài khoản này là ${_mapRoleName(user.type)}');
//         }
//       } else {
//         _showError('Tài khoản không tồn tại (Mật khẩu mặc định: 123)');
//       }
//     } catch (e) {
//       _showError('Lỗi hệ thống: $e');
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
//
//   void _showError(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text(message), backgroundColor: Colors.red),
//     );
//   }
//
//   String _mapRoleName(String type) => type == 'admin' ? 'Quản trị viên' : 'NV Y tế';
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [Color(0xFF3B82F6), Color(0xFF2563EB)], // Màu xanh dương chuẩn
//           ),
//         ),
//         child: Stack(
//           children: [
//             // --- Hiệu ứng nền (Floating Icons) ---
//             const FloatingIcon(top: 60, left: 30, icon: Icons.favorite_border, size: 60, iconSize: 30),
//             const FloatingIcon(bottom: 100, right: -20, icon: Icons.show_chart, size: 120, iconSize: 60),
//
//             // --- Nội dung chính ---
//             Center(
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.symmetric(horizontal: 24.0),
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     // Header Logo
//                     Container(
//                       width: 80,
//                       height: 80,
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(24),
//                       ),
//                       child: const Icon(Icons.favorite, color: Color(0xFF2563EB), size: 40),
//                     ),
//                     const SizedBox(height: 16),
//                     const Text(
//                       'Health Check',
//                       style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
//                     ),
//                     const Text(
//                       'Hệ thống Khám Sức Khỏe Sinh Viên',
//                       style: TextStyle(color: Colors.white70, fontSize: 14),
//                     ),
//                     const SizedBox(height: 32),
//
//                     // --- LOGIN CARD ---
//                     Container(
//                       padding: const EdgeInsets.all(24),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(24),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.1),
//                             blurRadius: 20,
//                             offset: const Offset(0, 10),
//                           ),
//                         ],
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.stretch,
//                         children: [
//                           const Text(
//                             'Đăng nhập',
//                             textAlign: TextAlign.center,
//                             style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A)),
//                           ),
//                           const SizedBox(height: 8),
//                           const Text(
//                             'Chào mừng bạn trở lại',
//                             textAlign: TextAlign.center,
//                             style: TextStyle(color: Colors.grey, fontSize: 14),
//                           ),
//                           const SizedBox(height: 24),
//
//                           // Input Username
//                           const Text('Tên đăng nhập', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black87)),
//                           const SizedBox(height: 8),
//                           TextField(
//                             controller: _usernameController,
//                             decoration: InputDecoration(
//                               filled: true,
//                               fillColor: const Color(0xFFF3F4F6), // Màu xám nhạt nền input
//                               hintText: 'Nhập tên đăng nhập',
//                               hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
//                               prefixIcon: const Icon(Icons.person_outline, color: Colors.grey),
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                                 borderSide: BorderSide.none,
//                               ),
//                               contentPadding: const EdgeInsets.symmetric(vertical: 16),
//                             ),
//                           ),
//                           const SizedBox(height: 20),
//
//                           // Role Selection
//                           const Text('Chọn vai trò', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black87)),
//                           const SizedBox(height: 12),
//
//                           // Admin Role Item
//                           _buildRoleItem(
//                             value: 'admin',
//                             title: 'Quản trị viên',
//                             subtitle: 'Quản lý hệ thống',
//                             icon: Icons.security,
//                             activeColor: Colors.blue,
//                           ),
//                           const SizedBox(height: 12),
//
//                           // Staff Role Item
//                           _buildRoleItem(
//                             value: 'health_staff',
//                             title: 'Nhân viên y tế',
//                             subtitle: 'Khám và ghi nhận',
//                             icon: Icons.favorite_border,
//                             activeColor: Colors.blue,
//                           ),
//
//                           const SizedBox(height: 24),
//
//                           // Login Button
//                           SizedBox(
//                             height: 50,
//                             child: ElevatedButton(
//                               onPressed: _isLoading ? null : _handleLogin,
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: const Color(0xFF2563EB), // Blue 600
//                                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                                 elevation: 0,
//                               ),
//                               child: _isLoading
//                                   ? const CircularProgressIndicator(color: Colors.white)
//                                   : const Text('Đăng nhập', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
//                             ),
//                           ),
//
//                           // Footer Demo Accounts
//                           // const SizedBox(height: 24),
//                           // const Divider(),
//                           // const SizedBox(height: 12),
//                           // const Text('Tài khoản demo', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)),
//                           // const SizedBox(height: 12),
//                           // Row(
//                           //   children: [
//                           //     Expanded(child: _buildDemoTag('Admin', 'admin', Colors.blue)),
//                           //     const SizedBox(width: 12),
//                           //     Expanded(child: _buildDemoTag('Nhân viên', 'nvyt1', Colors.purple)),
//                           //   ],
//                           // ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // Widget hiển thị từng dòng chọn Role
//   Widget _buildRoleItem({
//     required String value,
//     required String title,
//     required String subtitle,
//     required IconData icon,
//     required Color activeColor,
//   }) {
//     final isSelected = _selectedType == value;
//
//     return GestureDetector(
//       onTap: () => setState(() => _selectedType = value),
//       child: Container(
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: isSelected ? const Color(0xFFEFF6FF) : const Color(0xFFF9FAFB), // Blue-50 vs Gray-50
//           border: Border.all(
//               color: isSelected ? activeColor : Colors.transparent,
//               width: 1.5
//           ),
//           borderRadius: BorderRadius.circular(12),
//         ),
//         child: Row(
//           children: [
//             // Radio Circle
//             Icon(
//               isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
//               color: isSelected ? activeColor : Colors.grey,
//               size: 20,
//             ),
//             const SizedBox(width: 12),
//
//             // Icon Box
//             Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: isSelected ? activeColor : Colors.grey.shade200,
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(icon, size: 20, color: isSelected ? Colors.white : Colors.grey),
//             ),
//             const SizedBox(width: 12),
//
//             // Text
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: isSelected ? Colors.black87 : Colors.grey.shade700)),
//                 Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
//               ],
//             )
//           ],
//         ),
//       ),
//     );
//   }
//
//   // Widget hiển thị Tag Demo Account
//   Widget _buildDemoTag(String label, String code, Color color) {
//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.05),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Column(
//         children: [
//           Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
//           const SizedBox(height: 2),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//             decoration: BoxDecoration(
//                 color: color.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(4)
//             ),
//             child: Text(code, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
//           )
//         ],
//       ),
//     );
//   }
// }
//
//
//
//


import 'package:flutter/material.dart';
import '../../database/db_helper.dart';
import '../../models/user_model.dart';
import '../widgets/floating_icon.dart'; // Đảm bảo bạn đã có file này

class LoginPage extends StatefulWidget {
  // Callback này rất quan trọng: Nó giúp file Login này không cần biết
  // AdminDashboard hay StaffDashboard nằm ở đâu. Nó chỉ trả về User thành công.
  final Function(User) onLoginSuccess;

  const LoginPage({super.key, required this.onLoginSuccess});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();

  // Mặc định role là admin như giao diện của bạn
  String _selectedType = 'admin';
  bool _isLoading = false;

  Future<void> _handleLogin() async {
    final username = _usernameController.text;
    // Mặc định password là '123' theo yêu cầu giữ nguyên giao diện (không có ô pass)
    const password = '123';

    if (username.isEmpty) {
      _showError('Vui lòng nhập tên đăng nhập');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Gọi SQLite
      User? user = await DatabaseHelper.instance.login(username, password);

      if (user != null) {
        if (user.type == _selectedType) {
          // Đăng nhập thành công -> Gọi callback
          widget.onLoginSuccess(user);
        } else {
          _showError('Sai vai trò. Tài khoản này là ${_mapRoleName(user.type)}');
        }
      } else {
        _showError('Tài khoản không tồn tại (Mật khẩu mặc định: 123)');
      }
    } catch (e) {
      _showError('Lỗi hệ thống: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  String _mapRoleName(String type) => type == 'admin' ? 'Quản trị viên' : 'NV Y tế';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3B82F6), Color(0xFF2563EB)], // Màu xanh dương chuẩn
          ),
        ),
        child: Stack(
          children: [
            // --- Hiệu ứng nền (Floating Icons) ---
            const FloatingIcon(top: 60, left: 30, icon: Icons.favorite_border, size: 60, iconSize: 30),
            const FloatingIcon(bottom: 100, right: -20, icon: Icons.show_chart, size: 120, iconSize: 60),

            // --- Nội dung chính ---
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Header Logo
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(Icons.favorite, color: Color(0xFF2563EB), size: 40),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Health Check',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const Text(
                      'Hệ thống Khám Sức Khỏe Sinh Viên',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 32),

                    // --- LOGIN CARD ---
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Đăng nhập',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A)),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Chào mừng bạn trở lại',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey, fontSize: 14),
                          ),
                          const SizedBox(height: 24),

                          // Input Username
                          const Text('Tên đăng nhập', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black87)),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _usernameController,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: const Color(0xFFF3F4F6), // Màu xám nhạt nền input
                              hintText: 'Nhập tên đăng nhập',
                              hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                              prefixIcon: const Icon(Icons.person_outline, color: Colors.grey),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Role Selection
                          const Text('Chọn vai trò', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black87)),
                          const SizedBox(height: 12),

                          // Admin Role Item
                          _buildRoleItem(
                            value: 'admin',
                            title: 'Quản trị viên',
                            subtitle: 'Quản lý hệ thống',
                            icon: Icons.security,
                            activeColor: Colors.blue,
                          ),
                          const SizedBox(height: 12),

                          // Staff Role Item
                          _buildRoleItem(
                            value: 'staff', // Lưu ý: Database của bạn dùng 'staff' hay 'health_staff' thì sửa ở đây cho khớp
                            title: 'Nhân viên y tế',
                            subtitle: 'Khám và ghi nhận',
                            icon: Icons.favorite_border,
                            activeColor: Colors.blue,
                          ),

                          const SizedBox(height: 24),

                          // Login Button
                          SizedBox(
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _handleLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2563EB), // Blue 600
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                elevation: 0,
                              ),
                              child: _isLoading
                                  ? const CircularProgressIndicator(color: Colors.white)
                                  : const Text('Đăng nhập', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget hiển thị từng dòng chọn Role
  Widget _buildRoleItem({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color activeColor,
  }) {
    final isSelected = _selectedType == value;

    return GestureDetector(
      onTap: () => setState(() => _selectedType = value),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEFF6FF) : const Color(0xFFF9FAFB), // Blue-50 vs Gray-50
          border: Border.all(
              color: isSelected ? activeColor : Colors.transparent,
              width: 1.5
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            // Radio Circle
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: isSelected ? activeColor : Colors.grey,
              size: 20,
            ),
            const SizedBox(width: 12),

            // Icon Box
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? activeColor : Colors.grey.shade200,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: isSelected ? Colors.white : Colors.grey),
            ),
            const SizedBox(width: 12),

            // Text
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: isSelected ? Colors.black87 : Colors.grey.shade700)),
                Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
              ],
            )
          ],
        ),
      ),
    );
  }
}