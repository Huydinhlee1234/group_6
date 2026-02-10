class Campaign {
  final int id;
  final String name;
  final String startDate;
  final String endDate;
  final String location;
  final String status; // Thuộc tính này tính toán dựa trên ngày tháng

  Campaign({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.location,
    this.status = 'upcoming',
  });

  factory Campaign.fromMap(Map<String, dynamic> map) {
    // Tính toán trạng thái dựa trên ngày hiện tại
    String calcStatus = 'upcoming';
    try {
      final start = DateTime.parse(map['start_date']);
      final end = DateTime.parse(map['end_date']);
      final now = DateTime.now();

      if (now.isAfter(start.subtract(const Duration(days: 1))) &&
          now.isBefore(end.add(const Duration(days: 1)))) {
        calcStatus = 'ongoing';
      } else if (now.isAfter(end)) {
        calcStatus = 'completed';
      }
    } catch (_) {}

    return Campaign(
      id: map['c_id'] ?? 0,        // Database: c_id
      name: map['c_name'] ?? '',   // Database: c_name
      startDate: map['start_date'] ?? '',
      endDate: map['end_date'] ?? '',
      location: map['location'] ?? '',
      status: calcStatus,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'c_name': name,
      'start_date': startDate,
      'end_date': endDate,
      'location': location,
    };
  }
}