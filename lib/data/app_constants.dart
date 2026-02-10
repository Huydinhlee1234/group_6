// lib/data/app_constants.dart

class Station {
  final String id;
  final String name;

  const Station({required this.id, required this.name});
}

// Danh sách các trạm khám cố định của quy trình
const List<Station> STATIONS = [
  Station(id: 'st1', name: 'Đo Chiều cao & Cân nặng'),
  Station(id: 'st2', name: 'Khám Thị lực'),
  Station(id: 'st3', name: 'Khám Nội & Tim mạch'),
  Station(id: 'st4', name: 'Kết luận cuối cùng'),
];