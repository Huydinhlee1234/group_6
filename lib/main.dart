// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'dart:ui';
//
// // Import các file cần thiết
// import 'ui/widgets/login_page.dart';
// import 'ui/pages/admin/admin_dashboard.dart'; // Import Dashboard mới
// import 'models/user_model.dart';
//
// void main() {
//   WidgetsFlutterBinding.ensureInitialized();
//   SystemChrome.setPreferredOrientations([
//     DeviceOrientation.portraitUp,
//     DeviceOrientation.portraitDown,
//   ]);
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Health Check App',
//       // scrollBehavior: const MaterialScrollBehavior().copyWith(
//       //   dragDevices: {
//       //     PointerDeviceKind.mouse,
//       //     PointerDeviceKind.touch,
//       //     PointerDeviceKind.stylus,
//       //     PointerDeviceKind.unknown,
//       //   },
//       // ),
//       theme: ThemeData(
//         primarySwatch: Colors.blue,
//         useMaterial3: true,
//         fontFamily: 'Roboto',
//         scaffoldBackgroundColor: const Color(0xFFF5F7FA),
//       ),
//       home: Builder(
//         builder: (context) {
//           return LoginPage(
//             onLoginSuccess: (User user) {
//               // Điều hướng dựa trên role
//               if (user.type == 'admin') {
//                 Navigator.of(context).pushReplacement(
//                   MaterialPageRoute(
//                     builder: (context) => AdminDashboard(
//                       user: user,
//                       onLogout: () {
//                         // Logic đăng xuất: Reset về trang Login
//                         Navigator.of(context).pushAndRemoveUntil(
//                           MaterialPageRoute(
//                               builder: (context) => LoginPage(
//                                 onLoginSuccess: (u) => _navigateToDashboard(context, u),
//                               )
//                           ),
//                               (route) => false,
//                         );
//                       },
//                     ),
//                   ),
//                 );
//               } else {
//                 // TODO: Dieu hướng cho Nhân Viên Y Tế (StaffDashboard)
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(content: Text('Giao diện NVYT đang phát triển')),
//                 );
//               }
//             },
//           );
//         },
//       ),
//     );
//   }
//
//   // Hàm phụ trợ để tái sử dụng logic điều hướng
//   void _navigateToDashboard(BuildContext context, User user) {
//     if (user.type == 'admin') {
//       Navigator.of(context).pushReplacement(
//         MaterialPageRoute(
//           builder: (context) => AdminDashboard(
//             user: user,
//             onLogout: () {
//               Navigator.of(context).pushAndRemoveUntil(
//                 MaterialPageRoute(
//                     builder: (context) => LoginPage(
//                       onLoginSuccess: (u) => _navigateToDashboard(context, u),
//                     )
//                 ),
//                     (route) => false,
//               );
//             },
//           ),
//         ),
//       );
//     }
//   }
// }



import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:group_6/ui/widgets/login_page.dart';

// --- CẬP NHẬT ĐƯỜNG DẪN IMPORT ---
// Đảm bảo trỏ đúng đến file login_page.dart bạn đã tạo
import 'ui/pages/admin/admin_dashboard.dart';
import 'models/user_model.dart';
// import 'ui/pages/staff/staff_dashboard.dart'; // Bỏ comment nếu đã có

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Khóa màn hình dọc
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Health Check App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
      ),
      // Màn hình khởi động là Login
      home: Builder(
        builder: (context) {
          return LoginPage(
            onLoginSuccess: (User user) => _navigateToDashboard(context, user),
          );
        },
      ),
    );
  }

  // Hàm điều hướng tập trung
  void _navigateToDashboard(BuildContext context, User user) {
    if (user.type == 'admin') {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          // --- SỬA LỖI TẠI ĐÂY ---
          // AdminDashboard giờ chỉ cần truyền 'user'.
          // Không cần truyền 'onLogout' nữa vì đã dùng LogoutHelper bên trong.
          builder: (context) => AdminDashboard(user: user),
        ),
      );
    } else {
      // Logic cho Staff
      // Navigator.of(context).pushReplacement(
      //   MaterialPageRoute(builder: (context) => StaffDashboard(user: user)),
      // );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Giao diện NVYT đang phát triển')),
      );
    }
  }
}