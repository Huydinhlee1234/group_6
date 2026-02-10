class Student {
  final int id;
  final String mssv;
  final String name;
  final String className;
  final String email;
  final int campaignId;

  Student({
    required this.id,
    required this.mssv,
    required this.name,
    required this.className,
    required this.email,
    required this.campaignId,
  });

  // Ánh xạ dữ liệu từ Database (cột ERD mới) sang Model
  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['s_id'] ?? 0,          // Database: s_id
      mssv: map['mssv'] ?? '',
      name: map['fullname'] ?? '',   // Database: fullname
      className: map['class'] ?? '', // Database: class
      email: map['email'] ?? '',
      campaignId: map['c_id'] ?? 0,  // Database: c_id
    );
  }

  Map<String, dynamic> toMap() {
    return {
      // 's_id': id, // ID tự tăng
      'mssv': mssv,
      'fullname': name,
      'class': className,
      'email': email,
      'c_id': campaignId,
    };
  }
}