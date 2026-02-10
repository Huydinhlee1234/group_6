import 'package:flutter/material.dart';
import '../../../../../database/db_helper.dart';
import '../../../../../models/campaign.dart';

class CreateCampaignDialog extends StatefulWidget {
  final VoidCallback onSuccess;
  final Campaign? campaign;

  const CreateCampaignDialog({super.key, required this.onSuccess, this.campaign});

  @override
  State<CreateCampaignDialog> createState() => _CreateCampaignDialogState();
}

class _CreateCampaignDialogState extends State<CreateCampaignDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _startCtrl;
  late TextEditingController _endCtrl;
  late TextEditingController _locCtrl;

  @override
  void initState() {
    super.initState();
    // Điền dữ liệu cũ nếu đang Edit
    _nameCtrl = TextEditingController(text: widget.campaign?.name ?? '');
    _startCtrl = TextEditingController(text: widget.campaign?.startDate ?? '');
    _endCtrl = TextEditingController(text: widget.campaign?.endDate ?? '');
    _locCtrl = TextEditingController(text: widget.campaign?.location ?? '');
  }

  Future<void> _submit() async {
    // 1. Validate các trường text (không được để trống)
    if (_formKey.currentState!.validate()) {

      // --- ĐOẠN CODE KIỂM TRA NGÀY THÁNG (MỚI THÊM) ---
      try {
        DateTime startDate = DateTime.parse(_startCtrl.text);
        DateTime endDate = DateTime.parse(_endCtrl.text);

        // Kiểm tra: Nếu Ngày bắt đầu LỚN HƠN Ngày kết thúc
        if (startDate.isAfter(endDate)) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Lỗi: Ngày kết thúc phải lớn hơn hoặc bằng ngày bắt đầu!'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return; // Dừng lại, không lưu
        }
      } catch (e) {
        // Phòng trường hợp lỗi parse ngày (dù validator đã check rỗng)
        return;
      }
      // ----------------------------------------------------

      // 2. Tạo object Campaign
      final newCampaign = Campaign(
        id: widget.campaign?.id ?? 0,
        name: _nameCtrl.text,
        startDate: _startCtrl.text,
        endDate: _endCtrl.text,
        location: _locCtrl.text,
      );

      // 3. Lưu vào Database
      if (widget.campaign == null) {
        await DatabaseHelper.instance.insertCampaign(newCampaign);
      } else {
        await DatabaseHelper.instance.updateCampaign(newCampaign);
      }

      // 4. Thông báo thành công & Đóng dialog
      widget.onSuccess();
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> _selectDate(TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      controller.text = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.campaign == null ? 'Tạo chiến dịch mới' : 'Cập nhật chiến dịch',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                // ... (Các TextField giữ nguyên như cũ)
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Tên chiến dịch', border: OutlineInputBorder()),
                  validator: (v) => v!.isEmpty ? 'Nhập tên chiến dịch' : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _startCtrl,
                        decoration: const InputDecoration(labelText: 'Ngày bắt đầu', border: OutlineInputBorder(), suffixIcon: Icon(Icons.calendar_today)),
                        readOnly: true,
                        onTap: () => _selectDate(_startCtrl),
                        validator: (v) => v!.isEmpty ? 'Chọn ngày' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _endCtrl,
                        decoration: const InputDecoration(labelText: 'Ngày kết thúc', border: OutlineInputBorder(), suffixIcon: Icon(Icons.calendar_today)),
                        readOnly: true,
                        onTap: () => _selectDate(_endCtrl),
                        validator: (v) => v!.isEmpty ? 'Chọn ngày' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _locCtrl,
                  decoration: const InputDecoration(labelText: 'Địa điểm', border: OutlineInputBorder()),
                  validator: (v) => v!.isEmpty ? 'Nhập địa điểm' : null,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.purple, foregroundColor: Colors.white),
                    child: Text(widget.campaign == null ? 'Tạo chiến dịch' : 'Lưu thay đổi'),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}