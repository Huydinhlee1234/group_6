// import '../models/user_model.dart';
// import '../models/student.dart';
// import '../models/health_record.dart';
//
// // --- MODELS MỚI CHO DASHBOARD ---
// class Campaign {
//   final String id;
//   final String name;
//   final String status;
//   final String location;
//
//   Campaign({required this.id, required this.name, required this.status, required this.location});
// }
//
// class Station {
//   final String id;
//   final String name;
//
//   Station({required this.id, required this.name});
// }
//
// // --- DỮ LIỆU MOCK ---
//
// // 1. Users (SỬA LỖI Ở ĐÂY: đổi 'id' thành 'uId')
// final List<User> MOCK_USERS = [
//   User(uId: 1, username: 'admin', password: '123', type: 'admin'),
//   User(uId: 2, username: 'nvyt1', password: '123', type: 'health_staff'),
// ];
//
// // 2. Campaigns
// final List<Campaign> CAMPAIGNS = [
//   Campaign(id: 'c1', name: 'Khám Sức Khỏe K48 - Đợt 1', status: 'ongoing', location: 'Hội trường A'),
//   Campaign(id: 'c2', name: 'Khám Sức Khỏe K47', status: 'completed', location: 'Nhà thi đấu'),
// ];
//
// // 3. Stations
// final List<Station> STATIONS = [
//   Station(id: 'st1', name: 'Đo Chiều cao & Cân nặng'),
//   Station(id: 'st2', name: 'Khám Thị lực'),
//   Station(id: 'st3', name: 'Khám Nội & Tim mạch'),
//   Station(id: 'st4', name: 'Kết luận cuối cùng'),
// ];
//
// // 4. Students
// final List<Student> STUDENTS = [
//   Student(id: '1', mssv: 'SV001', name: 'Nguyễn Văn A', email: 'a@test.com'),
//   Student(id: '2', mssv: 'SV002', name: 'Trần Thị B', email: 'b@test.com'),
//   Student(id: '3', mssv: 'SV003', name: 'Lê Văn C', email: 'c@test.com'),
//   Student(id: '4', mssv: 'SV004', name: 'Phạm Thị D', email: 'd@test.com'),
//   Student(id: '5', mssv: 'SV005', name: 'Hoàng Văn E', email: 'e@test.com'),
// ];
//
// // 5. Health Records (Đã khớp với model mới cập nhật ở trên)
// final List<HealthRecord> HEALTH_RECORDS = [
//   HealthRecord(id: 'r1', studentId: '1', result: 'Bình thường', completedStations: ['st1', 'st2', 'st3', 'st4']),
//   HealthRecord(id: 'r2', studentId: '2', result: 'Cận thị', completedStations: ['st1', 'st2']),
//   HealthRecord(id: 'r3', studentId: '3', result: 'Bình thường', completedStations: ['st1']),
// ];