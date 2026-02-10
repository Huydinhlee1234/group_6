// lib/models/user_model.dart

class User {
  final int? uId;        // Tương ứng u_id (Primary Key)
  final String username;
  final String password;
  final String type;     // Tương ứng cột type (VD: 'admin', 'staff')

  User({
    this.uId,
    required this.username,
    required this.password,
    required this.type,
  });

  // Chuyển từ Map (SQLite) sang Object
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      uId: map['u_id'],
      username: map['username'],
      password: map['password'],
      type: map['type'],
    );
  }

  // Chuyển từ Object sang Map (để lưu vào SQLite)
  Map<String, dynamic> toMap() {
    return {
      'u_id': uId,
      'username': username,
      'password': password,
      'type': type,
    };
  }
}