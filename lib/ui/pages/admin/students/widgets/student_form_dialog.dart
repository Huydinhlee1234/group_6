import 'package:flutter/material.dart';
import '../../../../../models/student.dart';

class StudentFormDialog extends StatefulWidget {
  final Student? student;
  final Function(Student) onSave;

  const StudentFormDialog({super.key, this.student, required this.onSave});

  @override
  State<StudentFormDialog> createState() => _StudentFormDialogState();
}

class _StudentFormDialogState extends State<StudentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _mssvCtrl;
  late TextEditingController _nameCtrl;
  late TextEditingController _classCtrl;

  @override
  void initState() {
    super.initState();
    _mssvCtrl = TextEditingController(text: widget.student?.mssv ?? '');
    _nameCtrl = TextEditingController(text: widget.student?.name ?? '');
    _classCtrl = TextEditingController(text: widget.student?.className ?? '');
  }

  @override
  void dispose() {
    _mssvCtrl.dispose();
    _nameCtrl.dispose();
    _classCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final newStudent = Student(
        id: widget.student?.id ?? 0, // 0 means new (auto-increment in DB)
        mssv: _mssvCtrl.text,
        name: _nameCtrl.text,
        className: _classCtrl.text,
        email: '', // TODO: Add email field if needed
        campaignId: 1, // Default campaign
      );
      widget.onSave(newStudent);
      Navigator.pop(context);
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.student == null ? 'Thêm sinh viên' : 'Sửa sinh viên',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              TextFormField(
                controller: _mssvCtrl,
                decoration: const InputDecoration(labelText: 'Mã sinh viên', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Không được để trống' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Họ và tên', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Không được để trống' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _classCtrl,
                decoration: const InputDecoration(labelText: 'Lớp', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Không được để trống' : null,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
                  const SizedBox(width: 8),
                  ElevatedButton(onPressed: _submit, child: Text(widget.student == null ? 'Thêm' : 'Lưu')),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}