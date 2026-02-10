import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_model.dart';
import '../models/campaign.dart';
import '../models/student.dart';
import '../models/health_record.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('health_check_erd_v2.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    // 1. User
    await db.execute('''
      CREATE TABLE user (
        u_id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        password TEXT NOT NULL,
        type TEXT NOT NULL
      )
    ''');

    // 2. Campaign
    await db.execute('''
      CREATE TABLE campaign (
        c_id INTEGER PRIMARY KEY AUTOINCREMENT,
        c_name TEXT NOT NULL,
        start_date TEXT,
        end_date TEXT,
        location TEXT
      )
    ''');

    // 3. User_Campaign
    await db.execute('''
      CREATE TABLE user_campaign (
        u_id INTEGER,
        c_id INTEGER,
        PRIMARY KEY (u_id, c_id),
        FOREIGN KEY (u_id) REFERENCES user (u_id),
        FOREIGN KEY (c_id) REFERENCES campaign (c_id)
      )
    ''');

    // 4. Student
    await db.execute('''
      CREATE TABLE student (
        s_id INTEGER PRIMARY KEY AUTOINCREMENT,
        mssv TEXT NOT NULL,
        email TEXT,
        fullname TEXT NOT NULL,
        class TEXT,
        c_id INTEGER,
        FOREIGN KEY (c_id) REFERENCES campaign (c_id)
      )
    ''');

    // 5. Health Record
    await db.execute('''
      CREATE TABLE health_record (
        record_id INTEGER PRIMARY KEY AUTOINCREMENT,
        s_id INTEGER,
        qr TEXT,
        height REAL,
        weight REAL,
        left_eye INTEGER,
        right_eye INTEGER,
        Systolic INTEGER,
        Diastolic INTEGER,
        conclusion TEXT,
        FOREIGN KEY (s_id) REFERENCES student (s_id)
      )
    ''');

    await _seedData(db);
  }

  Future<void> _seedData(Database db) async {
    await db.insert('user', {'username': 'admin', 'password': '123', 'type': 'admin'});

    int cId = await db.insert('campaign', {
      'c_name': 'Khám Sức Khỏe K48',
      'start_date': '2026-02-01',
      'end_date': '2026-02-28',
      'location': 'Hội trường A'
    });

    for (int i = 1; i <= 20; i++) {
      int sId = await db.insert('student', {
        'mssv': 'SV${i.toString().padLeft(3, '0')}',
        'fullname': 'Sinh Vien $i',
        'email': 'sv$i@school.edu.vn',
        'class': i % 2 == 0 ? 'CNTT' : 'Kinh Te',
        'c_id': cId
      });

      if (i <= 15) {
        await db.insert('health_record', {
          's_id': sId,
          'qr': 'QR_$i',
          'height': 170.0,
          'weight': 60.0,
          'left_eye': 10,
          'right_eye': 10,
          'Systolic': 120,
          'Diastolic': 80,
          'conclusion': 'Bình thường'
        });
      }
    }
  }

  // --- CRUD OPERATIONS ---

  // User
  Future<User?> login(String username, String password) async {
    final db = await instance.database;
    final result = await db.query('user', where: 'username = ? AND password = ?', whereArgs: [username, password]);
    if (result.isNotEmpty) return User.fromMap(result.first);
    return null;
  }

  // Campaign
  Future<List<Campaign>> getAllCampaigns() async {
    final db = await instance.database;
    final result = await db.query('campaign');
    return result.map((json) => Campaign.fromMap(json)).toList();
  }

  Future<int> insertCampaign(Campaign campaign) async {
    final db = await instance.database;
    return await db.insert('campaign', campaign.toMap());
  }

  Future<int> updateCampaign(Campaign campaign) async {
    final db = await instance.database;
    return await db.update('campaign', campaign.toMap(), where: 'c_id = ?', whereArgs: [campaign.id]);
  }

  Future<int> deleteCampaign(int id) async {
    final db = await instance.database;
    return await db.delete('campaign', where: 'c_id = ?', whereArgs: [id]);
  }

  // Student
  Future<List<Student>> getAllStudents() async {
    final db = await instance.database;
    final result = await db.query('student');
    return result.map((json) => Student.fromMap(json)).toList();
  }

  Future<void> insertBulkStudents(List<Student> students) async {
    final db = await instance.database;
    await db.transaction((txn) async {
      for (var s in students) {
        final exists = await txn.query('student', where: 'mssv = ?', whereArgs: [s.mssv]);
        if (exists.isEmpty) {
          await txn.insert('student', {
            'mssv': s.mssv,
            'fullname': s.name,
            'email': s.email,
            'class': s.className,
            'c_id': s.campaignId,
          });
        }
      }
    });
  }

  // --- MỚI THÊM: UPDATE & DELETE STUDENT ---
  Future<int> updateStudent(Student student) async {
    final db = await instance.database;
    return await db.update(
      'student',
      {
        'mssv': student.mssv,
        'fullname': student.name,
        'email': student.email,
        'class': student.className,
        'c_id': student.campaignId,
      },
      where: 's_id = ?',
      whereArgs: [student.id],
    );
  }

  Future<int> deleteStudent(int id) async {
    final db = await instance.database;
    await db.delete('health_record', where: 's_id = ?', whereArgs: [id]); // Xóa hồ sơ trước
    return await db.delete('student', where: 's_id = ?', whereArgs: [id]);
  }
  // ----------------------------------------

  // Health Record
  Future<List<HealthRecord>> getAllHealthRecords() async {
    final db = await instance.database;
    final result = await db.query('health_record');
    return result.map((json) => HealthRecord.fromMap(json)).toList();
  }

  // Lấy hồ sơ theo ID sinh viên
  Future<HealthRecord?> getHealthRecordByStudent(int studentId) async {
    final db = await instance.database;
    final result = await db.query(
      'health_record',
      where: 's_id = ?',
      whereArgs: [studentId],
    );
    if (result.isNotEmpty) return HealthRecord.fromMap(result.first);
    return null;
  }
}