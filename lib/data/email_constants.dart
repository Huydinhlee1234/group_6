import '../models/email_models.dart';

final List<EmailTemplate> EMAIL_TEMPLATES = [
  EmailTemplate(
      'reminder',
      'Nhắc nhở khám sức khỏe',
      'Thông báo: Nhắc nhở tham gia khám sức khỏe',
      'Kính gửi sinh viên [Tên],\n\nNhà trường xin nhắc nhở bạn tham gia chương trình khám sức khỏe định kỳ.\n\nThông tin chi tiết:\n- Mã sinh viên: [Mã SV]\n- Thời gian: [Thời gian khám]\n- Địa điểm: [Địa điểm khám]\n\nVui lòng mang theo mã QR đính kèm để quét khi khám.\n\nTrân trọng,\nPhòng Y tế'
  ),
  EmailTemplate(
      'schedule',
      'Lịch khám kèm mã QR',
      'Thông báo: Lịch khám sức khỏe và mã QR cá nhân',
      'Kính gửi sinh viên [Tên],\n\nNhà trường thông báo lịch khám sức khỏe định kỳ.\n\nMÃ QR CÁ NHÂN:\nVui lòng tải và lưu mã QR đính kèm trong email này để check-in.\n\nTrân trọng,\nPhòng Y tế'
  ),
  EmailTemplate(
      'completion',
      'Thông báo hoàn thành',
      'Thông báo: Bạn đã hoàn thành khám sức khỏe',
      'Kính gửi sinh viên,\n\nChúc mừng bạn đã hoàn thành toàn bộ quy trình khám sức khỏe!\nKết quả đã được cập nhật lên hệ thống.\n\nTrân trọng,\nPhòng Y tế'
  ),
  EmailTemplate('custom', 'Tùy chỉnh', '', ''),
];