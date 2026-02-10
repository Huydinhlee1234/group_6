import 'dart:convert';

class HealthRecord {
  final int id;
  final int studentId;
  final int campaignId;
  final double? height;
  final double? weight;
  final double? bmi;
  final int? leftEye;
  final int? rightEye;
  final int? systolic;
  final int? diastolic;
  final String? conclusion;
  final List<String> completedStations;

  HealthRecord({
    required this.id,
    required this.studentId,
    this.campaignId = 0,
    this.height,
    this.weight,
    this.bmi,
    this.leftEye,
    this.rightEye,
    this.systolic,
    this.diastolic,
    this.conclusion,
    required this.completedStations,
  });

  factory HealthRecord.fromMap(Map<String, dynamic> map) {
    // --- LOGIC TỰ SUY DIỄN CÁC TRẠM ĐÃ KHÁM (SỬA LẠI ID CHO KHỚP) ---
    List<String> stations = [];

    // 1. Trạm st1: Đo Chiều cao & Cân nặng
    // Logic: Có dữ liệu chiều cao hoặc cân nặng
    if (map['height'] != null && map['weight'] != null && (map['height'] > 0 || map['weight'] > 0)) {
      stations.add('st1'); // SỬA: physical -> st1
    }

    // 2. Trạm st2: Khám Thị lực
    // Logic: Có dữ liệu mắt trái và phải
    if (map['left_eye'] != null && map['right_eye'] != null) {
      stations.add('st2'); // SỬA: vision -> st2
    }

    // 3. Trạm st3: Khám Nội & Tim mạch
    // Logic: Có dữ liệu huyết áp
    if (map['Systolic'] != null && map['Diastolic'] != null) {
      stations.add('st3'); // SỬA: internal -> st3
    }

    // 4. Trạm st4: Kết luận cuối cùng
    // Logic: Có kết luận bác sĩ
    if (map['conclusion'] != null && map['conclusion'].toString().isNotEmpty) {
      stations.add('st4'); // SỬA: dental/general -> st4
    }
    // -----------------------------------------------------------------

    // Tính BMI tạm thời (phòng khi DB chưa có)
    double? calculatedBmi;
    if (map['weight'] != null && map['height'] != null && map['height'] > 0) {
      double h = (map['height'] as num).toDouble() / 100;
      double w = (map['weight'] as num).toDouble();
      calculatedBmi = w / (h * h);
    }

    return HealthRecord(
      id: map['record_id'] ?? 0,
      studentId: map['s_id'] ?? 0,
      campaignId: 0,
      height: (map['height'] as num?)?.toDouble(),
      weight: (map['weight'] as num?)?.toDouble(),
      bmi: calculatedBmi,
      leftEye: map['left_eye'],
      rightEye: map['right_eye'],
      systolic: map['Systolic'],
      diastolic: map['Diastolic'],
      conclusion: map['conclusion'],
      completedStations: stations,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      's_id': studentId,
      'height': height,
      'weight': weight,
      'left_eye': leftEye,
      'right_eye': rightEye,
      'Systolic': systolic,
      'Diastolic': diastolic,
      'conclusion': conclusion,
    };
  }
}