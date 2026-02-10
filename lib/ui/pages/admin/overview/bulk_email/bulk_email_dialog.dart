import 'package:flutter/material.dart';
import '../../../../../data/email_constants.dart';
import '../../../../../models/email_models.dart';
import '../../../../../models/student.dart';
import 'step_compose.dart';
import 'step_preview.dart';

class BulkEmailDialog extends StatefulWidget {
  final List<Student> students;
  final String? campaignId;
  final Function(EmailData) onSend;

  const BulkEmailDialog({
    super.key,
    required this.students,
    this.campaignId,
    required this.onSend,
  });

  @override
  State<BulkEmailDialog> createState() => _BulkEmailDialogState();
}

class _BulkEmailDialogState extends State<BulkEmailDialog> {
  // State
  FilterType _filter = FilterType.all;
  String? _selectedClass;
  String _subject = '';
  String _content = '';
  String _selectedTemplateId = 'reminder';
  int _step = 1;
  bool _includeQR = false;

  final _subjectController = TextEditingController();
  final _contentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _applyTemplate('reminder');
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  // Logic Helpers
  List<Student> _getRecipients() {
    // Logic lọc thực tế sẽ nằm ở đây
    switch (_filter) {
      case FilterType.all: return widget.students;
    // Mock logic: Lọc sơ bộ, cần cập nhật Model Student để lọc chính xác
      case FilterType.byClass: return widget.students.where((s) => _selectedClass != null).toList();
      default: return widget.students;
    }
  }

  void _applyTemplate(String templateId) {
    final template = EMAIL_TEMPLATES.firstWhere((t) => t.id == templateId);
    if (templateId != 'custom') {
      setState(() {
        _subject = template.subject;
        _content = template.content;
        _subjectController.text = _subject;
        _contentController.text = _content;
      });
    }
    setState(() => _selectedTemplateId = templateId);
  }

  void _handleNext() {
    if (_subjectController.text.isEmpty || _contentController.text.isEmpty) return;
    setState(() {
      _subject = _subjectController.text;
      _content = _contentController.text;
      _step = 2;
    });
  }

  void _handleSend() {
    // Gọi callback để trả dữ liệu về cha
    widget.onSend(EmailData(
      recipients: _getRecipients(),
      subject: _subject,
      content: _content,
      filter: _filter,
      includeQR: _includeQR,
      campaignId: widget.campaignId,
    ));
    //Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final recipients = _getRecipients();
    final uniqueClasses = ['K48-CNTT', 'K48-KT', 'K47-CNTT']; // Mock classes

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 600,
        constraints: const BoxConstraints(maxHeight: 700),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                const Icon(Icons.mail, color: Colors.blue),
                const SizedBox(width: 8),
                const Text('Gửi email hàng loạt', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const Spacer(),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(context).pop())
              ],
            ),
            const Divider(),

            // Body: Switch between Compose and Preview
            Expanded(
              child: _step == 1
                  ? StepCompose(
                recipients: recipients,
                classes: uniqueClasses,
                filter: _filter,
                selectedClass: _selectedClass,
                selectedTemplateId: _selectedTemplateId,
                includeQR: _includeQR,
                subjectController: _subjectController,
                contentController: _contentController,
                onFilterChanged: (val) => setState(() => _filter = val!),
                onClassChanged: (val) => setState(() => _selectedClass = val),
                onTemplateChanged: (val) => _applyTemplate(val!),
                onIncludeQRChanged: (val) => setState(() => _includeQR = val!),
              )
                  : StepPreview(
                recipients: recipients,
                subject: _subject,
                content: _content,
                includeQR: _includeQR,
              ),
            ),

            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),

            // Footer
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (_step == 1) ...[
                  TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Hủy')),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: recipients.isNotEmpty ? _handleNext : null,
                    child: const Text('Tiếp tục'),
                  ),
                ] else ...[
                  TextButton(onPressed: () => setState(() => _step = 1), child: const Text('Quay lại')),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _handleSend,
                    icon: const Icon(Icons.send, size: 16),
                    label: Text('Gửi email (${recipients.length})'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
                  ),
                ]
              ],
            )
          ],
        ),
      ),
    );
  }
}